/// A bedroom on a winter night, simulated, for the demo room and for tests; and how fast a shut room leaks.
///
/// Levels are kept as fractions of each sensor's danger line and then turned into raw sensor values, so the
/// simulated room goes through exactly the same code as a real box.
library;

import 'dart:math' as math;

import 'oxygen.dart';
import 'reading.dart';

/// Air changes an hour for a small bedroom.
abstract final class Ach {
  static const sealed = 0.25;
  static const crack = 1.5;
  static const open = 6.0;
  static const doorAjar = 1.0;
  static const fan = 5.0;
}

class RoomControls {
  const RoomControls({
    this.heater = 'gas-heater',
    this.window = 'closed',
    this.door = 'closed',
    this.fan = false,
    this.sleepers = 3,
    this.size = 1,
    this.leak,
  });

  /// `gas-heater`, `angithi` or `off`.
  final String heater;

  /// `closed`, `crack` or `open`.
  final String window;

  /// `closed` or `ajar`.
  final String door;
  final bool fan;
  final int sleepers;
  final double size;

  /// How fast this room changes its air when shut, if it is known.
  final double? leak;

  factory RoomControls.fromJson(Map<String, dynamic> j, {double? leak}) => RoomControls(
    heater: j['heater'] as String? ?? 'gas-heater',
    window: j['window'] as String? ?? 'closed',
    door: j['door'] as String? ?? 'closed',
    fan: j['fan'] == true,
    sleepers: (j['sleepers'] as num?)?.toInt() ?? 3,
    size: (j['size'] as num?)?.toDouble() ?? 1,
    leak: leak,
  );

  Map<String, dynamic> toJson() => {
    'heater': heater,
    'window': window,
    'door': door,
    'fan': fan,
    'sleepers': sleepers,
    if (size != 1) 'size': tidy(size),
  };

  double get airChanges =>
      (leak ?? Ach.sealed) +
      (window == 'crack' ? Ach.crack : 0) +
      (window == 'open' ? Ach.open : 0) +
      (door == 'ajar' ? Ach.doorAjar : 0) +
      (fan ? Ach.fan : 0);
}

/// Source strength of a heater: the level, as a share of the danger line, it would hold with one air change an hour.
typedef _Source = ({double smoke, double gas, double air, double heat, double moisture});
const _sources = <String, _Source>{
  'gas-heater': (smoke: 0.03, gas: 0.45, air: 0.3, heat: 8, moisture: 12),
  'angithi': (smoke: 0.5, gas: 0.4, air: 0.25, heat: 6, moisture: 2),
  'off': (smoke: 0, gas: 0, air: 0, heat: 0, moisture: 0),
};

const _m32 = 0xffffffff;
int _imul(int a, int b) => (a * b) & _m32;

/// A small seeded random source, the same one the site uses, so the same seed gives the same night in both.
double Function() rng(int seed) {
  var a = seed & _m32;
  return () {
    a = (a + 0x6d2b79f5) & _m32;
    var t = a;
    t = _imul(t ^ (t >>> 15), t | 1);
    t = (t ^ ((t + _imul(t ^ (t >>> 7), t | 61)) & _m32)) & _m32;
    return ((t ^ (t >>> 14)) & _m32) / 4294967296;
  };
}

/// The room's true levels. No sensor sees them; they are what the forecast is checked against.
class RoomLevels {
  RoomLevels({required this.t, this.smoke = 0, this.gas = 0, this.air = 0, this.temp = 13, this.rh = 55, this.o2 = O2.outside});
  int t;
  double smoke;
  double gas;
  double air;
  double temp;
  double rh;
  double o2;

  factory RoomLevels.fromJson(Map<String, dynamic> j) {
    double d(String k, double other) => (j[k] as num?)?.toDouble() ?? other;
    return RoomLevels(
      t: (j['t'] as num).toInt(),
      smoke: d('smoke', 0),
      gas: d('gas', 0),
      air: d('air', 0),
      temp: d('temp', 13),
      rh: d('rh', 55),
      o2: d('o2', O2.outside),
    );
  }

  Map<String, dynamic> toJson() => {'t': t, 'smoke': smoke, 'gas': gas, 'air': air, 'temp': temp, 'rh': rh, 'o2': o2};
}

class RoomSim {
  RoomSim(int start, {this.base = Baseline.standard, int seed = 7, this.outdoorTemp = 8, RoomLevels? levels})
    : levels = levels ?? RoomLevels(t: start, temp: outdoorTemp + 5),
      _rand = rng(seed);

  final Baseline base;
  final double outdoorTemp;
  final RoomLevels levels;
  final double Function() _rand;

  double _noise(double scale) => (_rand() + _rand() + _rand() - 1.5) * scale;

  /// Moves the room on by `dtMs` and returns what the sensors would read.
  Reading step(int dtMs, RoomControls c) {
    final h = dtMs / hourMs;
    final ach = c.airChanges;
    final src = _sources[c.heater]!;
    final decay = math.exp(-ach * h);
    final s = levels;
    double towards(double level, double source) {
      final settle = source / (ach * c.size);
      return settle + (level - settle) * decay;
    }

    s.smoke = towards(s.smoke, src.smoke);
    s.gas = towards(s.gas, src.gas);
    s.air = towards(s.air, src.air + 0.03 * c.sleepers);
    final short = oxygenShortfall(OxygenSetup(heater: c.heater, sleepers: c.sleepers, size: c.size), ach);
    s.o2 = O2.outside - (short + (O2.outside - s.o2 - short) * decay);
    final tempTarget = outdoorTemp + 5 + src.heat / (1 + ach / 2);
    final rhTarget = math.min(95.0, 55 + src.moisture / (1 + ach / 2) + 2 * c.sleepers);
    final thermal = math.exp(-h / 0.7);
    s.temp = tempTarget + (s.temp - tempTarget) * thermal;
    s.rh = rhTarget + (s.rh - rhTarget) * thermal;
    s.t += dtMs;
    double whole(double x) => roundHalfUp(x).toDouble();
    final pm25 = math.max(0.0, whole(base.pm25 + s.smoke * Lines.pm25 + _noise(3)));
    final smoke = math.max(0.0, pm25 - base.pm25);
    return Reading(
      t: s.t,
      pm25: pm25,
      pm1: whole(base.pm25 * 0.65 + smoke * 0.8),
      pm10: whole(base.pm25 * 1.7 + smoke * 1.1),
      gas: whole(mqAdcFor(1 + s.gas * (Lines.gasRise - 1), base.gas) + _noise(2.5)),
      air: whole(mqAdcFor(1 + s.air * (Lines.airRise - 1), base.air) + _noise(2.5)),
      temp: round1(s.temp),
      rh: whole(s.rh),
      fan: c.fan,
    );
  }
}

// ── how fast a shut room leaks, from how it is built ──

/// How far the room is warmer than outside, and the wind in m/s.
typedef Weather = ({double dT, double wind});
const Weather typicalNight = (dT: 15, wind: 1.5);

/// A room as a family can describe it without a tape measure.
class RoomDescription {
  const RoomDescription({
    required this.size,
    required this.build,
    required this.windows,
    required this.frame,
    required this.vent,
    required this.doorGap,
    required this.floor,
  });

  final double size;
  final String build;
  final int windows;
  final String frame;
  final String vent;
  final bool doorGap;
  final String floor;

  static const _build = {'pucca': 14.0, 'tin-roof': 40.0, 'kutcha': 65.0};
  static const _frame = {'wood': 18.0, 'aluminium': 10.0, 'tight': 3.0};
  static const _vent = {'none': 0.0, 'shut': 20.0, 'open': 300.0};
  static const _wind = {'ground': 0.000193, 'upper': 0.000319};
  static const _stack = 0.000145;

  /// Null when it isn't a description the formula can take: the public API is guarded by this.
  static RoomDescription? read(Object? j) {
    if (j is! Map) return null;
    final size = j['size'], windows = j['windows'];
    if (size is! num || size < 0.5 || size > 4 || windows is! num || windows != windows.roundToDouble()) return null;
    if (windows < 0 || windows > 4 || j['doorGap'] is! bool) return null;
    if (!_build.containsKey(j['build']) || !_frame.containsKey(j['frame'])) return null;
    if (!_vent.containsKey(j['vent']) || !_wind.containsKey(j['floor'])) return null;
    return RoomDescription(
      size: size.toDouble(),
      build: j['build'] as String,
      windows: windows.toInt(),
      frame: j['frame'] as String,
      vent: j['vent'] as String,
      doorGap: j['doorGap'] as bool,
      floor: j['floor'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'size': tidy(size),
    'build': build,
    'windows': windows,
    'frame': frame,
    'vent': vent,
    'doorGap': doorGap,
    'floor': floor,
  };

  /// Effective leakage area, cm². The area of each part is our own rough assumption, not a measurement.
  double get leakArea =>
      _build[build]! * math.pow(size, 0.75) + windows * _frame[frame]! + _vent[vent]! + (doorGap ? 45 : 8);

  /// Air changes an hour with the window and door shut (the LBL infiltration model used in the ASHRAE handbook).
  double shutAirChanges([Weather w = typicalNight, double built = 1]) {
    final litres = leakArea * built * math.sqrt(_stack * w.dT + _wind[floor]! * w.wind * w.wind);
    return litres * 3.6 / (roomM3 * size);
  }

  /// The same room on one particular night, with that night's cold and wind.
  double onNight(int night) => shutAirChanges(randomNight(rng(night * 7919 + 3)).weather);
}

T weighted<T>(double Function() r, List<(T, double)> xs) {
  var x = r() * xs.fold(0.0, (s, e) => s + e.$2);
  for (final (v, w) in xs) {
    if ((x -= w) < 0) return v;
  }
  return xs.last.$1;
}

double normal(double Function() r) {
  final u = math.max(1e-9, r());
  return math.sqrt(-2 * math.log(u)) * math.cos(2 * math.pi * r());
}

/// A bedroom as they come in a North Indian town in winter.
RoomDescription randomRoom(double Function() r) => RoomDescription(
  size: const [1.0, 1.2, 1.44, 1.8, 2.24][(r() * 5).floor()],
  build: weighted(r, const [('pucca', 0.7), ('tin-roof', 0.15), ('kutcha', 0.15)]),
  windows: weighted(r, const [(0, 0.1), (1, 0.6), (2, 0.3)]),
  frame: weighted(r, const [('wood', 0.35), ('aluminium', 0.45), ('tight', 0.2)]),
  vent: weighted(r, const [('none', 0.45), ('shut', 0.4), ('open', 0.15)]),
  doorGap: r() < 0.4,
  floor: r() < 0.6 ? 'ground' : 'upper',
);

({Weather weather, double build}) randomNight(double Function() r) {
  final dT = 8 + r() * 14;
  final wind = r() * 4;
  return (weather: (dT: dT, wind: wind), build: math.exp(0.3 * normal(r)));
}
