import 'package:subahtak_server/src/generated/protocol.dart';
import 'package:subahtak_server/src/night/rooms.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

/// The rooms through the real server and its database.
void main() {
  withServerpod('A room', rollbackDatabase: RollbackDatabase.disabled, (sessions, endpoints) {
    tearDown(() async {
      final session = sessions.build();
      await RoomReading.db.deleteWhere(session, where: (r) => r.roomId.equals('demo'));
      await Incident.db.deleteWhere(session, where: (r) => r.roomId.equals('demo'));
      await RoomRecord.db.deleteWhere(session, where: (r) => r.roomId.equals('demo'));
    });

    test('opens on the first look and is kept', () async {
      final session = sessions.build();
      final first = await withRoom(session, 'demo', (s) async => s.room['person']);
      expect(first, 'Dadi');
      expect(await RoomRecord.db.count(session, where: (r) => r.roomId.equals('demo')), 1);
    });

    test('ten first visitors at once make one room', () async {
      final session = sessions.build();
      await Future.wait([for (var i = 0; i < 10; i++) withRoom(session, 'demo', (s) async => i)]);
      expect(await RoomRecord.db.count(session, where: (r) => r.roomId.equals('demo')), 1);
    });

    test('ten people changing it at once lose nothing', () async {
      final session = sessions.build();
      await withRoom(session, 'demo', (s) async => s.room['taps'] = 0);
      await Future.wait([
        for (var i = 0; i < 10; i++) withRoom(session, 'demo', (s) async => s.room['taps'] = (s.room['taps'] as int) + 1),
      ]);
      expect(await withRoom(session, 'demo', (s) async => s.room['taps']), 10);
    });

    test('an unknown room stays unknown', () async {
      expect(await withRoom(sessions.build(), 'nobody', (s) async => 1), isNull);
    });
  });
}
