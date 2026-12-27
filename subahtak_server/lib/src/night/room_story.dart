import 'dart:math' as math;

import '../engine/forecast.dart';
import '../engine/messages.dart';
import '../engine/oxygen.dart';
import '../engine/reading.dart';
import '../engine/room.dart';
import '../generated/protocol.dart';

/// Tonight's story of one room: what its readings mean, what it is told, and who is woken.
///
/// Nothing here runs in the background. The room's state carries the time the next thing is due, and every request
/// for the room first brings the story up to `now`. So a server that slept in between picks up where it left off,
/// and two servers can take turns, because each change is made with the room's row locked (see `rooms.dart`).
class RoomStory {
  RoomStory(this.room, {required this.now, this.recent = const [], this.incident, this.history});

  /// The room's state, as it is stored and as the pages read it.
  final Map<String, dynamic> room;

  /// The real clock, in epoch milliseconds. It moves forward while a simulated night catches up.
  int now;

  /// The last forty minutes of readings, oldest first.
  List<RoomReading> recent;

  /// The alert that is still open, if there is one.
  Incident? incident;

  /// Fetches the readings since a moment, for learning the room in the morning.
  final Future<List<RoomReading>> Function(int from)? history;

  final List<RoomReading> newReadings = [];
  final Set<Incident> changedIncidents = {};

  static const frameMs = 30000;
  static const _windowMs = 40 * minuteMs;

  /// While nobody looks at the demo room its night waits. This much of a pause is still played.
  static const _catchUpMs = 90000;

  /// The most a simulated night hurries while an alarm waits for somebody, so there is time to see it and answer.
  static const _alarmPace = 5;

  Map<String, dynamic>? get _sim => room['sim'] as Map<String, dynamic>?;

  /// How many times faster than the real clock this room's night runs just now. A real room runs at 1.
  num get pace {
    final speed = math.max<num>(1, (_sim?['speed'] as num?) ?? 1);
    return room['waiting'] == null ? speed : math.min<num>(speed, _alarmPace);
  }

  /// A stretch of the room's own time, on the real clock.
  int _onClock(int ms) => ms ~/ pace;
  Map<String, dynamic> get _episode => (room['episode'] ??= <String, dynamic>{}) as Map<String, dynamic>;
  Map<String, dynamic>? get _chain => room['chain'] as Map<String, dynamic>?;
  double get line => room['sensitive'] == true ? 80 : 100;
  String get _person => room['person'] as String;
  String get _heater => room['heater'] as String;

  OxygenSetup get oxygenSetup {
    final c = _sim?['controls'];
    num pick(String k, num other) => (room[k] ?? c?[k] ?? other) as num;
    return OxygenSetup(heater: _heater, sleepers: pick('sleepers', 2).toInt(), size: pick('size', 1).toDouble());
  }

  // ── a new room ──

  /// The demo room at 10 PM, with the heater on and everything shut. It opens on its second night, already knowing
  /// what one simulated night teaches the server about how fast this room leaks.
  static Map<String, dynamic> demo(int now) => {
    'roomId': 'demo',
    'kind': 'sim',
    'name': "Dadi's room",
    'person': 'Dadi',
    'personHi': 'दादी',
    'heater': 'gas-heater',
    'hasFan': true,
    'sensitive': false,
    'baseline': Baseline.standard.toJson(),
    'knownAirChanges': 0.25,
    'learned': {'at': now, 'r2': 0.997, 'minutes': 70, 'source': 'night 1'},
    'contacts': [
      {'name': 'Her son, in Delhi', 'role': 'family'},
      {'name': 'Next door', 'role': 'neighbour'},
    ],
    'sim': {
      'running': true,
      'speed': 20,
      'night': 2,
      'playedAt': now,
      'nightStartedAt': tenPm(now),
      'controls': const RoomControls().toJson(),
      'levels': RoomLevels(t: tenPm(now)).toJson(),
    },
  };

  /// A real room, before its box has sent anything.
  static Map<String, dynamic> device(String roomId, {String? name, String? person}) => {
    'roomId': roomId,
    'kind': 'device',
    'name': name ?? 'Room $roomId',
    'person': person ?? 'Dadi',
    'heater': 'gas-heater',
    'hasFan': true,
    'contacts': <Object>[],
  };

  /// 10 PM in India on that moment's date.
  static int tenPm(int t) {
    const ist = 19800000;
    final d = DateTime.fromMillisecondsSinceEpoch(t + ist, isUtc: true);
    return DateTime.utc(d.year, d.month, d.day, 22).millisecondsSinceEpoch - ist;
  }

  // ── time passing ──

  /// Brings the story up to the present: the simulated night plays on, and any step of an alert that is due happens.
  Future<void> catchUp() async {
    final end = now;
    final sim = _sim;
    if (sim == null || sim['running'] != true) return _advanceAlert();
    var at = (sim['playedAt'] as num).toDouble();
    final pause = end - at - _catchUpMs;
    if (pause > 0) {
      at += pause;
      for (final (key, field) in const [('chain', 'due'), ('waiting', 'since')]) {
        final m = room[key];
        if (m is Map) m[field] = (m[field] as num).toInt() + pause.toInt();
      }
    }
    final d = RoomDescription.read(room['description']);
    while (at + frameMs / pace <= end) {
      at += frameMs / pace;
      now = at.round();
      final levels = RoomLevels.fromJson(sim['levels'] as Map<String, dynamic>);
      final player = RoomSim(levels.t, levels: levels, seed: levels.t ~/ frameMs * 7919);
      final reading = player.step(
        frameMs,
        RoomControls.fromJson(
          sim['controls'] as Map<String, dynamic>,
          leak: d?.onNight((sim['night'] as num).toInt()),
        ),
      );
      sim['levels'] = levels.toJson();
      read(reading);
      _advanceAlert();
      final hour = DateTime.fromMillisecondsSinceEpoch(reading.t + 19800000, isUtc: true).hour;
      if (hour >= 7 && hour < 12 && reading.t - (sim['nightStartedAt'] as num) > 3 * hourMs) await nextNight();
    }
    sim['playedAt'] = at.round();
    now = end;
  }

  /// Morning: learn how fast the room leaks from last night's build-up, then set it up for the next night.
  Future<void> nextNight() async {
    final sim = _sim!;
    final rows = await _since((sim['nightStartedAt'] as num).toInt());
    // only the first clean build-up counts: a window or the fan changes how the room breathes
    var end = rows.length;
    var top = 0.0;
    for (final (i, r) in rows.indexed) {
      top = math.max(top, r.level);
      if (r.level >= 100 || (top > 20 && r.level < 0.9 * top)) {
        end = i;
        break;
      }
    }
    final learned = learnAirChanges([for (final r in rows.take(end)) Sample(r.at.toDouble(), r.level)]);
    if (learned != null) {
      room['knownAirChanges'] = learned.airChangesPerHour;
      room['learned'] = {'at': now, 'r2': learned.r2, 'minutes': learned.minutes, 'source': 'night ${sim['night']}'};
    }
    final clock = (sim['levels']['t'] as num).toInt();
    var start = tenPm(clock);
    if (start <= clock) start += 24 * hourMs;
    final heater = sim['controls']['heater'] == 'off' ? 'gas-heater' : sim['controls']['heater'] as String;
    sim['night'] = (sim['night'] as num).toInt() + 1;
    sim['nightStartedAt'] = start;
    sim['controls'] = RoomControls(heater: heater).toJson();
    sim['levels'] = RoomLevels(t: start).toJson();
    room['heater'] = heater;
    _finish('closed', say: false);
    room['episode'] = <String, dynamic>{'startedAt': start};
    recent = [];
  }

  Future<List<RoomReading>> _since(int from) async => [
    ...?await history?.call(from),
    for (final r in newReadings)
      if (r.at >= from) r,
  ];

  /// What a visitor may change in the demo room: the window, the door, the heater and the fan.
  Map<String, dynamic> change(Map<String, dynamic> body) {
    final controls = _sim!['controls'] as Map<String, dynamic>;
    void pick(String k, List<Object> allowed) {
      if (allowed.contains(body[k])) controls[k] = body[k];
    }

    pick('window', const ['closed', 'crack', 'open']);
    pick('door', const ['closed', 'ajar']);
    pick('heater', const ['gas-heater', 'angithi', 'off']);
    pick('fan', const [true, false]);
    if (controls['heater'] != 'off') room['heater'] = controls['heater'];
    for (final k in const ['hasFan', 'sensitive']) {
      if (body[k] is bool) room[k] = body[k];
    }
    return controls;
  }

  // ── a reading ──

  /// Weighs one reading, runs tonight's forecast again, and tells the room or starts an alert when it is due.
  /// `airFlag` and `oxygenFlag` are a real box's own alarms, which it raises with or without the internet.
  void read(Reading r, {bool airFlag = false, bool oxygenFlag = false}) {
    // a new box first learns its own clean air: the median of its first ten readings
    if (room['baseline'] == null) {
      final first = [...?(room['calibration'] as List?), r.toJson()];
      if (first.length < 10) {
        room['calibration'] = first;
        return;
      }
      room['baseline'] = Baseline.from([for (final x in first) Reading.fromJson(x as Map<String, dynamic>)]).toJson();
      room.remove('calibration');
    }
    final ix = AirIndex.of(r, Baseline.fromJson(room['baseline'] as Map<String, dynamic>));
    final row = RoomReading(
      roomId: room['roomId'] as String,
      at: r.t,
      level: round1(ix.value),
      driver: ix.driver,
      pm25: r.pm25,
      pm1: r.pm1,
      pm10: r.pm10,
      gas: r.gas,
      air: r.air,
      temp: r.temp,
      rh: r.rh,
      fan: r.fan,
    );
    newReadings.add(row);
    recent = [
      for (final x in recent)
        if (x.at >= r.t - _windowMs && x.at < r.t) x,
      row,
    ];
    final samples = [for (final x in recent) Sample(x.at.toDouble(), x.level, x.driver)];
    // What was learned is how the shut room leaks. Once somebody says the window is open, that leak plus the window
    // is where the oxygen estimate starts, and tonight's own curve corrects it.
    final learned = (room['knownAirChanges'] as num?)?.toDouble();
    final window = switch ((_sim?['controls'] as Map?)?['window']) {
      'open' => Ach.open,
      'crack' => Ach.crack,
      _ => null,
    };
    final known = window == null ? learned : null;
    final described = window == null ? (room['described'] as num?)?.toDouble() : (learned ?? Ach.sealed) + window;
    final f = forecast(samples, knownAirChanges: known, line: line);
    final o = trackOxygen(
      Oxygen.read((room['state'] as Map?)?['oxygen']),
      t: r.t,
      setup: oxygenSetup,
      exhaust: ix.exhaust,
      known: known,
      described: described,
      fast: f,
    );
    _tell(r.t, ix, f, o, samples, airFlag: airFlag, oxygenFlag: oxygenFlag);
    final box = boxOxygenLine(o, oxygenSetup);
    room['state'] = {
      't': r.t,
      'index': ix.value,
      'driver': ix.driver,
      'parts': ix.parts,
      'reading': r.toJson(),
      'forecast': f.toJson(),
      'oxygen': o.toJson(),
      if (box != null) 'boxLine': {'on': box.on, 'off': box.off, 'sentAt': r.t},
      'updatedAt': now,
    };
  }

  /// Decides whether this reading changes the story: a bedtime warning, "safe after all", or danger.
  void _tell(
    int t,
    AirIndex ix,
    Forecast f,
    Oxygen o,
    List<Sample> samples, {
    required bool airFlag,
    required bool oxygenFlag,
  }) {
    var ep = _episode;
    ep['startedAt'] ??= t;
    if (ep['incidentId'] != null && ep['incidentId'] == room['closedIncidentId']) {
      // the alert is over, but the heater may still be on: a new build-up gets a new warning
      ep = room['episode'] = <String, dynamic>{'startedAt': t, 'boxDanger': ep['boxDanger']};
    }
    final alerting = ep['incidentId'] != null;
    final boxSays = airFlag || oxygenFlag;
    final boxRose = boxSays && ep['boxDanger'] != true;
    ep['boxDanger'] = boxSays;

    if (ix.value < clean) {
      ep['cleanSince'] ??= t;
    } else {
      ep.remove('cleanSince');
    }
    if (ep['cleanSince'] != null && t - (ep['cleanSince'] as num) > 10 * minuteMs && !alerting) {
      ep['startedAt'] = t; // clean for ten minutes: the next build-up is a new story
      for (final k in const ['warnedAt', 'warnedFor', 'warnedCause', 'safeAt']) {
        ep.remove(k);
      }
    }

    // Early in a build-up the fit wobbles, so a warning needs the forecast to hold for four readings and two
    // minutes, and "safe" for six readings and three minutes. Either danger can raise the warning; "safe" needs both
    // the air to settle under its line and the oxygen above the low mark.
    final oxygenSoon = o.atHigh != null && o.now > O2.cutoff;
    final soon = f.status == 'danger-soon' || oxygenSoon;
    final calm = (f.status == 'safe' || f.status == 'clear') && o.atHigh == null && o.settle >= O2.low;
    bool held(String name, bool yes, int readings, int minutes) {
      if (!yes) {
        ep.remove('${name}Since');
        ep['${name}Streak'] = 0;
        return false;
      }
      ep['${name}Streak'] = ((ep['${name}Streak'] as num?) ?? 0) + 1;
      ep['${name}Since'] ??= t;
      return ep['${name}Streak'] >= readings && t - (ep['${name}Since'] as num) >= minutes * minuteMs;
    }

    final dangerHeld = held('soon', soon, 4, 2);
    final calmHeld = held('calm', calm, 6, 3);
    final airSure = f.status == 'danger-soon' && (f.fit?.r2 ?? 0) >= 0.9;
    final first = firstDanger(air: airSure ? f : null, oxygen: oxygenSoon ? o : null);
    if (dangerHeld && first != null && (ep['warnedAt'] == null || ep['safeAt'] != null) && !alerting) {
      _say('bedtime', Say.bedtime(first.at, _heater, first.cause));
      ep['warnedAt'] = t;
      ep['warnedFor'] = first.at;
      ep['warnedCause'] = first.cause;
      ep.remove('safeAt');
    }
    final warned = ep['warnedAt'] != null && ep['safeAt'] == null && !alerting;
    if (warned && calmHeld && safeAfterWarning(f, samples, line: line)) {
      _say('safe', Say.safeTonight);
      ep['safeAt'] = t;
    }

    final airNow = f.status == 'danger-now';
    if ((airNow || o.alarm || boxRose) && !alerting) {
      final cause = !airNow && (o.alarm || oxygenFlag) ? 'oxygen' : 'air';
      _startAlert(t, ix.value, cause, o, byBox: !airNow && !o.alarm);
      ep['incidentId'] = incident!.incidentId;
    }
    if (ep['incidentId'] != null) {
      // clear only once the air is under half its line and the oxygen back above the low mark
      if (ix.value < 50 && o.clear) {
        ep['clearSince'] ??= t;
      } else {
        ep.remove('clearSince');
      }
    }
  }

  // ── the night alert: the room, the family, the neighbour, everyone ──

  /// How long each has to answer before the next is woken.
  static const _patience = {'room': 60000, 'family': 120000, 'neighbour': 180000};
  static const _lookEvery = 20000;
  static const _mostLooks = 360;

  void _startAlert(int t, double level, String cause, Oxygen o, {required bool byBox}) {
    incident = Incident(
      roomId: room['roomId'] as String,
      incidentId: DateTime.fromMillisecondsSinceEpoch(t, isUtc: true).toIso8601String(),
      status: 'open',
      startedAt: t,
      openedAt: now,
      level: level,
      cause: cause,
      byBox: byBox,
      oxygen: round1(o.now),
      steps: [],
    );
    _say('alarm', Say.alarm(_heater), alarm: true);
    _step(AlertStep(at: now, step: 'room-alarm', fan: _setFan(true)));
    _waitFor('room');
  }

  void _step(AlertStep s) {
    incident!.steps = [...incident!.steps, s];
    changedIncidents.add(incident!);
  }

  void _waitFor(String who) {
    room['waiting'] = {'step': who, 'since': now};
    room['chain'] = {'step': who, 'due': now + _onClock(_patience[who]!), 'looks': 0};
  }

  void _watch(int looks) {
    room.remove('waiting');
    room['chain'] = {'step': 'watch', 'due': now + _onClock(_lookEvery), 'looks': looks};
  }

  /// The air has been clean for two minutes on the room's clock.
  bool get _isClear {
    final since = _episode['clearSince'] as num?;
    final t = (room['state'] as Map?)?['t'] as num?;
    return _episode['incidentId'] == null || (since != null && t != null && t - since >= 2 * minuteMs);
  }

  void _advanceAlert() {
    final c = _chain;
    if (c == null || incident == null || now < (c['due'] as num)) return;
    if (_isClear) return _finish('closed');
    if (c['step'] == 'watch') {
      final looks = (c['looks'] as num).toInt() + 1;
      return looks >= _mostLooks ? _finish('unresolved') : _watch(looks);
    }
    var step = c['step'] as String;
    while (true) {
      step = switch (step) {
        'room' => 'family',
        'family' => 'neighbour',
        _ => 'everyone',
      };
      final people = [
        for (final p in room['contacts'] as List)
          if (step == 'everyone' || p['role'] == step) p,
      ];
      _step(AlertStep(at: now, step: step, sent: people.length));
      if (people.isNotEmpty) {
        final hi = (room['personHi'] ?? _person) as String;
        final (inHindi, inEnglish) = step == 'neighbour'
            ? (Say.neighbour(hi), Say.neighbour(_person))
            : (Say.family(hi), Say.family(_person));
        room['called'] = {'to': step, 'hi': inHindi.hi, 'en': inEnglish.en, 'at': now};
      }
      if (step == 'everyone') return _watch(0);
      if (people.isNotEmpty) return _waitFor(step);
      // nobody to reach at this step: go straight on to the next
    }
  }

  /// Someone answered. Nobody further is woken, and the air is watched until it is clean.
  bool answer(String by) {
    final w = room['waiting'];
    if (w is! Map || incident == null) return false;
    incident!
      ..ackBy ??= by
      ..ackAt ??= now
      ..status = 'acknowledged';
    _step(AlertStep(at: now, step: 'ack', by: by, waitingAt: w['step'] as String));
    _watch(0);
    return true;
  }

  void _finish(String status, {bool say = true}) {
    final i = incident;
    if (i == null) return;
    if (status == 'closed' && say) {
      _say('all-clear', (hi: Say.allClear((room['personHi'] ?? _person) as String).hi, en: Say.allClear(_person).en));
      _setFan(false);
    }
    i
      ..status = status
      ..closedAt = now;
    changedIncidents.add(i);
    room
      ..['closedIncidentId'] = i.incidentId
      ..remove('waiting')
      ..remove('called')
      ..remove('chain');
    incident = null;
  }

  // ── the room itself ──

  void _say(String kind, Message m, {bool alarm = false}) {
    room['lastMessage'] = {'id': '$kind-$now', 'kind': kind, 'hi': m.hi, 'en': m.en, 'at': now, 'alarm': alarm};
  }

  /// Switches the exhaust fan. A real box asks for its orders each time it sends a reading.
  bool _setFan(bool on) {
    if (room['hasFan'] != true) return false;
    room['fanWanted'] = on;
    final controls = _sim?['controls'] as Map<String, dynamic>?;
    if (controls != null) controls['fan'] = on;
    return true;
  }

  // ── what others may see ──

  /// The room as the pages read it. The night's trace feeds only the oxygen estimate, so it stays here.
  Map<String, dynamic> view() {
    final state = room['state'] as Map?;
    final oxygen = state?['oxygen'] as Map?;
    return {
      for (final e in room.entries)
        if (!const {'chain', 'calibration', 'closedIncidentId'}.contains(e.key)) e.key: e.value,
      if (state != null)
        'state': {
          ...state,
          if (oxygen != null) 'oxygen': {...oxygen}..remove('trace'),
        },
      'sim': ?(_sim == null ? null : {..._sim!, 'pace': pace}),
    };
  }

  RoomSummary summary() {
    final state = room['state'] as Map?;
    final f = Forecast.read(state?['forecast']);
    final o = Oxygen.read(state?['oxygen']);
    final first = firstDanger(air: f, oxygen: o);
    final danger = f.status == 'danger-now' || (o?.alarm ?? false);
    final said = room['lastMessage'] as Map?;
    return RoomSummary(
      roomId: room['roomId'] as String,
      name: room['name'] as String,
      status: danger
          ? 'danger-now'
          : first != null
          ? 'danger-soon'
          : f.status,
      level: ((state?['index'] as num?) ?? 0).toDouble(),
      oxygen: o == null ? null : round1(o.now),
      dangerAt: danger || first == null ? null : DateTime.fromMillisecondsSinceEpoch(first.at.round(), isUtc: true),
      cause: danger ? (f.status == 'danger-now' ? 'air' : 'oxygen') : first?.cause,
      hindi: said?['hi'] as String?,
      english: said?['en'] as String?,
      alarm: said?['alarm'] == true && incident != null,
      waitingFor: (room['waiting'] as Map?)?['step'] as String?,
    );
  }
}
