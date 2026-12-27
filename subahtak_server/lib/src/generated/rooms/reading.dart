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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

/// One reading from a room, already weighed against the room's own clean air.
abstract class RoomReading
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  RoomReading._({
    this.id,
    required this.roomId,
    required this.at,
    required this.level,
    required this.driver,
    required this.pm25,
    this.pm1,
    this.pm10,
    required this.gas,
    required this.air,
    required this.temp,
    required this.rh,
    required this.fan,
  });

  factory RoomReading({
    int? id,
    required String roomId,
    required int at,
    required double level,
    required String driver,
    required double pm25,
    double? pm1,
    double? pm10,
    required double gas,
    required double air,
    required double temp,
    required double rh,
    required bool fan,
  }) = _RoomReadingImpl;

  factory RoomReading.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomReading(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as String,
      at: jsonSerialization['at'] as int,
      level: (jsonSerialization['level'] as num).toDouble(),
      driver: jsonSerialization['driver'] as String,
      pm25: (jsonSerialization['pm25'] as num).toDouble(),
      pm1: (jsonSerialization['pm1'] as num?)?.toDouble(),
      pm10: (jsonSerialization['pm10'] as num?)?.toDouble(),
      gas: (jsonSerialization['gas'] as num).toDouble(),
      air: (jsonSerialization['air'] as num).toDouble(),
      temp: (jsonSerialization['temp'] as num).toDouble(),
      rh: (jsonSerialization['rh'] as num).toDouble(),
      fan: _is.BoolJsonExtension.fromJson(jsonSerialization['fan']),
    );
  }

  static final t = RoomReadingTable();

  static const db = RoomReadingRepository._();

  @override
  int? id;

  String roomId;

  /// Milliseconds on the room's own clock.
  int at;

  /// The Smoke-Gas Index: 0 is the room's clean air, 100 its danger line.
  double level;

  /// Which sensor drives the index: smoke, gas or air.
  String driver;

  double pm25;

  double? pm1;

  double? pm10;

  double gas;

  double air;

  double temp;

  double rh;

  bool fan;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [RoomReading]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RoomReading copyWith({
    int? id,
    String? roomId,
    int? at,
    double? level,
    String? driver,
    double? pm25,
    double? pm1,
    double? pm10,
    double? gas,
    double? air,
    double? temp,
    double? rh,
    bool? fan,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomReading',
      if (id != null) 'id': id,
      'roomId': roomId,
      'at': at,
      'level': level,
      'driver': driver,
      'pm25': pm25,
      if (pm1 != null) 'pm1': pm1,
      if (pm10 != null) 'pm10': pm10,
      'gas': gas,
      'air': air,
      'temp': temp,
      'rh': rh,
      'fan': fan,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomReading',
      if (id != null) 'id': id,
      'roomId': roomId,
      'at': at,
      'level': level,
      'driver': driver,
      'pm25': pm25,
      if (pm1 != null) 'pm1': pm1,
      if (pm10 != null) 'pm10': pm10,
      'gas': gas,
      'air': air,
      'temp': temp,
      'rh': rh,
      'fan': fan,
    };
  }

  static RoomReadingInclude include() {
    return RoomReadingInclude._();
  }

  static RoomReadingIncludeList includeList({
    _is.WhereExpressionBuilder<RoomReadingTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomReadingTable>? orderBy,
    _is.OrderByListBuilder<RoomReadingTable>? orderByList,
    RoomReadingInclude? include,
  }) {
    return RoomReadingIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RoomReading.t),
      orderByList: orderByList?.call(RoomReading.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomReadingImpl extends RoomReading {
  _RoomReadingImpl({
    int? id,
    required String roomId,
    required int at,
    required double level,
    required String driver,
    required double pm25,
    double? pm1,
    double? pm10,
    required double gas,
    required double air,
    required double temp,
    required double rh,
    required bool fan,
  }) : super._(
         id: id,
         roomId: roomId,
         at: at,
         level: level,
         driver: driver,
         pm25: pm25,
         pm1: pm1,
         pm10: pm10,
         gas: gas,
         air: air,
         temp: temp,
         rh: rh,
         fan: fan,
       );

  /// Returns a shallow copy of this [RoomReading]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RoomReading copyWith({
    Object? id = _Undefined,
    String? roomId,
    int? at,
    double? level,
    String? driver,
    double? pm25,
    Object? pm1 = _Undefined,
    Object? pm10 = _Undefined,
    double? gas,
    double? air,
    double? temp,
    double? rh,
    bool? fan,
  }) {
    return RoomReading(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      at: at ?? this.at,
      level: level ?? this.level,
      driver: driver ?? this.driver,
      pm25: pm25 ?? this.pm25,
      pm1: pm1 is double? ? pm1 : this.pm1,
      pm10: pm10 is double? ? pm10 : this.pm10,
      gas: gas ?? this.gas,
      air: air ?? this.air,
      temp: temp ?? this.temp,
      rh: rh ?? this.rh,
      fan: fan ?? this.fan,
    );
  }
}

class RoomReadingUpdateTable extends _is.UpdateTable<RoomReadingTable> {
  RoomReadingUpdateTable(super.table);

  _is.ColumnValue<String, String> roomId(String value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<int, int> at(int value) => _is.ColumnValue(
    table.at,
    value,
  );

  _is.ColumnValue<double, double> level(double value) => _is.ColumnValue(
    table.level,
    value,
  );

  _is.ColumnValue<String, String> driver(String value) => _is.ColumnValue(
    table.driver,
    value,
  );

  _is.ColumnValue<double, double> pm25(double value) => _is.ColumnValue(
    table.pm25,
    value,
  );

  _is.ColumnValue<double, double> pm1(double? value) => _is.ColumnValue(
    table.pm1,
    value,
  );

  _is.ColumnValue<double, double> pm10(double? value) => _is.ColumnValue(
    table.pm10,
    value,
  );

  _is.ColumnValue<double, double> gas(double value) => _is.ColumnValue(
    table.gas,
    value,
  );

  _is.ColumnValue<double, double> air(double value) => _is.ColumnValue(
    table.air,
    value,
  );

  _is.ColumnValue<double, double> temp(double value) => _is.ColumnValue(
    table.temp,
    value,
  );

  _is.ColumnValue<double, double> rh(double value) => _is.ColumnValue(
    table.rh,
    value,
  );

  _is.ColumnValue<bool, bool> fan(bool value) => _is.ColumnValue(
    table.fan,
    value,
  );
}

class RoomReadingTable extends _is.Table<int?> {
  RoomReadingTable({super.tableRelation}) : super(tableName: 'room_readings') {
    updateTable = RoomReadingUpdateTable(this);
    roomId = _is.ColumnString(
      'roomId',
      this,
    );
    at = _is.ColumnInt(
      'at',
      this,
    );
    level = _is.ColumnDouble(
      'level',
      this,
    );
    driver = _is.ColumnString(
      'driver',
      this,
    );
    pm25 = _is.ColumnDouble(
      'pm25',
      this,
    );
    pm1 = _is.ColumnDouble(
      'pm1',
      this,
    );
    pm10 = _is.ColumnDouble(
      'pm10',
      this,
    );
    gas = _is.ColumnDouble(
      'gas',
      this,
    );
    air = _is.ColumnDouble(
      'air',
      this,
    );
    temp = _is.ColumnDouble(
      'temp',
      this,
    );
    rh = _is.ColumnDouble(
      'rh',
      this,
    );
    fan = _is.ColumnBool(
      'fan',
      this,
    );
  }

  late final RoomReadingUpdateTable updateTable;

  late final _is.ColumnString roomId;

  /// Milliseconds on the room's own clock.
  late final _is.ColumnInt at;

  /// The Smoke-Gas Index: 0 is the room's clean air, 100 its danger line.
  late final _is.ColumnDouble level;

  /// Which sensor drives the index: smoke, gas or air.
  late final _is.ColumnString driver;

  late final _is.ColumnDouble pm25;

  late final _is.ColumnDouble pm1;

  late final _is.ColumnDouble pm10;

  late final _is.ColumnDouble gas;

  late final _is.ColumnDouble air;

  late final _is.ColumnDouble temp;

  late final _is.ColumnDouble rh;

  late final _is.ColumnBool fan;

  @override
  List<_is.Column> get columns => [
    id,
    roomId,
    at,
    level,
    driver,
    pm25,
    pm1,
    pm10,
    gas,
    air,
    temp,
    rh,
    fan,
  ];
}

class RoomReadingInclude extends _is.IncludeObject {
  RoomReadingInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => RoomReading.t;
}

class RoomReadingIncludeList extends _is.IncludeList {
  RoomReadingIncludeList._({
    _is.WhereExpressionBuilder<RoomReadingTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RoomReading.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => RoomReading.t;
}

class RoomReadingRepository {
  const RoomReadingRepository._();

  /// Returns a list of [RoomReading]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<RoomReading>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomReadingTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomReadingTable>? orderBy,
    _is.OrderByListBuilder<RoomReadingTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RoomReading>(
      where: where?.call(RoomReading.t),
      orderBy: orderBy?.call(RoomReading.t),
      orderByList: orderByList?.call(RoomReading.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RoomReading]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `RoomReading.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<RoomReading>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomReadingTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomReadingTable>? orderBy,
    _is.OrderByListBuilder<RoomReadingTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RoomReading>(
      where: where?.call(RoomReading.t),
      orderBy: orderBy?.call(RoomReading.t),
      orderByList: orderByList?.call(RoomReading.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RoomReading] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<RoomReading?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomReadingTable>? where,
    int? offset,
    _is.OrderByBuilder<RoomReadingTable>? orderBy,
    _is.OrderByListBuilder<RoomReadingTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RoomReading>(
      where: where?.call(RoomReading.t),
      orderBy: orderBy?.call(RoomReading.t),
      orderByList: orderByList?.call(RoomReading.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RoomReading] by its [id] or null if no such row exists.
  Future<RoomReading?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RoomReading>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RoomReading]s in the list and returns the inserted rows.
  ///
  /// The returned [RoomReading]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoomReading>> insert(
    _is.DatabaseSession session,
    List<RoomReading> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RoomReading>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RoomReading] and returns the inserted row.
  ///
  /// The returned [RoomReading] will have its `id` field set.
  Future<RoomReading> insertRow(
    _is.DatabaseSession session,
    RoomReading row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RoomReading>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RoomReading]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [RoomReading]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoomReading>> upsert(
    _is.DatabaseSession session,
    List<RoomReading> rows, {
    required _is.ColumnSelections<RoomReadingTable> conflictColumns,
    _is.ColumnSelections<RoomReadingTable>? updateColumns,
    _is.WhereExpressionBuilder<RoomReadingTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RoomReading>(
      rows,
      conflictColumns: conflictColumns(RoomReading.t),
      updateColumns: updateColumns?.call(RoomReading.t),
      updateWhere: updateWhere?.call(RoomReading.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RoomReading] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [RoomReading] will have its `id` field set.
  Future<RoomReading?> upsertRow(
    _is.DatabaseSession session,
    RoomReading row, {
    required _is.ColumnSelections<RoomReadingTable> conflictColumns,
    _is.ColumnSelections<RoomReadingTable>? updateColumns,
    _is.WhereExpressionBuilder<RoomReadingTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RoomReading>(
      row,
      conflictColumns: conflictColumns(RoomReading.t),
      updateColumns: updateColumns?.call(RoomReading.t),
      updateWhere: updateWhere?.call(RoomReading.t),
      transaction: transaction,
    );
  }

  /// Updates all [RoomReading]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoomReading>> update(
    _is.DatabaseSession session,
    List<RoomReading> rows, {
    _is.ColumnSelections<RoomReadingTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RoomReading>(
      rows,
      columns: columns?.call(RoomReading.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RoomReading]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RoomReading> updateRow(
    _is.DatabaseSession session,
    RoomReading row, {
    _is.ColumnSelections<RoomReadingTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RoomReading>(
      row,
      columns: columns?.call(RoomReading.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RoomReading] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RoomReading?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RoomReadingUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RoomReading>(
      id,
      columnValues: columnValues(RoomReading.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RoomReading]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoomReading>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RoomReadingUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RoomReadingTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomReadingTable>? orderBy,
    _is.OrderByListBuilder<RoomReadingTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RoomReading>(
      columnValues: columnValues(RoomReading.t.updateTable),
      where: where(RoomReading.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RoomReading.t),
      orderByList: orderByList?.call(RoomReading.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RoomReading]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoomReading>> delete(
    _is.DatabaseSession session,
    List<RoomReading> rows, {
    _is.OrderByBuilder<RoomReadingTable>? orderBy,
    _is.OrderByListBuilder<RoomReadingTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RoomReading>(
      rows,
      orderBy: orderBy?.call(RoomReading.t),
      orderByList: orderByList?.call(RoomReading.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RoomReading].
  Future<RoomReading> deleteRow(
    _is.DatabaseSession session,
    RoomReading row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RoomReading>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoomReading>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoomReadingTable> where,
    _is.OrderByBuilder<RoomReadingTable>? orderBy,
    _is.OrderByListBuilder<RoomReadingTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RoomReading>(
      where: where(RoomReading.t),
      orderBy: orderBy?.call(RoomReading.t),
      orderByList: orderByList?.call(RoomReading.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomReadingTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RoomReading>(
      where: where?.call(RoomReading.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RoomReading] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoomReadingTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RoomReading>(
      where: where(RoomReading.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
