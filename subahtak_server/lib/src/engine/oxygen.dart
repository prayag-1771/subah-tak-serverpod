/// Oxygen in a closed, heated room.
///
/// No sensor in the box measures it. The heater and the sleepers use oxygen at a known rate and the leaks bring it
/// back, so it follows the same curve as the exhaust, with the air-change rate that the forecast already learns.
/// Everything here is an estimate, and the window spans the heater's low and high settings, because the box can't
/// see how far the knob is turned.
library;

import 'dart:math' as math;

import 'forecast.dart';
import 'reading.dart';

abstract final class O2 {
  static const outside = 20.9;

  /// Gas codes require an unvented heater's oxygen cut-off to trip at no lower than 18%.
  static const cutoff = 18.0;

  /// Under 19.5% air counts as short of oxygen (US OSHA).
  static const low = 19.5;
  static const perKwh = 0.2;
  static const perSleeper = 0.015;
}

/// A small bedroom, 10 × 10 ft with a 9 ft ceiling.
const roomM3 = 25.0;

/// Heat a heater gives overnight, kW: low, usual and high setting.
const heaterKw = {
  'gas-heater': (1.4, 2.0, 2.8),
  'angithi': (1.5, 2.0, 3.0),
};

typedef Trio = (double, double, double);

Trio _kws(String heater) => heaterKw[heater] ?? (0, 0, 0);
Trio _map(Trio t, double Function(double) f) => (f(t.$1), f(t.$2), f(t.$3));

/// What the estimate needs to know about a room.
class OxygenSetup {
  const OxygenSetup({required this.heater, required this.sleepers, this.size = 1});
  final String heater;
  final int sleepers;

  /// Floor area next to a small 10 × 10 ft bedroom.
  final double size;

  bool get off => !heaterKw.containsKey(heater);
  double get volume => roomM3 * size;
}

double oxygenUse(OxygenSetup s, [double? kw]) =>
    (s.off ? 0 : kw ?? _kws(s.heater).$2) * O2.perKwh + math.max(0, s.sleepers) * O2.perSleeper;

/// How far below outdoor air the room settles, in percentage points.
double oxygenShortfall(OxygenSetup s, double ach, [double? kw]) =>
    100 * oxygenUse(s, kw) / (math.max(ach, 0.05) * s.volume);

/// Oxygen, %, after `hours` of burning in a room that started `from` points short.
double oxygenAfter(OxygenSetup s, double ach, double hours, [double from = 0, double? kw]) {
  final settle = oxygenShortfall(s, ach, kw);
  return O2.outside - (settle + (from - settle) * math.exp(-math.max(ach, 0.05) * hours));
}

/// Hours until the oxygen falls to `level`, or null if the room settles above it.
double? hoursToOxygen(OxygenSetup s, double ach, double level, [double from = 0, double? kw]) {
  final settle = oxygenShortfall(s, ach, kw);
  final need = O2.outside - level;
  if (from >= need) return 0;
  if (settle <= need) return null;
  return -math.log((settle - need) / (settle - from)) / math.max(ach, 0.05);
}

/// Air changes an hour that keep the room above the low mark with the heater on high.
double airToStaySafe(OxygenSetup s) =>
    100 * oxygenUse(s, _kws(s.heater).$3) / ((O2.outside - O2.low) * s.volume);

/// Tonight's exhaust in two-minute steps, small enough to travel with the room.
class NightTrace {
  const NightTrace(this.t0, this.v);
  final int t0;
  final List<double> v;

  static const step = 120000;
  static const _max = 360; // 12 hours

  static NightTrace? read(Object? j) => j is Map
      ? NightTrace((j['t0'] as num).toInt(), [for (final x in j['v'] as List) (x as num).toDouble()])
      : null;
  Map<String, dynamic> toJson() => {'t0': t0, 'v': v};

  static NightTrace add(NightTrace? trace, int t, double v) {
    if (trace == null || t < trace.t0 || t - trace.t0 > (trace.v.length + 30) * step) return NightTrace(t, [round1(v)]);
    final i = (t - trace.t0) ~/ step;
    final vs = [...trace.v];
    // a short gap is bridged with a straight line to the new reading
    final last = vs.length - 1;
    for (var j = vs.length; j < i; j++) {
      vs.add(round1(vs[last] + (v - vs[last]) * (j - last) / (i - last)));
    }
    if (i == vs.length) {
      vs.add(round1(v));
    } else {
      vs[i] = round1(v);
    }
    final drop = math.max(0, vs.length - _max);
    return NightTrace(trace.t0 + drop * step, vs.sublist(drop));
  }

  List<Sample> get samples => [for (var i = 0; i < v.length; i++) Sample((t0 + i * step).toDouble(), v[i])];
}

/// A described rate is for the room shut. Once the heater has burned for an hour, tonight's curve can check it: if
/// the exhaust rose far less than a room at that rate would, a window is open a crack, and the faster rate that
/// explains the rise is used. It never goes below the description.
double describedRate(NightTrace trace, double ach) {
  final v = trace.v;
  final lit = v.indexWhere((x) => x >= 2);
  const back = 20;
  final burning = lit < 0 ? 0 : v.length - 1 - lit;
  if (burning < 30) return ach;
  double mean(int i) => (v[i] + v[i - 1] + v[i - 2]) / 3;
  final then = mean(v.length - 1 - back);
  if (then <= 0) return ach;
  final rose = mean(v.length - 1) / then - 1;
  final hours = burning * NightTrace.step / hourMs;
  const past = back * NightTrace.step / hourMs;
  double rise(double k) => (1 - math.exp(-k * hours)) / (1 - math.exp(-k * (hours - past))) - 1;
  if (rose >= 0.4 * rise(ach)) return ach;
  var lo = ach;
  var hi = 6.0;
  if (rose <= rise(hi)) return hi;
  for (var i = 0; i < 40; i++) {
    final mid = (lo + hi) / 2;
    if (rise(mid) > rose) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return (lo + hi) / 2;
}

/// The fit of tonight's whole curve, kept until the trace grows by a step.
class NightFit {
  const NightFit({required this.n, required this.t0, this.known, this.settle, this.airChangesPerHour, this.kRange, this.fit});
  final int n;
  final int t0;
  final double? known;
  final double? settle;
  final double? airChangesPerHour;
  final (double, double)? kRange;
  final FitQuality? fit;

  static NightFit? read(Object? j) => j is! Map
      ? null
      : NightFit(
          n: (j['n'] as num).toInt(),
          t0: (j['t0'] as num).toInt(),
          known: _num(j['known']),
          settle: _num(j['settle']),
          airChangesPerHour: _num(j['airChangesPerHour']),
          kRange: j['kRange'] is List ? (_num(j['kRange'][0])!, _num(j['kRange'][1])!) : null,
          fit: FitQuality.read(j['fit']),
        );
  Map<String, dynamic> toJson() => {
    'n': n,
    't0': t0,
    'known': ?known,
    'settle': ?settle,
    'airChangesPerHour': ?airChangesPerHour,
    if (kRange case (final a, final b)) 'kRange': [a, b],
    'fit': ?fit?.toJson(),
  };
}

double? _num(Object? x) => x is num ? x.toDouble() : null;
Trio? _trio(Object? x) => x is List && x.length == 3 ? (_num(x[0])!, _num(x[1])!, _num(x[2])!) : null;
List<double> _list(Trio t) => [t.$1, t.$2, t.$3];

/// Where the estimate stood when the exhaust began to fall. From there the heater's share follows the exhaust.
class Anchor {
  const Anchor(this.short, this.exhaust, this.breath);
  final Trio short;
  final double exhaust;
  final double breath;

  Trio get heater => _map(short, (x) => math.max(0, x - breath));

  static Anchor? read(Object? j) =>
      j is Map ? Anchor(_trio(j['short'])!, _num(j['exhaust'])!, _num(j['breath']) ?? 0) : null;
  Map<String, dynamic> toJson() => {'short': _list(short), 'exhaust': exhaust, 'breath': breath};
}

/// A room's running oxygen estimate, carried from reading to reading.
class Oxygen {
  const Oxygen({
    required this.t,
    required this.short,
    required this.burning,
    required this.exhaust,
    required this.source,
    required this.trace,
    required this.night,
    required this.ach,
    required this.now,
    required this.low,
    required this.breath,
    required this.settle,
    required this.airNeeded,
    this.anchor,
    this.at,
    this.atHigh,
    this.window,
  });

  final int t;

  /// Shortfall below outdoor air with the heater on low, usual and high, in percentage points.
  final Trio short;
  final bool burning;
  final double exhaust;

  /// Where the air-change rate came from: `fit`, `learned`, `described` or `assumed`.
  final String source;
  final NightTrace trace;
  final NightFit night;
  final double ach;
  final double now;
  final double low;
  final double breath;
  final double settle;
  final double airNeeded;
  final Anchor? anchor;

  /// When it reaches the cut-off on the usual and on the high setting, and the earliest and latest it could.
  final double? at;
  final double? atHigh;
  final (double, double?)? window;

  /// How low it could be now if the heater is on high.
  double get floor => O2.outside - short.$3;

  /// Sound the alarm? By the high setting, because the box can't see the knob.
  bool get alarm => source != 'assumed' && floor <= O2.cutoff;
  bool get clear => floor >= O2.low;

  static Oxygen? read(Object? j) => j is! Map
      ? null
      : Oxygen(
          t: (j['t'] as num).toInt(),
          short: _trio(j['short'])!,
          burning: j['burning'] == true,
          exhaust: _num(j['exhaust'])!,
          source: j['source'] as String,
          trace: NightTrace.read(j['trace'])!,
          night: NightFit.read(j['night'])!,
          ach: _num(j['ach'])!,
          now: _num(j['now'])!,
          low: _num(j['low'])!,
          breath: _num(j['breath']) ?? 0,
          settle: _num(j['settle'])!,
          airNeeded: _num(j['airNeeded'])!,
          anchor: Anchor.read(j['anchor']),
          at: _num(j['at']),
          atHigh: _num(j['atHigh']),
          window: j['window'] is List ? (_num(j['window'][0])!, _num(j['window'][1])) : null,
        );

  Map<String, dynamic> toJson({bool withTrace = true}) => {
    't': t,
    'short': _list(short),
    'burning': burning,
    'exhaust': exhaust,
    'source': source,
    if (withTrace) 'trace': trace.toJson(),
    'night': night.toJson(),
    'ach': ach,
    'now': now,
    'low': low,
    'breath': breath,
    'settle': settle,
    'airNeeded': airNeeded,
    'anchor': ?anchor?.toJson(),
    'at': ?at,
    'atHigh': ?atHigh,
    if (window case (final a, final b)) 'window': [a, b],
  };
}

/// Carries the estimate forward to a new reading.
Oxygen trackOxygen(
  Oxygen? prev, {
  required int t,
  required OxygenSetup setup,
  required double exhaust,
  double? known,
  double? described,
  Forecast? fast,
}) {
  final trace = NightTrace.add(prev?.trace, t, exhaust);
  final had = prev?.night;
  final same = had != null && had.n == trace.v.length && had.t0 == trace.t0 && had.known == known;
  Forecast fitNight(double? k) => forecast(
    trace.samples,
    windowMinutes: 12 * 60,
    bucketMs: NightTrace.step,
    minMinutes: 14,
    knownAirChanges: k,
  );
  NightFit night;
  if (same) {
    night = had;
  } else {
    var f = fitNight(known);
    // A rate learned on earlier nights holds only while the room is kept the same way. If it doesn't explain
    // tonight's curve, or the fit is pressed against the edge of its range, fit the rate afresh.
    if (known != null) {
      final k = f.airChangesPerHour;
      final pressed = k != null && (k >= known * 1.39 || k <= known / 1.39);
      if ((f.fit?.r2 ?? 0) < 0.9 || pressed) {
        final free = fitNight(null);
        if ((free.fit?.r2 ?? 0) >= 0.9) f = free;
      }
    }
    night = NightFit(
      n: trace.v.length,
      t0: trace.t0,
      known: known,
      settle: f.settle,
      airChangesPerHour: f.airChangesPerHour,
      kRange: f.kRange,
      fit: f.fit,
    );
  }

  // The best rate known right now, most trusted first. A short, nearly straight rise doesn't pin it down yet.
  final goodNight = (night.fit?.minutes ?? 0) >= 40 && (night.fit?.r2 ?? 0) >= 0.9 && (night.airChangesPerHour ?? 0) > 0;
  var (ach, source) = goodNight
      ? (night.airChangesPerHour!, 'fit')
      : known != null && known > 0
      ? (known, 'learned')
      : described != null && described > 0
      ? (describedRate(trace, described), 'described')
      : (0.25, 'assumed');

  // A window thrown open shows in the last few minutes long before the whole-night fit has seen enough of it.
  final f = fast;
  final fastGood = f != null && (f.fit?.r2 ?? 0) >= 0.9 && f.settle != null;
  if (fastGood && (f.airChangesPerHour ?? 0) > ach && f.settle! < 0.8 * f.now) {
    (ach, source) = (f.airChangesPerHour!, 'fit');
  }

  final burning = !setup.off && exhaust >= 2 && (night.settle == null || night.settle! >= clean);
  final kws = _kws(setup.heater);
  final fresh = prev == null || t < prev.t;
  final hours = fresh ? 0.0 : (t - prev.t) / hourMs;

  // The sleepers' share builds up on its own, whatever the heater does.
  final breathSettle = oxygenShortfall(setup, ach, 0);
  final breathBefore = fresh ? 0.0 : prev.breath;
  final decay = math.exp(-ach * hours);
  final breath = breathSettle + (breathBefore - breathSettle) * decay;

  // The heater's share and its exhaust rise and fall together. So after a long gap the estimate is scaled to the
  // exhaust seen now, and once the exhaust is falling the heater's share follows it down.
  final gap = !fresh && hours > 10 / 60 && prev.exhaust >= clean;
  final tv = trace.v;
  double top(int from, int to) => tv.sublist(math.max(0, tv.length - from), math.max(1, tv.length - to)).reduce(math.max);
  final before = top(7, 2);
  final quick = tv.length >= 4 && before >= 4 * clean && exhaust < 0.88 * before && tv[tv.length - 2] < 0.94 * before;
  final hourPeak = top(31, 1);
  final slow = tv.length >= 8 && hourPeak >= 4 * clean && exhaust < 0.9 * hourPeak && tv[tv.length - 2] < 0.95 * hourPeak;

  Anchor? anchor;
  if (!fresh) {
    final kept = prev.anchor;
    if (gap) {
      final share = _map(prev.short, (x) => math.max(0.0, x - breathBefore) * (exhaust / prev.exhaust) + breath);
      anchor = Anchor(share, exhaust, breath);
    } else if (kept != null && exhaust <= kept.exhaust * 1.06 + 1) {
      anchor = kept;
    } else if ((quick || slow) && prev.exhaust >= clean) {
      anchor = Anchor(prev.short, prev.exhaust, breathBefore);
    }
  }

  double step(double from, double kw) {
    final settle = oxygenShortfall(setup, ach, burning ? kw : 0);
    return settle + (from - settle) * decay;
  }

  final from = fresh ? (0.0, 0.0, 0.0) : prev.short;
  final short = anchor != null
      ? _map(anchor.heater, (x) => math.min(O2.outside, x * (exhaust / anchor!.exhaust) + breath))
      : (step(from.$1, kws.$1), step(from.$2, kws.$2), step(from.$3, kws.$3));

  final towards = fastGood ? math.min(f.settle!, exhaust) : exhaust;
  final settleShort = anchor != null
      ? anchor.heater.$2 * (math.max(0, towards) / anchor.exhaust) + breathSettle
      : oxygenShortfall(setup, ach, burning ? kws.$2 : 0);
  final now = O2.outside - short.$2;

  double? at;
  double? atHigh;
  (double, double?)? window;
  if (burning && anchor == null && source != 'assumed') {
    // Both unknowns: the knob, and the range of rates that fit tonight about as well. Less fresh air is sooner.
    final (kLo, kHi) = source == 'fit' && night.kRange != null
        ? night.kRange!
        : source == 'learned'
        ? (ach / 1.25, ach * 1.25)
        : (ach / 1.6, ach * 1.6);
    double? when(double k, double from, double kw) {
      final h = hoursToOxygen(setup, k, O2.cutoff, from, kw);
      return h == null ? null : t + h * hourMs;
    }

    final early = when(math.min(kLo, ach), short.$3, kws.$3);
    if (early != null) {
      at = when(ach, short.$2, kws.$2);
      atHigh = when(ach, short.$3, kws.$3);
      window = (early, when(math.max(kHi, ach), short.$1, kws.$1));
    }
  }

  return Oxygen(
    t: t,
    short: short,
    burning: burning,
    exhaust: exhaust,
    source: source,
    trace: trace,
    night: night,
    ach: ach,
    now: now,
    low: math.min(now, fresh || prev.trace.t0 != trace.t0 ? O2.outside : prev.low),
    breath: breath,
    settle: O2.outside - settleShort,
    airNeeded: airToStaySafe(setup),
    anchor: anchor,
    at: at,
    atHigh: atHigh,
    window: window,
  );
}

/// The box's own oxygen line, in exhaust units: where the fan goes on, and where it may stop. With it the box can
/// act by itself when the internet is gone.
({int on, int off})? boxOxygenLine(Oxygen o, OxygenSetup s) {
  if (!o.burning || o.source == 'assumed' || o.exhaust < 2 * clean) return null;
  final share = o.short.$3 - o.breath;
  if (!(share > 0.02)) return null;
  final perUnit = share / o.exhaust;
  final breath = oxygenShortfall(s, o.ach, 0);
  final on = math.max(2 * clean, (O2.outside - O2.cutoff - breath) / perUnit);
  final off = math.max(clean, math.min(0.8 * on, (O2.outside - O2.low - breath) / perUnit));
  return (on: roundHalfUp(on), off: roundHalfUp(off));
}

typedef Danger = ({double at, (double, double?) window, String cause});

/// The first danger tonight: the air crossing its line, or the oxygen reaching the cut-off.
Danger? firstDanger({Forecast? air, Oxygen? oxygen}) {
  final a = air != null && air.status == 'danger-soon' && air.at != null
      ? (at: air.at!, window: (air.window?.$1 ?? air.at!, air.window?.$2 ?? air.at!) as (double, double?), cause: 'air')
      : null;
  final o = oxygen?.atHigh != null
      ? (at: oxygen!.window?.$1 ?? oxygen.atHigh!, window: oxygen.window ?? (oxygen.atHigh!, oxygen.atHigh), cause: 'oxygen')
      : null;
  if (a == null) return o;
  if (o == null) return a;
  return o.at < a.at ? o : a;
}
