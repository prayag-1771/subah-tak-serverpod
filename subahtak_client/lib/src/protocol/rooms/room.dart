/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// A room: who sleeps there, what its box last said, and tonight's story so far.
abstract class RoomRecord
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomRecord._({
    this.id,
    required this.roomId,
    required this.state,
    required this.updatedAt,
  });

  factory RoomRecord({
    int? id,
    required String roomId,
    required String state,
    required DateTime updatedAt,
  }) = _RoomRecordImpl;

  factory RoomRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomRecord(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as String,
      state: jsonSerialization['state'] as String,
      updatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// The short name in the room's link, such as `demo`.
  String roomId;

  /// The room's whole state as JSON. One request changes it at a time, with the row locked.
  String state;

  DateTime updatedAt;

  /// Returns a shallow copy of this [RoomRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomRecord copyWith({
    int? id,
    String? roomId,
    String? state,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomRecord',
      if (id != null) 'id': id,
      'roomId': roomId,
      'state': state,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomRecord',
      if (id != null) 'id': id,
      'roomId': roomId,
      'state': state,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomRecordImpl extends RoomRecord {
  _RoomRecordImpl({
    int? id,
    required String roomId,
    required String state,
    required DateTime updatedAt,
  }) : super._(
         id: id,
         roomId: roomId,
         state: state,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [RoomRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomRecord copyWith({
    Object? id = _Undefined,
    String? roomId,
    String? state,
    DateTime? updatedAt,
  }) {
    return RoomRecord(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      state: state ?? this.state,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
