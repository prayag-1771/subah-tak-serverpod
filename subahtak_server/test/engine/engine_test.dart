import 'dart:convert';
import 'dart:io';

import 'package:subahtak_server/src/engine/ask.dart';
import 'package:subahtak_server/src/engine/forecast.dart';
import 'package:subahtak_server/src/engine/messages.dart';
import 'package:subahtak_server/src/engine/oxygen.dart';
import 'package:subahtak_server/src/engine/reading.dart';
import 'package:subahtak_server/src/engine/room.dart';
import 'package:subahtak_server/src/engine/ward.dart';
import 'package:test/test.dart';

/// The page works out the same forecasts in the browser with its own engine (`core/`). `reference.json` holds that
/// engine's answers; the server's must be the same, number for number.
final Map<String, dynamic> _ref = jsonDecode(File('test/reference.json').readAsStringSync());

void _same(Object? got, Object? want, String what) {
  if (want is num) {
    expect(got, isA<num>(), reason: '$what: $got, not $want');
    final near = want.abs() > 1e11 ? 2.0 : 1e-6 * (1 + want.abs());
    expect((got as num).toDouble(), closeTo(want.toDouble(), near), reason: what);
  } else if (want is Map) {
    final had = (got as Map).keys.toSet();
    expect(had, want.keys.toSet(), reason: '$what: fields');
    for (final k in want.keys) {
      _same(got[k], want[k], '$what.$k');
    }
  } else if (want is List) {
    expect((got as List).length, want.length, reason: '$what: length');
    for (var i = 0; i < want.length; i++) {
      _same(got[i], want[i], '$what[$i]');
    }
  } else {
    expect(got, want, reason: what);
  }
}

void main() {
  for (final (k, n) in (_ref['nights'] as List).indexed) {
    test('night ${k + 1} plays and is forecast the same', () {
      final sim = RoomSim(DateTime.utc(2026, 12, 20, 16, 30).millisecondsSinceEpoch, seed: n['seed']);
      final rows = <Sample>[];
      Oxygen? o;
      final checks = {for (final c in n['checks']) c['i']: c};
      double? d(Object? x) => (x as num?)?.toDouble();
      for (var i = 0; i < n['frames']; i++) {
        final open = n['openAt'] != null && i >= n['openAt'];
        final c = RoomControls.fromJson({
          ...n['controls'],
          if (open) 'window': 'open',
        }, leak: d(n['controls']['leak']));
        final r = sim.step(30000, c);
        final ix = AirIndex.of(r, Baseline.standard);
        rows.add(Sample(r.t.toDouble(), round1(ix.value), ix.driver));
        final f = forecast([
          for (final x in rows)
            if (x.t >= r.t - 40 * minuteMs) x,
        ], knownAirChanges: d(n['known']));
        final setup = OxygenSetup(heater: c.heater, sleepers: c.sleepers, size: c.size);
        o = trackOxygen(
          o,
          t: r.t,
          setup: setup,
          exhaust: ix.exhaust,
          known: d(n['known']),
          described: d(n['described']),
          fast: f,
        );
        final want = checks[i];
        if (want == null) continue;
        final line = boxOxygenLine(o, setup);
        _same({
          'i': i,
          'r': r.toJson(),
          'index': ix.value,
          'status': f.status,
          'at': f.at,
          'settle': f.settle,
          'r2': f.fit?.r2,
          'k': f.airChangesPerHour,
          'o2': o.now,
          'o2At': o.at,
          'o2High': o.atHigh,
          'source': o.source,
          'ach': o.ach,
          'o2settle': o.settle,
          'line': line == null ? null : {'on': line.on, 'off': line.off},
          'first': firstDanger(air: f, oxygen: o)?.at,
          'truth': sim.levels.o2,
        }, want, 'frame $i');
      }
      final l = learnAirChanges(rows.sublist(0, 150));
      _same(
        l == null ? null : {'airChangesPerHour': l.airChangesPerHour, 'r2': l.r2, 'minutes': l.minutes},
        n['learned'],
        'learned',
      );
    });
  }

  test('a described room leaks the same', () {
    for (final (i, x) in (_ref['leaks'] as List).indexed) {
      final d = RoomDescription.read(x['d'])!;
      _same(d.shutAirChanges(), x['ach'], 'room $i');
      _same(d.onNight(i), x['night'], 'room $i, its night');
    }
    expect(RoomDescription.read({'size': 1, 'build': 'straw'}), isNull);
  });

  test('every sentence is the same, in Hindi and English', () {
    for (final w in _ref['words']) {
      void say(Message m, String k) {
        expect(m.hi, w[k]['hi']);
        expect(m.en, w[k]['en']);
      }

      say(Say.bedtime(w['at'], 'angithi', 'air'), 'a');
      say(Say.bedtime(w['at'], 'gas-heater', 'oxygen'), 'o');
      say(Say.alarm('gas-heater'), 'al');
      say(Say.family('Dadi'), 'f');
      say(Say.neighbour('Dadi'), 'n');
      say(Say.allClear('Dadi'), 'c');
      say(Say.safeTonight, 's');
    }
  });

  test("the health worker's list is the same", () {
    final w = _ref['ward'];
    final n = WardNight.of(w['now']);
    _same(n.toJson(), w['n'], 'night');
    final areas = sampleAreas();
    for (final (i, a) in areas.indexed) {
      _same([for (final r in a.rooms) r.toJson()], w['areas'][i]['rooms'], a.id);
    }
    _same(wardReport(areas, {for (final a in areas) a.id: savedNight(n, a.id)}, n), w['report'], 'report');
  });

  test('questions get the same answers, and the same refusals', () {
    final k = Knowledge.read(Directory('web/knowledge'));
    for (final x in _ref['asks']) {
      final String q = x['q'];
      expect(askLanguage(q), x['lang'], reason: q);
      expect(screenQuestion(q), x['no'], reason: q);
      if (x['no'] != null) continue;
      final hits = k.search(q, x['lang']);
      expect([for (final h in hits) '${h.passage.doc.lang}/${h.passage.key}'], [for (final h in x['hits']) h['key']], reason: q);
      final a = k.answer(q);
      expect(a['answer'], x['answer'] == '' ? askRefusal('nothing', x['lang']) : x['answer'], reason: q);
    }
  });
}
