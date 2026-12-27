import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../engine/reading.dart';
import '../generated/protocol.dart';
import 'room_story.dart';

/// Opens a room, brings its story up to the present, lets `use` do its work, and saves what changed.
///
/// The room's row stays locked for the whole of it, so two people pressing a button at once are taken in turn, and
/// every page sees the same night.
Future<T?> withRoom<T>(
  Session session,
  String roomId,
  Future<T> Function(RoomStory story) use, {
  Map<String, dynamic> Function()? create,
}) => session.db.transaction((tx) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  Future<RoomRecord?> open() => RoomRecord.db.findFirstRow(
    session,
    where: (r) => r.roomId.equals(roomId),
    lockMode: LockMode.forUpdate,
    transaction: tx,
  );
  var record = await open();
  if (record == null) {
    final first = create?.call() ?? (roomId == 'demo' ? RoomStory.demo(now) : null);
    if (first == null) return null;
    // two first visitors at the same moment: one row wins, and both go on with it
    await RoomRecord.db.insert(
      session,
      [RoomRecord(roomId: roomId, state: jsonEncode(first), updatedAt: DateTime.now())],
      ignoreConflicts: true,
      transaction: tx,
    );
    record = (await open())!;
  }
  final room = jsonDecode(record.state) as Map<String, dynamic>;
  final last = ((room['state'] as Map?)?['t'] as num?)?.toInt();
  Future<List<RoomReading>> since(int from) => RoomReading.db.find(
    session,
    where: (r) => r.roomId.equals(roomId) & (r.at >= from),
    orderBy: (r) => r.at,
    transaction: tx,
  );
  final story = RoomStory(
    room,
    now: now,
    recent: last == null ? const [] : await since(last - 40 * minuteMs),
    incident: room['chain'] == null
        ? null
        : await Incident.db.findFirstRow(
            session,
            where: (i) => i.roomId.equals(roomId) & i.status.inSet({'open', 'acknowledged'}),
            orderBy: (i) => i.openedAt.desc(),
            transaction: tx,
          ),
    history: since,
  );
  await story.catchUp();
  final result = await use(story);

  if (story.newReadings.isNotEmpty) {
    await RoomReading.db.insert(session, story.newReadings, transaction: tx);
    // three nights are kept
    await RoomReading.db.deleteWhere(
      session,
      where: (r) => r.roomId.equals(roomId) & (r.at < story.newReadings.last.at - 72 * hourMs),
      transaction: tx,
    );
  }
  for (final i in story.changedIncidents) {
    i.id == null
        ? await Incident.db.insertRow(session, i, transaction: tx)
        : await Incident.db.updateRow(session, i, transaction: tx);
  }
  await RoomRecord.db.updateRow(
    session,
    record.copyWith(state: jsonEncode(room), updatedAt: DateTime.now()),
    transaction: tx,
  );
  return result;
});
