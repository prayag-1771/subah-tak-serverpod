import 'package:subahtak_server/src/night/room_story.dart';
import 'package:test/test.dart';

/// The room's story, without a database: who is told what, who is woken, and what a pause does.
void main() {
  const start = 1798389000000; // 27 December 2026, 10 PM in India

  RoomStory tonight(int now, {Map<String, Object> controls = const {}, int speed = 60}) {
    final room = RoomStory.demo(now);
    final sim = room['sim'] as Map<String, dynamic>;
    sim['speed'] = speed;
    (sim['controls'] as Map<String, dynamic>).addAll(controls);
    return RoomStory(room, now: now);
  }

  /// Plays on, a look every two seconds as a page does, until `done` or the time is up.
  Future<bool> playUntil(RoomStory s, bool Function() done, {int seconds = 900}) async {
    for (var i = 0; i < seconds ~/ 2; i++) {
      s.now += 2000;
      await s.catchUp();
      s.recent = [...s.recent, ...s.newReadings];
      s.newReadings.clear();
      if (done()) return true;
    }
    return false;
  }

  String? waiting(RoomStory s) => (s.room['waiting'] as Map?)?['step'] as String?;
  String? said(RoomStory s) => (s.room['lastMessage'] as Map?)?['kind'] as String?;

  test('an angithi in a shut room: warned at bedtime, long before the alarm', () async {
    final s = tonight(start, controls: {'heater': 'angithi'});
    s.room['heater'] = 'angithi';
    expect(await playUntil(s, () => said(s) == 'bedtime'), isTrue);
    final warned = s.now;
    expect(s.incident, isNull);
    expect(await playUntil(s, () => s.incident != null), isTrue);
    expect(s.now - warned, greaterThan(5000), reason: 'five real seconds are five minutes of this night');
    expect(waiting(s), 'room');
  });

  test('nobody answers: the family after 1 minute, next door 2 later, everyone 3 later', () async {
    final s = tonight(start, controls: {'heater': 'angithi'});
    s.room
      ..['heater'] = 'angithi'
      ..['hasFan'] = false;
    await playUntil(s, () => s.incident != null);
    // while an alarm waits, the simulated night runs at no more than five times the real clock
    expect(s.pace, 5);
    int minute() => ((s.room['state'] as Map)['t'] as int) ~/ 60000;
    final opened = minute();
    await playUntil(s, () => waiting(s) == 'family');
    expect(minute() - opened, closeTo(1, 1));
    expect((s.room['called'] as Map)['to'], 'family');
    await playUntil(s, () => waiting(s) == 'neighbour');
    expect(minute() - opened, closeTo(3, 1));
    await playUntil(s, () => waiting(s) == null);
    expect(minute() - opened, closeTo(6, 1));
    expect(s.incident!.steps.map((x) => x.step), containsAllInOrder(['family', 'neighbour', 'everyone']));
  });

  test('one tap stops the calls, and the alert closes when the air is clean', () async {
    final s = tonight(start, controls: {'heater': 'angithi'});
    s.room['heater'] = 'angithi';
    expect(s.answer('too early'), isFalse);
    expect(await playUntil(s, () => waiting(s) == 'family'), isTrue);
    expect((s.room['sim'] as Map)['controls']['fan'], isTrue, reason: 'the fan went on with the alarm');
    final incident = s.incident!;
    expect(s.answer('Her son, in Delhi'), isTrue);
    expect(incident.status, 'acknowledged');
    expect(incident.ackBy, 'Her son, in Delhi');
    s.change({'window': 'open', 'heater': 'off'});
    expect(await playUntil(s, () => s.incident == null), isTrue);
    expect(incident.status, 'closed');
    expect(incident.steps.where((x) => x.step == 'neighbour'), isEmpty);
    expect(said(s), 'all-clear');
    expect(s.room.containsKey('waiting'), isFalse);
  });

  test('while nobody looks, the night and its timers wait', () async {
    final s = tonight(start, controls: {'heater': 'angithi'});
    s.room['heater'] = 'angithi';
    await playUntil(s, () => waiting(s) == 'room');
    final minute = (s.room['state'] as Map)['t'] as int;
    s.now += 3 * 3600 * 1000; // three hours with no visitor
    await s.catchUp();
    expect(((s.room['state'] as Map)['t'] as int) - minute, lessThanOrEqualTo(90 * 60 * 1000));
    expect(waiting(s), isNot('neighbour'));
  });

  test('a visitor who comes back after a minute finds the same night as one who watched', () async {
    final watched = tonight(start, controls: {'heater': 'angithi'}, speed: 20)..room['heater'] = 'angithi';
    final cameBack = tonight(start, controls: {'heater': 'angithi'}, speed: 20)..room['heater'] = 'angithi';
    await playUntil(watched, () => false, seconds: 60);
    cameBack.now += 60000;
    await cameBack.catchUp();
    expect(cameBack.room['state'], watched.room['state']);
    expect(said(cameBack), said(watched));
    expect(said(cameBack), 'bedtime');
  });

  for (final heater in ['gas-heater', 'angithi']) {
    test('window open all night with the $heater: nobody is woken, and the oxygen shown agrees with "safe"', () async {
      final s = tonight(start, controls: {'window': 'open', 'heater': heater});
      s.room['heater'] = heater;
      var lowest = 21.0;
      var furthest = 0.0;
      final woken = await playUntil(s, () {
        final shown = (((s.room['state'] as Map?)?['oxygen'] as Map?)?['now'] as num?)?.toDouble();
        final truth = (((s.room['sim'] as Map)['levels'] as Map?)?['o2'] as num?)?.toDouble();
        if (shown != null && truth != null) {
          lowest = shown < lowest ? shown : lowest;
          furthest = (shown - truth).abs() > furthest ? (shown - truth).abs() : furthest;
        }
        return s.incident != null;
      }, seconds: 500);
      expect(woken, isFalse);
      expect(said(s), isNot('bedtime'));
      expect(lowest, greaterThan(20));
      expect(furthest, lessThan(0.5));
    });
  }

  test('what a page is sent holds no inner bookkeeping', () async {
    final s = tonight(start);
    await playUntil(s, () => false, seconds: 60);
    final v = s.view();
    expect(v.keys, isNot(contains('chain')));
    expect(v['state'], isA<Map>());
  });
}
