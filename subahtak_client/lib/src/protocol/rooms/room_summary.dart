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

/// A room in a few words, for an app or a screen that has no space for the charts.
abstract class RoomSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomSummary._({
    required this.roomId,
    required this.name,
    required this.status,
    required this.level,
    this.oxygen,
    this.dangerAt,
    this.cause,
    this.hindi,
    this.english,
    required this.alarm,
    this.waitingFor,
  });

  factory RoomSummary({
    required String roomId,
    required String name,
    required String status,
    required double level,
    double? oxygen,
    DateTime? dangerAt,
    String? cause,
    String? hindi,
    String? english,
    required bool alarm,
    String? waitingFor,
  }) = _RoomSummaryImpl;

  factory RoomSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomSummary(
      roomId: jsonSerialization['roomId'] as String,
      name: jsonSerialization['name'] as String,
      status: jsonSerialization['status'] as String,
      level: (jsonSerialization['level'] as num).toDouble(),
      oxygen: (jsonSerialization['oxygen'] as num?)?.toDouble(),
      dangerAt: jsonSerialization['dangerAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['dangerAt']),
      cause: jsonSerialization['cause'] as String?,
      hindi: jsonSerialization['hindi'] as String?,
      english: jsonSerialization['english'] as String?,
      alarm: _isc.BoolJsonExtension.fromJson(jsonSerialization['alarm']),
      waitingFor: jsonSerialization['waitingFor'] as String?,
    );
  }

  String roomId;

  String name;

  /// learning, clear, safe, danger-soon or danger-now.
  String status;

  /// The Smoke-Gas Index now.
  double level;

  /// The oxygen estimate now, in percent.
  double? oxygen;

  /// When the room is expected to turn dangerous, on the room's clock.
  DateTime? dangerAt;

  /// air or oxygen.
  String? cause;

  /// The last thing the room was told.
  String? hindi;

  String? english;

  /// Whether the alarm is sounding.
  bool alarm;

  /// Who is being waited for: room, family or neighbour.
  String? waitingFor;

  /// Returns a shallow copy of this [RoomSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomSummary copyWith({
    String? roomId,
    String? name,
    String? status,
    double? level,
    double? oxygen,
    DateTime? dangerAt = const _isc.$UndefinedDateTime(),
    String? cause,
    String? hindi,
    String? english,
    bool? alarm,
    String? waitingFor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomSummary',
      'roomId': roomId,
      'name': name,
      'status': status,
      'level': level,
      if (oxygen != null) 'oxygen': oxygen,
      if (dangerAt != null) 'dangerAt': dangerAt?.toJson(),
      if (cause != null) 'cause': cause,
      if (hindi != null) 'hindi': hindi,
      if (english != null) 'english': english,
      'alarm': alarm,
      if (waitingFor != null) 'waitingFor': waitingFor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomSummary',
      'roomId': roomId,
      'name': name,
      'status': status,
      'level': level,
      if (oxygen != null) 'oxygen': oxygen,
      if (dangerAt != null) 'dangerAt': dangerAt?.toJson(),
      if (cause != null) 'cause': cause,
      if (hindi != null) 'hindi': hindi,
      if (english != null) 'english': english,
      'alarm': alarm,
      if (waitingFor != null) 'waitingFor': waitingFor,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomSummaryImpl extends RoomSummary {
  _RoomSummaryImpl({
    required String roomId,
    required String name,
    required String status,
    required double level,
    double? oxygen,
    DateTime? dangerAt,
    String? cause,
    String? hindi,
    String? english,
    required bool alarm,
    String? waitingFor,
  }) : super._(
         roomId: roomId,
         name: name,
         status: status,
         level: level,
         oxygen: oxygen,
         dangerAt: dangerAt,
         cause: cause,
         hindi: hindi,
         english: english,
         alarm: alarm,
         waitingFor: waitingFor,
       );

  /// Returns a shallow copy of this [RoomSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomSummary copyWith({
    String? roomId,
    String? name,
    String? status,
    double? level,
    Object? oxygen = _Undefined,
    DateTime? dangerAt = const _isc.$UndefinedDateTime(),
    Object? cause = _Undefined,
    Object? hindi = _Undefined,
    Object? english = _Undefined,
    bool? alarm,
    Object? waitingFor = _Undefined,
  }) {
    return RoomSummary(
      roomId: roomId ?? this.roomId,
      name: name ?? this.name,
      status: status ?? this.status,
      level: level ?? this.level,
      oxygen: oxygen is double? ? oxygen : this.oxygen,
      dangerAt: dangerAt is _isc.UndefinedSentinel ? this.dangerAt : dangerAt,
      cause: cause is String? ? cause : this.cause,
      hindi: hindi is String? ? hindi : this.hindi,
      english: english is String? ? english : this.english,
      alarm: alarm ?? this.alarm,
      waitingFor: waitingFor is String? ? waitingFor : this.waitingFor,
    );
  }
}
