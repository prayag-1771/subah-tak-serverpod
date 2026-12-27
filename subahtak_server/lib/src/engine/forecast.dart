/// The bedtime forecast for a closed room.
///
/// A room with a steady heater and a steady trickle of fresh air fills up along one curve:
///
///     C(t) = A + B·e^(−k·t)
///
/// k is how fast the room changes its air, A is where it settles, B is how far it still has to go. We try many
/// values of k, solve A and B exactly for each, keep the best, and report every fit that explains the readings
/// almost as well as a time window, instead of one falsely precise minute.
library;

import 'dart:math' as math;

import 'reading.dart';

/// An index below this counts as clean air.
const clean = 5.0;

class Sample {
  const Sample(this.t, this.v, [this.driver]);
  final double t;
  final double v;
  final String? driver;
}

/// How good a fit is, so that every number can be labelled honestly.
class FitQuality {
  const FitQuality(this.r2, this.minutes, this.points);
  final double r2;
  final double minutes;
  final int points;

  static FitQuality? read(Object? j) => j is Map
      ? FitQuality((j['r2'] as num).toDouble(), (j['minutes'] as num).toDouble(), (j['points'] as num).toInt())
      : null;
  Map<String, dynamic> toJson() => {'r2': r2, 'minutes': minutes, 'points': points};
}

class Forecast {
  const Forecast({
    required this.status,
    required this.now,
    required this.driver,
    this.settle,
    this.etaMs,
    this.window,
    this.at,
    this.airChangesPerHour,
    this.kRange,
    this.freshAirNeeded,
    this.fit,
  });

  /// `learning`, `clear`, `safe`, `danger-soon` or `danger-now`.
  final String status;
  final double now;
  final String driver;

  /// Where the room is heading if nothing changes.
  final double? settle;
  final double? etaMs;

  /// The best estimate of when it crosses the line, and the earliest and latest among good fits.
  final double? at;
  final (double, double)? window;
  final double? airChangesPerHour;
  final (double, double)? kRange;

  /// How many times more fresh air keeps the room under 80% of the line.
  final double? freshAirNeeded;
  final FitQuality? fit;

  static Forecast read(Object? j) {
    final m = j is Map ? j : const {};
    double? d(String k) => (m[k] as num?)?.toDouble();
    (double, double)? two(Object? x) => x is List ? ((x[0] as num).toDouble(), (x[1] as num).toDouble()) : null;
    return Forecast(
      status: m['status'] as String? ?? 'learning',
      now: d('now') ?? 0,
      driver: m['driver'] as String? ?? 'gas',
      settle: d('settle'),
      etaMs: d('etaMs'),
      window: two(m['window']),
      at: d('at'),
      airChangesPerHour: d('airChangesPerHour'),
      kRange: two(m['kRange']),
      freshAirNeeded: d('freshAirNeeded'),
      fit: FitQuality.read(m['fit']),
    );
  }

  Forecast copyWith({
    String? status,
    double? settle,
    double? etaMs,
    (double, double)? window,
    double? at,
    double? airChangesPerHour,
    (double, double)? kRange,
    double? freshAirNeeded,
    FitQuality? fit,
  }) => Forecast(
    status: status ?? this.status,
    now: now,
    driver: driver,
    settle: settle ?? this.settle,
    etaMs: etaMs ?? this.etaMs,
    window: window ?? this.window,
    at: at ?? this.at,
    airChangesPerHour: airChangesPerHour ?? this.airChangesPerHour,
    kRange: kRange ?? this.kRange,
    freshAirNeeded: freshAirNeeded ?? this.freshAirNeeded,
    fit: fit ?? this.fit,
  );

  Map<String, dynamic> toJson() => {
    'status': status,
    'now': now,
    'driver': driver,
    'settle': ?settle,
    'etaMs': ?etaMs,
    if (window case (final a, final b)) 'window': [a, b],
    'at': ?at,
    'airChangesPerHour': ?airChangesPerHour,
    if (kRange case (final a, final b)) 'kRange': [a, b],
    'freshAirNeeded': ?freshAirNeeded,
    'fit': ?fit?.toJson(),
  };
}

// 0.08 to 120 air changes an hour. Even a sealed bedroom leaks, so slower values are not physical.
final List<double> _grid = [for (var i = 0; i < 90; i++) 0.08 * math.pow(120 / 0.08, i / 89)];

List<double> _gridFor(double? known) => known == null || known <= 0
    ? _grid
    : [for (var i = 0; i < 41; i++) known * math.pow(1.4, (i - 20) / 20)];

class _Fit {
  const _Fit(this.k, this.a, this.b, this.sse);
  final double k;
  final double a;
  final double b;
  final double sse;
}

/// The median of each bucket, so one hiccup from a sensor can't move the forecast.
List<Sample> _bucketise(List<Sample> samples, int bucketMs) {
  final groups = <int, List<Sample>>{};
  for (final s in samples) {
    (groups[(s.t / bucketMs).floor()] ??= []).add(s);
  }
  final keys = groups.keys.toList()..sort();
  return [
    for (final k in keys)
      Sample(median([for (final s in groups[k]!) s.t]), median([for (final s in groups[k]!) s.v]), groups[k]!.last.driver),
  ];
}

List<_Fit> _fitAll(List<Sample> pts, List<double> grid) {
  final n = pts.length;
  final t0 = pts.first.t;
  final hours = [for (final p in pts) (p.t - t0) / hourMs];
  final vMean = pts.fold(0.0, (a, p) => a + p.v) / n;
  final fits = <_Fit>[];
  final x = List<double>.filled(n, 0);
  for (final k in grid) {
    var sum = 0.0;
    for (var i = 0; i < n; i++) {
      x[i] = math.exp(-k * hours[i]);
      sum += x[i];
    }
    final xMean = sum / n;
    var sxx = 0.0;
    var sxv = 0.0;
    for (var i = 0; i < n; i++) {
      final d = x[i] - xMean;
      sxx += d * d;
      sxv += d * (pts[i].v - vMean);
    }
    if (sxx < 1e-12) continue;
    final b = sxv / sxx;
    final a = vMean - b * xMean;
    var sse = 0.0;
    for (var i = 0; i < n; i++) {
      final e = pts[i].v - a - b * x[i];
      sse += e * e;
    }
    fits.add(_Fit(k, a, b, sse));
  }
  return fits;
}

_Fit _best(List<_Fit> fits) => fits.reduce((a, b) => b.sse < a.sse ? b : a);

/// When a fit crosses the line, or null if it never does.
double? _crossing(_Fit f, double line, double t0) {
  if (!(f.a > line) || !(f.b < 0)) return null;
  final ratio = (line - f.a) / f.b;
  if (!(ratio > 0 && ratio <= 1)) return null;
  return t0 + (-math.log(ratio) / f.k) * hourMs;
}

typedef Learned = ({double airChangesPerHour, double r2, double minutes});

/// Learns how fast a room changes its air from one long, clean curve. Null unless the curve pins it down well.
Learned? learnAirChanges(List<Sample> samples, {double minMinutes = 60, int bucketMs = 30000}) {
  final pts = _bucketise(samples, bucketMs);
  if (pts.length < 20) return null;
  final minutes = (pts.last.t - pts.first.t) / minuteMs;
  if (minutes < minMinutes) return null;
  final vs = [for (final p in pts) p.v];
  if (vs.reduce(math.max) - vs.reduce(math.min) < 20) return null;
  final mean = vs.reduce((a, b) => a + b) / vs.length;
  final sst = vs.fold(0.0, (a, v) => a + (v - mean) * (v - mean));
  final fits = _fitAll(pts, _grid);
  if (fits.isEmpty) return null;
  final best = _best(fits);
  final r2 = 1 - best.sse / sst;
  if (r2 < 0.95 || best.k == _grid.first || best.k == _grid.last) return null;
  return (airChangesPerHour: best.k, r2: r2, minutes: minutes);
}

Forecast forecast(
  List<Sample> samples, {
  double line = 100,
  double minMinutes = 8,
  double windowMinutes = 25,
  int bucketMs = 30000,
  double? knownAirChanges,
}) {
  final all = _bucketise(samples, bucketMs);
  if (all.isEmpty) return const Forecast(status: 'learning', now: 0, driver: 'gas');

  final last = all.last;
  final now = last.v;
  var pts = [
    for (final p in all)
      if (p.t >= last.t - windowMinutes * minuteMs) p,
  ];

  // A window opened or the fan came on: the curve turned, so fit only what came after the peak.
  var peak = 0;
  for (var i = 0; i < pts.length; i++) {
    if (pts[i].v > pts[peak].v) peak = i;
  }
  final clearing = peak < pts.length - 4 && now < 0.9 * pts[peak].v;
  if (clearing) {
    pts = pts.sublist(peak);
  } else {
    // Otherwise fit only the current build-up, from the last moment the room was clean.
    final start = pts.lastIndexWhere((p) => p.v < clean);
    if (start > 0) pts = pts.sublist(start);
  }

  final minutes = (last.t - pts.first.t) / minuteMs;
  final over = now >= line;
  var base = Forecast(status: over ? 'danger-now' : 'learning', now: now, driver: last.driver ?? 'gas');
  if (pts.length < 8 || minutes < minMinutes) {
    return !over && now < clean && pts.every((p) => p.v < clean) ? base.copyWith(status: 'clear') : base;
  }

  final mean = pts.fold(0.0, (a, p) => a + p.v) / pts.length;
  final sst = pts.fold(0.0, (a, p) => a + (p.v - mean) * (p.v - mean));
  // A room clearing through an open window breathes faster than it did shut, so a learned rate doesn't apply.
  final fits = _fitAll(pts, _gridFor(clearing ? null : knownAirChanges));
  if (fits.isEmpty || sst < 1e-9) {
    return base.copyWith(status: over ? null : (now < clean ? 'clear' : 'safe'), settle: now);
  }
  final best = _best(fits);
  final settle = math.max(0.0, best.a);
  final near = [
    for (final f in fits)
      if (f.sse <= best.sse * 1.25) f,
  ];
  base = base.copyWith(
    settle: settle,
    airChangesPerHour: best.k,
    kRange: (near.map((f) => f.k).reduce(math.min), near.map((f) => f.k).reduce(math.max)),
    fit: FitQuality(math.max(0.0, 1 - best.sse / sst), minutes, pts.length),
    freshAirNeeded: settle > 80 && best.b < 0 ? settle / 80 : null,
  );

  if (over) return base;
  if (settle < clean && now < clean) return base.copyWith(status: 'clear');
  if (settle < line) return base.copyWith(status: 'safe');
  final t0 = pts.first.t;
  final at = _crossing(best, line, t0);
  if (at == null) return base.copyWith(status: 'safe');
  final crossings = [for (final f in near) ?_crossing(f, line, t0)];
  return base.copyWith(
    status: 'danger-soon',
    at: at,
    etaMs: math.max(0.0, at - last.t),
    window: crossings.isEmpty ? (at, at) : (crossings.reduce(math.min), crossings.reduce(math.max)),
  );
}

/// May a room that was warned tonight now be told it is safe after all? Only when it settles clearly under the
/// line and the air has stopped climbing: an early fit can dip under the line while a shut room is still filling.
bool safeAfterWarning(Forecast f, List<Sample> samples, {double line = 100, double margin = 30}) {
  if (f.status != 'safe' && f.status != 'clear') return false;
  if ((f.settle ?? 0) >= line - margin || samples.isEmpty) return false;
  final end = samples.last.t;
  if (end - samples.first.t < 12 * minuteMs) return false;
  double? mean(int from, int to) {
    final xs = [
      for (final p in samples)
        if (p.t > end - from * minuteMs && p.t <= end - to * minuteMs) p.v,
    ];
    return xs.isEmpty ? null : xs.reduce((a, b) => a + b) / xs.length;
  }

  final now = mean(3, 0);
  final before = mean(13, 8);
  return now != null && before != null && now - before <= 1;
}
