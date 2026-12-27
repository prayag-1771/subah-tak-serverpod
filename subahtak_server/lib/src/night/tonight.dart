import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../engine/ward.dart';
import '../generated/protocol.dart';
import 'rooms.dart';

/// Tonight's forecast for every area: asked once an evening and kept, or the saved night, labelled as such.
Future<Map<String, NightWeather>> tonightsWeather(Session session, List<Area> areas, WardNight n) async {
  final key = 'weather ${n.date}';
  final kept = await Kept.db.findFirstRow(session, where: (k) => k.key.equals(key));
  if (kept != null) {
    final hours = jsonDecode(kept.value) as Map<String, dynamic>;
    if (areas.every((a) => hours[a.id] != null)) {
      return {
        for (final a in areas)
          a.id: NightWeather(
            [for (final h in hours[a.id] as List) NightHour.read(h)],
            'cached',
            kept.at.millisecondsSinceEpoch,
          ),
      };
    }
  }
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
  try {
    final request = await client.getUrl(openMeteoUrl(areas));
    final response = await request.close().timeout(const Duration(seconds: 6));
    if (response.statusCode != 200) throw HttpException('Open-Meteo answered ${response.statusCode}');
    final body = jsonDecode(await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 6)));
    final now = DateTime.now();
    final got = parseOpenMeteo(body, n, now.millisecondsSinceEpoch);
    final found = {
      for (final (i, a) in areas.indexed)
        if (i < got.length) a.id: ?got[i],
    };
    if (found.length == areas.length) {
      await Kept.db.insert(session, [
        Kept(
          key: key,
          value: jsonEncode({
            for (final e in found.entries) e.key: [for (final h in e.value.hours) h.toJson()],
          }),
          at: now,
        ),
      ], ignoreConflicts: true);
    }
    return {for (final a in areas) a.id: found[a.id] ?? savedNight(n, a.id)};
  } catch (e) {
    session.log('The weather forecast could not be fetched: $e', level: LogLevel.warning);
    return {for (final a in areas) a.id: savedNight(n, a.id)};
  } finally {
    client.close(force: true);
  }
}

/// The health worker's list for tonight. Every household on it is made up; the weather is real, and one of the rooms
/// is the live demo room.
Future<Map<String, dynamic>> wardTonight(Session session) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  final n = WardNight.of(now);
  final areas = sampleAreas();
  final weather = await tonightsWeather(session, areas, n);
  final demo = areas.expand((a) => a.rooms).firstWhere((r) => r.id == wardDemoRoom);
  await withRoom(session, 'demo', (story) async {
    final room = story.room;
    demo
      ..box = true
      ..phone = true
      ..tonight = BoxReport.ofRoom(room, n, now)
      ..heater = room['heater'] as String
      ..sensitive = room['sensitive'] == true
      ..sleepers = story.oxygenSetup.sleepers
      ..size = story.oxygenSetup.size;
  });
  final rooms = areas.expand((a) => a.rooms);
  return {
    'night': n.toJson(),
    'generatedAt': now,
    'air': {'described': rooms.where((r) => r.description != null).length, 'rooms': rooms.length},
    'demo': {'linked': true, 'online': demo.tonight?.online ?? false},
    'areas': wardReport(areas, weather, n),
  };
}

/// A night colder than this before 7 AM is a night to call families at bedtime. Our own line, not an official one.
const coldNight = 8.0;

/// Which areas would get the bedtime call tonight. Nobody is dialled: no phone line is connected.
Future<Map<String, dynamic>> callsTonight(Session session) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  final n = WardNight.of(now);
  final areas = sampleAreas();
  final weather = await tonightsWeather(session, areas, n);
  return {
    'at': now,
    'date': n.date,
    'threshold': coldNight,
    'source': weather.values.first.source,
    'areas': [
      for (final a in areas)
        () {
          final temps = [
            for (final h in weather[a.id]!.hours)
              if (h.t >= n.bedtime - 3600000 && h.t <= n.morning + 3600000) h.temp,
          ];
          final low = temps.reduce((x, y) => x < y ? x : y);
          return {'id': a.id, 'name': a.city, 'nameHi': a.cityHi, 'low': low, 'cold': low <= coldNight};
        }(),
    ],
  };
}
