/// A cold night for a health worker: which areas face the coldest night, and which registered rooms in each could
/// reach a dangerous oxygen level before morning, so that a visit or a call can happen the evening before.
///
/// Heaters are taken as lit at 10 PM, or later once it is colder than 15 °C outside, and burning until 6 AM with the
/// room shut. "Likely" is the heater on its usual setting; the time shown is the earliest, with it on high.
library;

import 'dart:math' as math;

import 'forecast.dart';
import 'oxygen.dart';
import 'reading.dart';
import 'room.dart';

const _ist = 19800000;
const _bedtimeHour = 22;
const _nightHours = 8;
const _heaterBelow = 15.0;
const _heatedRoom = 20.0;

class WardNight {
  const WardNight(this.date, this.bedtime, this.morning);

  /// The night that is coming, or still going on: before 8 AM it is last night's.
  factory WardNight.of(int now) {
    final d = DateTime.fromMillisecondsSinceEpoch(now + _ist - 8 * hourMs, isUtc: true);
    final bedtime = DateTime.utc(d.year, d.month, d.day, _bedtimeHour).millisecondsSinceEpoch - _ist;
    return WardNight(d.toIso8601String().substring(0, 10), bedtime, bedtime + _nightHours * hourMs);
  }

  final String date;
  final int bedtime;
  final int morning;

  Map<String, dynamic> toJson() => {'date': date, 'bedtime': bedtime, 'morning': morning};
}

class NightHour {
  const NightHour(this.t, this.temp, this.wind);
  final int t;
  final double temp;
  final double wind;

  static NightHour read(dynamic j) =>
      NightHour((j['t'] as num).toInt(), (j['temp'] as num).toDouble(), (j['wind'] as num).toDouble());
  Map<String, dynamic> toJson() => {'t': t, 'temp': temp, 'wind': wind};
}

class NightWeather {
  const NightWeather(this.hours, this.source, [this.fetchedAt]);
  final List<NightHour> hours;

  /// `open-meteo`, `cached` or `fallback` (a saved night, when no forecast can be had).
  final String source;
  final int? fetchedAt;
}

/// What a box says about its room tonight.
class BoxReport {
  const BoxReport({required this.online, this.ach, this.dangerAt, this.dangerNow, this.safe, this.updatedAt, this.from});
  final bool online;
  final double? ach;
  final double? dangerAt;
  final bool? dangerNow;
  final bool? safe;
  final int? updatedAt;
  final String? from;

  Map<String, dynamic> toJson() => {
    'online': online,
    'ach': ?ach,
    'dangerAt': ?dangerAt,
    'dangerNow': ?dangerNow,
    'safe': ?safe,
    'updatedAt': ?updatedAt,
    'from': ?from,
  };

  /// A live room's state as tonight's report. The demo room's night runs on its own clock from its own 10 PM, so its
  /// times are laid on tonight's from bedtime.
  static BoxReport ofRoom(Map<String, dynamic> room, WardNight n, int now) {
    final s = room['state'];
    if (s is! Map) return const BoxReport(online: false, from: 'demo');
    final updatedAt = (s['updatedAt'] as num).toInt();
    if (now - updatedAt > 5 * minuteMs) return BoxReport(online: false, updatedAt: updatedAt, from: 'demo');
    final f = Forecast.read(s['forecast']);
    final o = Oxygen.read(s['oxygen']);
    final first = firstDanger(air: f, oxygen: o);
    final started = room['sim']?['nightStartedAt'] as num?;
    double onTonight(double t) => started == null ? t : n.bedtime + (t - started);
    final learnt = o != null && (o.source == 'fit' || o.source == 'learned');
    return BoxReport(
      online: true,
      updatedAt: updatedAt,
      ach: learnt ? o.ach : (room['knownAirChanges'] as num?)?.toDouble(),
      dangerNow: f.status == 'danger-now' || (o?.alarm ?? false),
      dangerAt: first == null ? null : onTonight(first.at),
      safe: first == null && (f.status == 'safe' || f.status == 'clear'),
      from: 'demo',
    );
  }
}

/// A room on the list. Sample rooms carry a house and a lane number, and never a name.
class WardRoom {
  WardRoom({
    required this.id,
    required this.house,
    required this.lane,
    required this.heater,
    required this.sleepers,
    required this.sensitive,
    required this.size,
    required this.box,
    required this.phone,
    required this.lat,
    required this.lng,
    this.description,
    this.tonight,
  });

  final String id;
  final int house;
  final int lane;
  String heater;
  int sleepers;
  bool sensitive;
  double size;
  final RoomDescription? description;
  bool box;
  bool phone;
  BoxReport? tonight;
  final double lat;
  final double lng;

  Map<String, dynamic> toJson() => {
    'id': id,
    'house': house,
    'lane': lane,
    'heater': heater,
    'sleepers': sleepers,
    'sensitive': sensitive,
    'size': tidy(size),
    'description': ?description?.toJson(),
    'box': box,
    'phone': phone,
    'tonight': ?tonight?.toJson(),
    'lat': lat,
    'lng': lng,
  };
}

class Area {
  const Area(this.id, this.city, this.cityHi, this.lat, this.lng, this.rooms);
  final String id;
  final String city;
  final String cityHi;
  final double lat;
  final double lng;
  final List<WardRoom> rooms;
}

const _places = [
  ('lko', 'Lucknow', 'लखनऊ', 26.8467, 80.9462, 14),
  ('knp', 'Kanpur', 'कानपुर', 26.4499, 80.3319, 12),
  ('pat', 'Patna', 'पटना', 25.5941, 85.1376, 12),
  ('del', 'Delhi', 'दिल्ली', 28.6139, 77.209, 14),
  ('asr', 'Amritsar', 'अमृतसर', 31.634, 74.8723, 10),
];

/// The sample room that stands for the site's live demo room.
const wardDemoRoom = 'lko-01';

/// Real cities, for the weather only. Every room in them is made up from a seed, so the list is always the same.
List<Area> sampleAreas([int seed = 1]) => [
  for (final (ai, (id, city, cityHi, lat, lng, count)) in _places.indexed)
    () {
      final r = rng(seed * 1009 + ai * 97 + 11);
      return Area(id, city, cityHi, lat, lng, [for (var i = 0; i < count; i++) _sampleRoom(r, id, i, lat, lng)]);
    }(),
];

WardRoom _sampleRoom(double Function() r, String area, int i, double lat, double lng) {
  final heater = weighted(r, const [('gas-heater', 0.5), ('angithi', 0.4), ('off', 0.1)]);
  final room = randomRoom(r);
  final told = r() < 0.7;
  final box = r() < 0.22;
  final online = r() < 0.8;
  final build = math.exp(0.3 * normal(r)); // how well this one was put together, which only a box finds out
  final lane = 1 + (r() * 4).floor();
  final sleepers = 1 + (r() * 5).floor();
  final sensitive = r() < 0.3;
  final phone = box || r() < 0.8;
  double place(double at, double spread) => roundHalfUp((at + (r() - 0.5) * spread) * 1e5) / 1e5;
  return WardRoom(
    id: '$area-${'${i + 1}'.padLeft(2, '0')}',
    house: i + 1,
    lane: lane,
    heater: heater,
    sleepers: sleepers,
    sensitive: sensitive,
    size: room.size,
    description: told || box ? room : null,
    box: box,
    phone: phone,
    tonight: !box
        ? null
        : BoxReport(
            online: online,
            ach: online ? roundHalfUp(room.shutAirChanges(typicalNight, build) * 1000) / 1000 : null,
            from: 'sample',
          ),
    lat: place(lat, 0.014),
    lng: place(lng, 0.016),
  );
}

/// The night of 20 to 21 December 2026, 6 PM to 8 AM, as Open-Meteo forecast it for each area that evening. Used,
/// and labelled as such, when tonight's forecast cannot be fetched.
const _saved = {
  'lko': (
    [17.4, 16.3, 15.4, 14.4, 13.7, 13.3, 12.7, 12.1, 11.7, 11.3, 10.8, 10.3, 9.9, 10.2, 12.9],
    [0.14, 0.32, 0.25, 0.36, 0.46, 0.3, 0.82, 0.76, 0.39, 0.15, 0.39, 0.58, 0.51, 0.25, 0.28],
  ),
  'knp': (
    [18.6, 17.6, 16.6, 15.8, 15.2, 14.7, 14.2, 13.6, 13.0, 12.4, 11.9, 11.6, 11.2, 11.4, 13.6],
    [0.78, 0.67, 1.27, 1.67, 1.42, 1.6, 1.72, 1.66, 1.6, 1.49, 1.34, 1.53, 1.05, 0.83, 0.56],
  ),
  'pat': (
    [16.2, 15.9, 15.2, 14.5, 13.9, 13.6, 13.3, 12.9, 12.5, 12.3, 12.0, 11.7, 11.4, 12.0, 13.7],
    [2.16, 2.11, 1.9, 1.51, 1.4, 1.24, 0.88, 0.97, 1.35, 1.65, 1.56, 1.74, 1.98, 2.07, 1.7],
  ),
  'del': (
    [17.1, 16.4, 15.6, 14.9, 14.3, 14.1, 13.8, 13.6, 13.5, 13.1, 12.3, 12.0, 11.6, 11.5, 12.9],
    [0.62, 0.92, 1.21, 1.39, 1.5, 1.57, 1.52, 1.1, 0.25, 0.21, 1.32, 1.26, 1.27, 1.4, 1.66],
  ),
  'asr': (
    [16.1, 15.3, 14.2, 13.6, 13.3, 13.6, 13.1, 11.8, 11.1, 10.7, 10.7, 10.4, 10.1, 10.1, 11.4],
    [0.25, 0.27, 0.51, 0.47, 1.08, 1.95, 1.21, 1.05, 1.08, 2.27, 2.69, 2.61, 2.36, 1.46, 1.77],
  ),
};

NightWeather savedNight(WardNight n, String area) {
  final (temp, wind) = _saved[area]!;
  final start = n.bedtime - 4 * hourMs;
  return NightWeather([
    for (var i = 0; i < temp.length; i++) NightHour(start + i * hourMs, temp[i], wind[i]),
  ], 'fallback');
}

/// One request for every area. Only the areas' coordinates are sent.
Uri openMeteoUrl(List<Area> areas) => Uri.https('api.open-meteo.com', '/v1/forecast', {
  'latitude': areas.map((a) => a.lat.toStringAsFixed(4)).join(','),
  'longitude': areas.map((a) => a.lng.toStringAsFixed(4)).join(','),
  'hourly': 'temperature_2m,wind_speed_10m',
  'wind_speed_unit': 'ms',
  'timezone': 'Asia/Kolkata',
  'past_days': '1',
  'forecast_days': '2',
});

/// The night's hours for each area, in the order asked; null where the answer has none.
List<NightWeather?> parseOpenMeteo(Object? body, WardNight n, int fetchedAt) => [
  for (final p in body is List ? body : [body])
    () {
      if (p is! Map) return null;
      final h = p['hourly'];
      if (h is! Map || h['time'] is! List || h['temperature_2m'] is! List) return null;
      final temps = h['temperature_2m'] as List;
      final offset = ((p['utc_offset_seconds'] as num?)?.toInt() ?? 19800) * 1000;
      final wind = h['wind_speed_10m'];
      final hours = <NightHour>[];
      for (final (i, s) in (h['time'] as List).indexed) {
        final t = DateTime.parse('$s:00Z').millisecondsSinceEpoch - offset;
        final temp = temps[i];
        if (temp is! num || t < n.bedtime - 4 * hourMs || t > n.morning + 2 * hourMs) continue;
        final w = wind is List && i < wind.length ? wind[i] : null;
        hours.add(NightHour(t, temp.toDouble(), w is num ? w.toDouble() : typicalNight.wind));
      }
      return hours.isEmpty ? null : NightWeather(hours, 'open-meteo', fetchedAt);
    }(),
];

String coldLevel(double? min) => switch (min) {
  null || > 10 => 'mild',
  <= 2 => 'severe',
  <= 4 => 'wave',
  _ => 'cold',
};

/// The best rate known for a shut room tonight, and where it came from.
({double ach, String air}) roomAir(WardRoom room, Weather w) {
  final box = room.tonight;
  if (box != null && box.online && (box.ach ?? 0) > 0) return (ach: box.ach!, air: 'box');
  final d = room.description;
  return d != null ? (ach: d.shutAirChanges(w), air: 'formula') : (ach: Ach.sealed, air: 'assumed');
}

const _order = {'now': 0, 'likely': 1, 'possible': 2, 'ok': 3, 'off': 4};

class RoomRisk {
  const RoomRisk({
    required this.room,
    required this.level,
    required this.line,
    required this.lowest,
    required this.ach,
    required this.air,
    required this.boxOnline,
    this.litAt,
    this.dangerAt,
    this.likelyAt,
    this.call = false,
    this.visit = false,
  });

  final WardRoom room;

  /// `now`, `likely`, `possible`, `ok` or `off`.
  final String level;

  /// The oxygen level this room counts as dangerous at: higher where a baby, an elder or someone ill sleeps.
  final double line;
  final double lowest;
  final double ach;
  final String air;
  final bool boxOnline;
  final int? litAt;
  final double? dangerAt;
  final double? likelyAt;
  final bool call;
  final bool visit;

  static RoomRisk of(WardRoom room, WardNight n, int? litAt, Weather w) {
    final line = room.sensitive ? O2.low : O2.cutoff;
    final (:ach, :air) = roomAir(room, w);
    final box = room.tonight;
    final boxOnline = room.box && (box?.online ?? false);
    if (box != null && box.online && (box.dangerNow ?? false)) {
      return RoomRisk(
        room: room, level: 'now', line: line, lowest: line, ach: ach, air: air, boxOnline: boxOnline, //
        litAt: litAt, dangerAt: box.updatedAt?.toDouble(), visit: true,
      );
    }
    if (room.heater == 'off' || litAt == null) {
      return RoomRisk(
        room: room, level: 'off', line: line, lowest: O2.outside, ach: ach, air: air, boxOnline: boxOnline, litAt: litAt, //
      );
    }
    final s = OxygenSetup(heater: room.heater, sleepers: room.sleepers, size: room.size);
    final (_, usual, high) = heaterKw[room.heater]!;
    final burn = (n.morning - litAt) / hourMs;
    double? when(double kw) {
      final h = hoursToOxygen(s, ach, line, 0, kw);
      return h != null && h <= burn ? litAt + h * hourMs : null;
    }

    var dangerAt = when(high);
    var likelyAt = when(usual);
    // a box online has watched this room, so its own forecast replaces the estimate's times
    if (boxOnline && box!.dangerAt != null && box.dangerAt! < n.morning) {
      dangerAt = math.min(box.dangerAt!, dangerAt ?? double.infinity);
      likelyAt = box.dangerAt;
    }
    if (boxOnline && (box!.safe ?? false)) dangerAt = likelyAt = null;
    final level = likelyAt != null
        ? 'likely'
        : dangerAt != null
        ? 'possible'
        : 'ok';
    return RoomRisk(
      room: room,
      level: level,
      line: line,
      lowest: round1(oxygenAfter(s, ach, burn, 0, high)),
      ach: ach,
      air: air,
      boxOnline: boxOnline,
      litAt: litAt,
      dangerAt: dangerAt,
      likelyAt: likelyAt,
      call: !boxOnline && room.phone && level != 'ok',
      visit: !boxOnline && level == 'likely' && (!room.phone || room.sensitive),
    );
  }

  /// Most urgent first: danger now, then the earliest time, then the lowest oxygen.
  static int compare(RoomRisk a, RoomRisk b) {
    for (final c in [
      _order[a.level]!.compareTo(_order[b.level]!),
      (a.dangerAt ?? double.infinity).compareTo(b.dangerAt ?? double.infinity),
      a.lowest.compareTo(b.lowest),
      (b.room.sensitive ? 1 : 0) - (a.room.sensitive ? 1 : 0),
    ]) {
      if (c != 0) return c;
    }
    return a.room.house - b.room.house;
  }

  Map<String, dynamic> toJson() => {
    'room': room.toJson(),
    'level': level,
    'line': line,
    'litAt': ?litAt,
    'dangerAt': ?dangerAt,
    'likelyAt': ?likelyAt,
    'lowest': lowest,
    'ach': ach,
    'air': air,
    'boxOnline': boxOnline,
    'call': call,
    'visit': visit,
  };
}

typedef AreaReport = ({double coldest, int likely, Map<String, dynamic> json});

AreaReport areaReport(Area area, NightWeather weather, WardNight n) {
  final night = [
    for (final h in weather.hours)
      if (h.t >= n.bedtime && h.t <= n.morning) h,
  ];
  NightHour? min;
  int? litAt;
  for (final h in night) {
    if (min == null || h.temp < min.temp) min = h;
    if (litAt == null && h.temp < _heaterBelow && h.t < n.morning) litAt = math.max(h.t, n.bedtime);
  }
  final burning = [
    for (final h in night)
      if (h.t >= (litAt ?? n.bedtime)) h,
  ];
  double mean(double Function(NightHour) f) => burning.fold(0.0, (a, h) => a + f(h)) / burning.length;
  final Weather w = burning.isEmpty
      ? typicalNight
      : (dT: math.max(3.0, _heatedRoom - mean((h) => h.temp)), wind: mean((h) => h.wind));
  final rooms = [for (final r in area.rooms) RoomRisk.of(r, n, litAt, w)]..sort(RoomRisk.compare);
  final likely = [
    for (final r in rooms)
      if (r.level == 'now' || r.level == 'likely') r,
  ];
  int count(bool Function(RoomRisk) f) => rooms.where(f).length;
  final firsts = [for (final r in likely) ?r.dangerAt];
  return (
    coldest: min?.temp ?? double.infinity,
    likely: likely.length,
    json: {
      'area': {'id': area.id, 'city': area.city, 'cityHi': area.cityHi, 'lat': area.lat, 'lng': area.lng},
      'weather': {'source': weather.source, 'fetchedAt': ?weather.fetchedAt},
      if (min != null) 'min': {'temp': min.temp, 't': min.t},
      'cold': coldLevel(min?.temp),
      'litAt': ?litAt,
      'leakWeather': {'dT': round1(w.dT), 'wind': round1(w.wind)},
      'rooms': [for (final r in rooms) r.toJson()],
      'counts': {
        'rooms': rooms.length,
        'heaters': count((r) => r.room.heater != 'off'),
        'likely': likely.length,
        'possible': count((r) => r.level == 'possible'),
        if (firsts.isNotEmpty) 'firstAt': firsts.reduce(math.min),
        'boxes': count((r) => r.room.box),
        'boxesOnline': count((r) => r.boxOnline),
        'calls': count((r) => r.call),
        'visits': count((r) => r.visit),
      },
    },
  );
}

/// Every area tonight, the coldest first.
List<Map<String, dynamic>> wardReport(List<Area> areas, Map<String, NightWeather> weather, WardNight n) {
  final out = [for (final a in areas) areaReport(a, weather[a.id]!, n)]
    ..sort((a, b) => a.coldest != b.coldest ? a.coldest.compareTo(b.coldest) : b.likely - a.likely);
  return [for (final a in out) a.json];
}
