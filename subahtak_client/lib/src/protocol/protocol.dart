/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'rooms/alert_step.dart' as _inctn30i;
import 'rooms/incident.dart' as _ipvz3m88;
import 'rooms/kept.dart' as _ihs9i5gu;
import 'rooms/reading.dart' as _i3tt4t3q;
import 'rooms/room.dart' as _ix383f3m;
import 'rooms/room_summary.dart' as _i4cv6ckh;
export 'rooms/alert_step.dart';
export 'rooms/incident.dart';
export 'rooms/kept.dart';
export 'rooms/reading.dart';
export 'rooms/room.dart';
export 'rooms/room_summary.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_inctn30i.AlertStep>,
          _isc.getType<_ipvz3m88.Incident>,
          _isc.getType<_ihs9i5gu.Kept>,
          _isc.getType<_i3tt4t3q.RoomReading>,
          _isc.getType<_ix383f3m.RoomRecord>,
          _isc.getType<_i4cv6ckh.RoomSummary>,
          _isc.getType<_inctn30i.AlertStep?>,
          _isc.getType<_ipvz3m88.Incident?>,
          _isc.getType<_ihs9i5gu.Kept?>,
          _isc.getType<_i3tt4t3q.RoomReading?>,
          _isc.getType<_ix383f3m.RoomRecord?>,
          _isc.getType<_i4cv6ckh.RoomSummary?>,
          _isc.getType<List<_inctn30i.AlertStep>>,
        ],
        modules: const [],
        classNames: const [
          'AlertStep',
          'Incident',
          'Kept',
          'RoomReading',
          'RoomRecord',
          'RoomSummary',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _inctn30i.AlertStep) {
      return _inctn30i.AlertStep.fromJson(data) as T;
    }
    if (t == _ipvz3m88.Incident) {
      return _ipvz3m88.Incident.fromJson(data) as T;
    }
    if (t == _ihs9i5gu.Kept) {
      return _ihs9i5gu.Kept.fromJson(data) as T;
    }
    if (t == _i3tt4t3q.RoomReading) {
      return _i3tt4t3q.RoomReading.fromJson(data) as T;
    }
    if (t == _ix383f3m.RoomRecord) {
      return _ix383f3m.RoomRecord.fromJson(data) as T;
    }
    if (t == _i4cv6ckh.RoomSummary) {
      return _i4cv6ckh.RoomSummary.fromJson(data) as T;
    }
    if (t == _isc.getType<_inctn30i.AlertStep?>()) {
      return (data != null ? _inctn30i.AlertStep.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ipvz3m88.Incident?>()) {
      return (data != null ? _ipvz3m88.Incident.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ihs9i5gu.Kept?>()) {
      return (data != null ? _ihs9i5gu.Kept.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i3tt4t3q.RoomReading?>()) {
      return (data != null ? _i3tt4t3q.RoomReading.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ix383f3m.RoomRecord?>()) {
      return (data != null ? _ix383f3m.RoomRecord.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i4cv6ckh.RoomSummary?>()) {
      return (data != null ? _i4cv6ckh.RoomSummary.fromJson(data) : null) as T;
    }
    if (t == List<_inctn30i.AlertStep>) {
      return (data as List)
              .map((e) => deserialize<_inctn30i.AlertStep>(e))
              .toList()
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _inctn30i.AlertStep => 'AlertStep',
      _ipvz3m88.Incident => 'Incident',
      _ihs9i5gu.Kept => 'Kept',
      _i3tt4t3q.RoomReading => 'RoomReading',
      _ix383f3m.RoomRecord => 'RoomRecord',
      _i4cv6ckh.RoomSummary => 'RoomSummary',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('subahtak.', '');
    }

    switch (data) {
      case _inctn30i.AlertStep():
        return 'AlertStep';
      case _ipvz3m88.Incident():
        return 'Incident';
      case _ihs9i5gu.Kept():
        return 'Kept';
      case _i3tt4t3q.RoomReading():
        return 'RoomReading';
      case _ix383f3m.RoomRecord():
        return 'RoomRecord';
      case _i4cv6ckh.RoomSummary():
        return 'RoomSummary';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AlertStep') {
      return deserialize<_inctn30i.AlertStep>(data['data']);
    }
    if (dataClassName == 'Incident') {
      return deserialize<_ipvz3m88.Incident>(data['data']);
    }
    if (dataClassName == 'Kept') {
      return deserialize<_ihs9i5gu.Kept>(data['data']);
    }
    if (dataClassName == 'RoomReading') {
      return deserialize<_i3tt4t3q.RoomReading>(data['data']);
    }
    if (dataClassName == 'RoomRecord') {
      return deserialize<_ix383f3m.RoomRecord>(data['data']);
    }
    if (dataClassName == 'RoomSummary') {
      return deserialize<_i4cv6ckh.RoomSummary>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  @override
  String getModuleName() => 'subahtak';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
