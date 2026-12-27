import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../engine/ask.dart';
import '../engine/reading.dart';
import '../engine/room.dart';
import '../generated/protocol.dart';
import '../night/room_story.dart';
import '../night/rooms.dart';
import '../night/tonight.dart';

/// The website's own API: plain JSON under `/api`.
class ApiRoute extends Route {
  ApiRoute() : super(methods: {Method.get, Method.post});

  static final _roomId = RegExp(r'^[a-z0-9-]{1,32}$');
  static const _mostBytes = 100000;
  static final _knowledge = Knowledge.read(Directory('web/knowledge'));

  @override
  void injectIn(RelicRouter router) => router
    ..get('/api/**', asHandler)
    ..post('/api/**', asHandler);

  @override
  Future<Result> handleCall(Session session, Request request) async {
    final path = request.url.pathSegments.skip(1).where((s) => s.isNotEmpty).toList();
    final post = request.method == Method.post;
    var body = const <String, dynamic>{};
    if (post) {
      try {
        final text = await request.readAsString(maxLength: _mostBytes);
        final json = text.trim().isEmpty ? const <String, dynamic>{} : jsonDecode(text);
        if (json is! Map<String, dynamic>) return _json(400, {'error': 'send a JSON object'});
        body = json;
      } on MaxBodySizeExceeded {
        return _json(413, {'error': 'too much at once'});
      } on FormatException {
        return _json(400, {'error': 'that is not JSON'});
      }
    }
    switch (path) {
      case ['ward'] when !post:
        return _json(200, await wardTonight(session));
      case ['tonight'] when !post:
        return _json(200, await callsTonight(session));
      case ['air'] when post:
        return _air(body);
      case ['ask'] when post:
        final lang = body['lang'];
        return _json(200, _knowledge.answer('${body['q'] ?? ''}', lang == 'hi' || lang == 'en' ? lang as String : null));
      case ['rooms', final id, ...final action] when _roomId.hasMatch(id):
        final what = action.join('/');
        return post ? _act(session, request, id, what, body) : _look(session, request, id, what);
    }
    return _json(404, {'error': 'not found'});
  }

  Future<Result> _look(Session session, Request request, String id, String what) async {
    if (what == 'incidents') {
      final rows = await Incident.db.find(
        session,
        where: (i) => i.roomId.equals(id),
        orderBy: (i) => i.openedAt.desc(),
        limit: 10,
      );
      return _json(200, [for (final i in rows) i.toJson()..remove('id')]);
    }
    if (what == 'readings') {
      final asked = int.tryParse(request.url.queryParameters['minutes'] ?? '') ?? 120;
      final minutes = asked.clamp(1, 12 * 60);
      final last = await withRoom(session, id, (s) async => ((s.room['state'] as Map?)?['t'] as num?)?.toInt());
      if (last == null) return _json(200, const <Object>[]);
      final rows = await RoomReading.db.find(
        session,
        where: (r) => r.roomId.equals(id) & (r.at > last - minutes * minuteMs) & (r.at <= last),
        orderBy: (r) => r.at,
        limit: 3000,
      );
      return _json(200, [
        for (final r in rows)
          {
            't': r.at,
            'index': r.level,
            'driver': r.driver,
            'pm25': r.pm25,
            'pm1': ?r.pm1,
            'pm10': ?r.pm10,
            'gas': r.gas,
            'air': r.air,
            'temp': r.temp,
            'rh': r.rh,
            'fan': r.fan,
          },
      ]);
    }
    if (what != '') return _json(404, {'error': 'not found'});
    final room = await withRoom(session, id, (s) async => s.view());
    return room == null ? _json(404, {'error': 'room not found'}) : _json(200, room);
  }

  Future<Result> _act(Session session, Request request, String id, String what, Map<String, dynamic> body) async {
    Future<Result> demoOnly(Future<Object> Function(RoomStory s) use) async {
      final r = await withRoom<Object?>(session, id, (s) async => s.room['kind'] == 'sim' ? await use(s) : null);
      return r == null ? _json(400, {'error': 'only the simulated room can be changed from here'}) : _json(200, r);
    }

    switch (what) {
      case 'ack':
        final by = '${body['by'] ?? 'room'}';
        final ok = await withRoom(session, id, (s) async => s.answer(by.substring(0, by.length.clamp(0, 40))));
        return _json(200, {'released': ok ?? false});
      case 'controls':
        return demoOnly((s) async => {'controls': s.change(body)});
      case 'describe':
        final d = RoomDescription.read(body['description']);
        if (d == null) return _json(400, {'error': _describe});
        return demoOnly((s) async {
          s.room['description'] = d.toJson();
          s.room['described'] = d.shutAirChanges();
          return {'described': s.room['described']};
        });
      case 'sim':
        return demoOnly((s) async {
          final sim = s.room['sim'] as Map<String, dynamic>;
          final speed = body['speed'];
          if (speed is num) sim['speed'] = speed.clamp(1, 60).toInt();
          switch (body['action']) {
            case 'pause':
              sim['running'] = false;
            case 'start':
              sim['running'] = true;
              sim['playedAt'] = s.now;
            case 'next-night':
              await s.nextNight();
              sim['running'] = true;
              sim['playedAt'] = s.now;
          }
          return {'night': sim['night'], 'running': sim['running'], 'speed': sim['speed']};
        });
      case 'reading':
        return _fromBox(session, request, id, body);
    }
    return _json(404, {'error': 'not found'});
  }

  /// A real box sends its readings here, with its key, and gets its orders back: the fan, and its own oxygen line,
  /// which it keeps in case the internet goes.
  Future<Result> _fromBox(Session session, Request request, String id, Map<String, dynamic> body) async {
    final key = session.passwords['boxKey'];
    if (key == null || key.isEmpty) return _json(503, {'error': 'no box key is set on this server'});
    if (request.headers['x-box-key']?.firstOrNull != key) return _json(403, {'error': 'wrong box key'});
    if (id == 'demo') return _json(400, {'error': 'the demo room is simulated'});
    if (body['gas'] is! num || body['air'] is! num || body['pm25'] is! num) {
      return _json(400, {'error': 'a reading needs pm25, gas and air'});
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final orders = await withRoom(session, id, (s) async {
      s.read(
        Reading.fromJson({...body, 't': body['t'] is num ? body['t'] : now}),
        airFlag: body['localDanger'] == true,
        oxygenFlag: body['oxyDanger'] == true,
      );
      return {
        'fan': s.room['fanWanted'] == true,
        'line': s.line,
        'oxygenLine': (s.room['state'] as Map?)?['boxLine'],
        'say': (s.room['lastMessage'] as Map?)?['kind'],
      };
    }, create: () => RoomStory.device(id));
    return _json(200, orders);
  }

  static const _describe = 'describe each room with size, build, windows, frame, vent, doorGap and floor';

  Result _air(Map<String, dynamic> body) {
    final asked = body['rooms'];
    if (asked is! List || asked.isEmpty || asked.length > 250) return _json(400, {'error': 'send 1 to 250 rooms'});
    final rooms = [for (final r in asked) RoomDescription.read(r)];
    if (rooms.contains(null)) return _json(400, {'error': _describe});
    return _json(200, {
      'ach': [for (final r in rooms) r!.shutAirChanges()],
      'model': 'leak formula',
      'ms': 0,
    });
  }
}

Response _json(int status, Object? body) => Response(
  status,
  body: Body.fromString(jsonEncode(body), mimeType: MimeType.json),
  headers: Headers.build((h) => h.cacheControl = CacheControlHeader(noStore: true)),
);
