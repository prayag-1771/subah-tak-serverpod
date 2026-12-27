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

/// One step of a night alert: who was told, when, and who answered.
abstract class AlertStep
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AlertStep._({
    required this.at,
    required this.step,
    this.sent,
    this.fan,
    this.by,
    this.waitingAt,
  });

  factory AlertStep({
    required int at,
    required String step,
    int? sent,
    bool? fan,
    String? by,
    String? waitingAt,
  }) = _AlertStepImpl;

  factory AlertStep.fromJson(Map<String, dynamic> jsonSerialization) {
    return AlertStep(
      at: jsonSerialization['at'] as int,
      step: jsonSerialization['step'] as String,
      sent: jsonSerialization['sent'] as int?,
      fan: jsonSerialization['fan'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['fan']),
      by: jsonSerialization['by'] as String?,
      waitingAt: jsonSerialization['waitingAt'] as String?,
    );
  }

  int at;

  String step;

  /// How many people it reached.
  int? sent;

  /// Whether the room's exhaust fan was switched on.
  bool? fan;

  String? by;

  /// The step that was waiting for an answer when this one came.
  String? waitingAt;

  /// Returns a shallow copy of this [AlertStep]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AlertStep copyWith({
    int? at,
    String? step,
    int? sent,
    bool? fan,
    String? by,
    String? waitingAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AlertStep',
      'at': at,
      'step': step,
      if (sent != null) 'sent': sent,
      if (fan != null) 'fan': fan,
      if (by != null) 'by': by,
      if (waitingAt != null) 'waitingAt': waitingAt,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AlertStep',
      'at': at,
      'step': step,
      if (sent != null) 'sent': sent,
      if (fan != null) 'fan': fan,
      if (by != null) 'by': by,
      if (waitingAt != null) 'waitingAt': waitingAt,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AlertStepImpl extends AlertStep {
  _AlertStepImpl({
    required int at,
    required String step,
    int? sent,
    bool? fan,
    String? by,
    String? waitingAt,
  }) : super._(
         at: at,
         step: step,
         sent: sent,
         fan: fan,
         by: by,
         waitingAt: waitingAt,
       );

  /// Returns a shallow copy of this [AlertStep]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AlertStep copyWith({
    int? at,
    String? step,
    Object? sent = _Undefined,
    Object? fan = _Undefined,
    Object? by = _Undefined,
    Object? waitingAt = _Undefined,
  }) {
    return AlertStep(
      at: at ?? this.at,
      step: step ?? this.step,
      sent: sent is int? ? sent : this.sent,
      fan: fan is bool? ? fan : this.fan,
      by: by is String? ? by : this.by,
      waitingAt: waitingAt is String? ? waitingAt : this.waitingAt,
    );
  }
}
