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
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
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

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_inctn30i.AlertStep>,
          _is.getType<_ipvz3m88.Incident>,
          _is.getType<_ihs9i5gu.Kept>,
          _is.getType<_i3tt4t3q.RoomReading>,
          _is.getType<_ix383f3m.RoomRecord>,
          _is.getType<_i4cv6ckh.RoomSummary>,
          _is.getType<_inctn30i.AlertStep?>,
          _is.getType<_ipvz3m88.Incident?>,
          _is.getType<_ihs9i5gu.Kept?>,
          _is.getType<_i3tt4t3q.RoomReading?>,
          _is.getType<_ix383f3m.RoomRecord?>,
          _is.getType<_i4cv6ckh.RoomSummary?>,
          _is.getType<List<_inctn30i.AlertStep>>,
        ],
        modules: const [_isp.Protocol.new],
        classNames: const [
          'AlertStep',
          'Incident',
          'Kept',
          'RoomReading',
          'RoomRecord',
          'RoomSummary',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'incidents',
      dartName: 'Incident',
      schema: 'public',
      module: 'subahtak',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'incidentId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'startedAt',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'openedAt',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'level',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'cause',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'byBox',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'oxygen',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'steps',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<protocol:AlertStep>',
        ),
        _isp.ColumnDefinition(
          name: 'ackBy',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'ackAt',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'closedAt',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'incidents_room_incident',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'incidentId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'kept',
      dartName: 'Kept',
      schema: 'public',
      module: 'subahtak',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'key',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'value',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'at',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'kept_key',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'key',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'room_readings',
      dartName: 'RoomReading',
      schema: 'public',
      module: 'subahtak',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'at',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'level',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'driver',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'pm25',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'pm1',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'pm10',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(
          name: 'gas',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'air',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'temp',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'rh',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'fan',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'room_readings_room_time',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'at',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'rooms',
      dartName: 'RoomRecord',
      schema: 'public',
      module: 'subahtak',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'state',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'rooms_room_id',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _is.getType<_inctn30i.AlertStep?>()) {
      return (data != null ? _inctn30i.AlertStep.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ipvz3m88.Incident?>()) {
      return (data != null ? _ipvz3m88.Incident.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihs9i5gu.Kept?>()) {
      return (data != null ? _ihs9i5gu.Kept.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i3tt4t3q.RoomReading?>()) {
      return (data != null ? _i3tt4t3q.RoomReading.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ix383f3m.RoomRecord?>()) {
      return (data != null ? _ix383f3m.RoomRecord.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i4cv6ckh.RoomSummary?>()) {
      return (data != null ? _i4cv6ckh.RoomSummary.fromJson(data) : null) as T;
    }
    if (t == List<_inctn30i.AlertStep>) {
      return (data as List)
              .map((e) => deserialize<_inctn30i.AlertStep>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _ipvz3m88.Incident:
        return _ipvz3m88.Incident.t;
      case _ihs9i5gu.Kept:
        return _ihs9i5gu.Kept.t;
      case _i3tt4t3q.RoomReading:
        return _i3tt4t3q.RoomReading.t;
      case _ix383f3m.RoomRecord:
        return _ix383f3m.RoomRecord.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
    try {
      return _isp.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
