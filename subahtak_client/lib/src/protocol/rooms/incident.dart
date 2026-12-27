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
import 'package:subahtak_client/src/protocol/protocol.dart' as _izz3t1q2;
import '../rooms/alert_step.dart' as _ieyz0knb;

/// One night alert, from the danger line until the air is clean again.
abstract class Incident
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Incident._({
    this.id,
    required this.roomId,
    required this.incidentId,
    required this.status,
    required this.startedAt,
    required this.openedAt,
    required this.level,
    required this.cause,
    required this.byBox,
    required this.oxygen,
    required this.steps,
    this.ackBy,
    this.ackAt,
    this.closedAt,
  });

  factory Incident({
    int? id,
    required String roomId,
    required String incidentId,
    required String status,
    required int startedAt,
    required int openedAt,
    required double level,
    required String cause,
    required bool byBox,
    required double oxygen,
    required List<_ieyz0knb.AlertStep> steps,
    String? ackBy,
    int? ackAt,
    int? closedAt,
  }) = _IncidentImpl;

  factory Incident.fromJson(Map<String, dynamic> jsonSerialization) {
    return Incident(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as String,
      incidentId: jsonSerialization['incidentId'] as String,
      status: jsonSerialization['status'] as String,
      startedAt: jsonSerialization['startedAt'] as int,
      openedAt: jsonSerialization['openedAt'] as int,
      level: (jsonSerialization['level'] as num).toDouble(),
      cause: jsonSerialization['cause'] as String,
      byBox: _isc.BoolJsonExtension.fromJson(jsonSerialization['byBox']),
      oxygen: (jsonSerialization['oxygen'] as num).toDouble(),
      steps: _izz3t1q2.Protocol().deserialize<List<_ieyz0knb.AlertStep>>(
        jsonSerialization['steps'],
      ),
      ackBy: jsonSerialization['ackBy'] as String?,
      ackAt: jsonSerialization['ackAt'] as int?,
      closedAt: jsonSerialization['closedAt'] as int?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String roomId;

  String incidentId;

  /// open, acknowledged, closed or unresolved.
  String status;

  /// On the room's clock.
  int startedAt;

  /// On the real clock.
  int openedAt;

  double level;

  /// air or oxygen.
  String cause;

  /// The box raised its own flag before the server's estimate did.
  bool byBox;

  double oxygen;

  List<_ieyz0knb.AlertStep> steps;

  String? ackBy;

  int? ackAt;

  int? closedAt;

  /// Returns a shallow copy of this [Incident]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Incident copyWith({
    int? id,
    String? roomId,
    String? incidentId,
    String? status,
    int? startedAt,
    int? openedAt,
    double? level,
    String? cause,
    bool? byBox,
    double? oxygen,
    List<_ieyz0knb.AlertStep>? steps,
    String? ackBy,
    int? ackAt,
    int? closedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Incident',
      if (id != null) 'id': id,
      'roomId': roomId,
      'incidentId': incidentId,
      'status': status,
      'startedAt': startedAt,
      'openedAt': openedAt,
      'level': level,
      'cause': cause,
      'byBox': byBox,
      'oxygen': oxygen,
      'steps': steps.toJson(valueToJson: (v) => v.toJson()),
      if (ackBy != null) 'ackBy': ackBy,
      if (ackAt != null) 'ackAt': ackAt,
      if (closedAt != null) 'closedAt': closedAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Incident',
      if (id != null) 'id': id,
      'roomId': roomId,
      'incidentId': incidentId,
      'status': status,
      'startedAt': startedAt,
      'openedAt': openedAt,
      'level': level,
      'cause': cause,
      'byBox': byBox,
      'oxygen': oxygen,
      'steps': steps.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      if (ackBy != null) 'ackBy': ackBy,
      if (ackAt != null) 'ackAt': ackAt,
      if (closedAt != null) 'closedAt': closedAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _IncidentImpl extends Incident {
  _IncidentImpl({
    int? id,
    required String roomId,
    required String incidentId,
    required String status,
    required int startedAt,
    required int openedAt,
    required double level,
    required String cause,
    required bool byBox,
    required double oxygen,
    required List<_ieyz0knb.AlertStep> steps,
    String? ackBy,
    int? ackAt,
    int? closedAt,
  }) : super._(
         id: id,
         roomId: roomId,
         incidentId: incidentId,
         status: status,
         startedAt: startedAt,
         openedAt: openedAt,
         level: level,
         cause: cause,
         byBox: byBox,
         oxygen: oxygen,
         steps: steps,
         ackBy: ackBy,
         ackAt: ackAt,
         closedAt: closedAt,
       );

  /// Returns a shallow copy of this [Incident]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Incident copyWith({
    Object? id = _Undefined,
    String? roomId,
    String? incidentId,
    String? status,
    int? startedAt,
    int? openedAt,
    double? level,
    String? cause,
    bool? byBox,
    double? oxygen,
    List<_ieyz0knb.AlertStep>? steps,
    Object? ackBy = _Undefined,
    Object? ackAt = _Undefined,
    Object? closedAt = _Undefined,
  }) {
    return Incident(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      incidentId: incidentId ?? this.incidentId,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      openedAt: openedAt ?? this.openedAt,
      level: level ?? this.level,
      cause: cause ?? this.cause,
      byBox: byBox ?? this.byBox,
      oxygen: oxygen ?? this.oxygen,
      steps: steps ?? this.steps.map((e0) => e0.copyWith()).toList(),
      ackBy: ackBy is String? ? ackBy : this.ackBy,
      ackAt: ackAt is int? ? ackAt : this.ackAt,
      closedAt: closedAt is int? ? closedAt : this.closedAt,
    );
  }
}
