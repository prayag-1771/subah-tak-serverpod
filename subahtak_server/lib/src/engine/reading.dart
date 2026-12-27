/// What a room tells us, and the small pieces of arithmetic everything else is built on.
library;

const minuteMs = 60000;
const hourMs = 3600000;

/// One reading from a room: a real box, or the simulated room. Times are epoch milliseconds
/// on the room's own clock (the simulated room plays its night faster than real time).
class Reading {
  const Reading({
    required this.t,
    required this.pm25,
    required this.gas,
    required this.air,
    required this.temp,
    required this.rh,
    this.pm1,
    this.pm10,
    this.fan = false,
  });

  final int t;

  /// Fine dust, µg/m³.
  final double pm25;
  final double? pm1;
  final double? pm10;

  /// MQ-2 and MQ-135 analog outputs, 0 to 1023.
  final double gas;
  final double air;
  final double temp;
  final double rh;
  final bool fan;

  factory Reading.fromJson(Map<String, dynamic> j) => Reading(
    t: (j['t'] as num).round(),
    pm25: _d(j['pm25']),
    pm1: j['pm1'] == null ? null : _d(j['pm1']),
    pm10: j['pm10'] == null ? null : _d(j['pm10']),
    gas: _d(j['gas']),
    air: _d(j['air']),
    temp: _d(j['temp']),
    rh: _d(j['rh']),
    fan: j['fan'] == true || j['fan'] == 1,
  );

  Map<String, dynamic> toJson() => {
    't': t,
    'pm25': tidy(pm25),
    if (pm1 != null) 'pm1': tidy(pm1!),
    if (pm10 != null) 'pm10': tidy(pm10!),
    'gas': tidy(gas),
    'air': tidy(air),
    'temp': tidy(temp),
    'rh': tidy(rh),
    'fan': fan,
  };
}

double _d(Object? x) => x is num ? x.toDouble() : double.tryParse('$x') ?? 0;

/// Whole numbers go to the page as 12, not 12.0.
num tidy(double x) => x == x.roundToDouble() && x.abs() < 1e15 ? x.toInt() : x;

/// A room's own clean air, which every later reading is compared with.
class Baseline {
  const Baseline({required this.pm25, required this.gas, required this.air});

  final double pm25;
  final double gas;
  final double air;

  static const standard = Baseline(pm25: 35, gas: 180, air: 210);

  factory Baseline.fromJson(Map<String, dynamic> j) =>
      Baseline(pm25: _d(j['pm25']), gas: _d(j['gas']), air: _d(j['air']));

  /// The median of a box's first readings, taken while the room is fresh.
  factory Baseline.from(List<Reading> readings) => Baseline(
    pm25: median([for (final r in readings) r.pm25]),
    gas: median([for (final r in readings) r.gas]),
    air: median([for (final r in readings) r.air]),
  );

  Map<String, dynamic> toJson() => {'pm25': tidy(pm25), 'gas': tidy(gas), 'air': tidy(air)};
}

double median(List<double> xs) {
  final s = [...xs]..sort();
  final m = s.length >> 1;
  return s.length.isOdd ? s[m] : (s[m - 1] + s[m]) / 2;
}

/// Rounds halves up, for negative numbers too, so the numbers match the ones the page works out itself.
int roundHalfUp(double x) => (x + 0.5).floor();
double round1(double x) => roundHalfUp(x * 10) / 10;

// ── the Smoke-Gas Index ──

/// Where each sensor reaches the danger line.
abstract final class Lines {
  /// Rise in fine dust above the room's clean air, µg/m³.
  static const pm25 = 250.0;

  /// How far each gas sensor's resistance has fallen, as clean ÷ now.
  static const gasRise = 2.5;
  static const airRise = 2.0;
}

const _adcMax = 1023.0;

/// Gas lowers an MQ sensor's resistance. The ratio clean ÷ now rises above 1 as gas builds up.
double mqRise(double adc, double clean) {
  final a = adc.clamp(1.0, _adcMax - 1);
  final b = clean.clamp(1.0, _adcMax - 1);
  return (_adcMax / b - 1) / (_adcMax / a - 1);
}

/// The other way round: what the sensor shows for a given rise. The simulated room uses it.
double mqAdcFor(double rise, double clean) {
  final r = rise < 1e-6 ? 1e-6 : rise;
  return _adcMax / (1 + (_adcMax / clean - 1) / r);
}

/// The room's sensors in one number: 0 is its own clean air, 100 is the danger line. It says how much
/// smoke and gas have built up. It is an estimate, not a carbon monoxide reading.
class AirIndex {
  const AirIndex(this.smoke, this.gas, this.air);

  factory AirIndex.of(Reading r, Baseline base) {
    double above(double x) => x < 0 ? 0 : x;
    return AirIndex(
      above(r.pm25 - base.pm25) / Lines.pm25,
      above(mqRise(r.gas, base.gas) - 1) / (Lines.gasRise - 1),
      above(mqRise(r.air, base.air) - 1) / (Lines.airRise - 1),
    );
  }

  final double smoke;
  final double gas;
  final double air;

  String get driver {
    var best = 'smoke';
    var top = smoke;
    if (gas > top) (best, top) = ('gas', gas);
    if (air > top) best = 'air';
    return best;
  }

  double get value => 100 * switch (driver) {
    'smoke' => smoke,
    'gas' => gas,
    _ => air,
  };

  /// The heater's own exhaust: smoke and gas only. Breath raises the third part too.
  double get exhaust => 100 * (smoke > gas ? smoke : gas);

  Map<String, dynamic> get parts => {'smoke': smoke, 'gas': gas, 'air': air};
}
