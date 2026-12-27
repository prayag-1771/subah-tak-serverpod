import 'dart:async';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'rooms.dart';

/// A room for a Flutter app, through the generated client: `client.room.look('demo')`.
/// The website reads the same rooms over plain JSON (see `web/api_route.dart`).
class RoomEndpoint extends Endpoint {
  /// The room right now, in a few words. Null when there is no such room.
  Future<RoomSummary?> look(Session session, String roomId) =>
      withRoom(session, roomId, (story) async => story.summary());

  /// The room every few seconds, for as long as the app listens.
  Stream<RoomSummary> watch(Session session, String roomId) async* {
    while (true) {
      final s = await look(session, roomId);
      if (s == null) return;
      yield s;
      await Future<void>.delayed(const Duration(seconds: 3));
    }
  }

  /// "I'm awake", "I'm going": stops the alert from waking anyone further. False when nobody was being waited for.
  Future<bool> answer(Session session, String roomId, String by) async =>
      await withRoom(session, roomId, (story) async => story.answer(_who(by))) ?? false;
}

String _who(String by) {
  final s = by.trim();
  return s.isEmpty ? 'the room' : s.substring(0, s.length > 40 ? 40 : s.length);
}
