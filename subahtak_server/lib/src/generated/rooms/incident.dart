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
import 'package:subahtak_server/src/generated/protocol.dart' as _ixw1fl9b;
import '../rooms/alert_step.dart' as _ieyz0knb;

/// One night alert, from the danger line until the air is clean again.
abstract class Incident
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      byBox: _is.BoolJsonExtension.fromJson(jsonSerialization['byBox']),
      oxygen: (jsonSerialization['oxygen'] as num).toDouble(),
      steps: _ixw1fl9b.Protocol().deserialize<List<_ieyz0knb.AlertStep>>(
        jsonSerialization['steps'],
      ),
      ackBy: jsonSerialization['ackBy'] as String?,
      ackAt: jsonSerialization['ackAt'] as int?,
      closedAt: jsonSerialization['closedAt'] as int?,
    );
  }

  static final t = IncidentTable();

  static const db = IncidentRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Incident]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static IncidentInclude include() {
    return IncidentInclude._();
  }

  static IncidentIncludeList includeList({
    _is.WhereExpressionBuilder<IncidentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    IncidentInclude? include,
  }) {
    return IncidentIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class IncidentUpdateTable extends _is.UpdateTable<IncidentTable> {
  IncidentUpdateTable(super.table);

  _is.ColumnValue<String, String> roomId(String value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<String, String> incidentId(String value) => _is.ColumnValue(
    table.incidentId,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<int, int> startedAt(int value) => _is.ColumnValue(
    table.startedAt,
    value,
  );

  _is.ColumnValue<int, int> openedAt(int value) => _is.ColumnValue(
    table.openedAt,
    value,
  );

  _is.ColumnValue<double, double> level(double value) => _is.ColumnValue(
    table.level,
    value,
  );

  _is.ColumnValue<String, String> cause(String value) => _is.ColumnValue(
    table.cause,
    value,
  );

  _is.ColumnValue<bool, bool> byBox(bool value) => _is.ColumnValue(
    table.byBox,
    value,
  );

  _is.ColumnValue<double, double> oxygen(double value) => _is.ColumnValue(
    table.oxygen,
    value,
  );

  _is.ColumnValue<List<_ieyz0knb.AlertStep>, List<_ieyz0knb.AlertStep>> steps(
    List<_ieyz0knb.AlertStep> value,
  ) => _is.ColumnValue(
    table.steps,
    value,
  );

  _is.ColumnValue<String, String> ackBy(String? value) => _is.ColumnValue(
    table.ackBy,
    value,
  );

  _is.ColumnValue<int, int> ackAt(int? value) => _is.ColumnValue(
    table.ackAt,
    value,
  );

  _is.ColumnValue<int, int> closedAt(int? value) => _is.ColumnValue(
    table.closedAt,
    value,
  );
}

class IncidentTable extends _is.Table<int?> {
  IncidentTable({super.tableRelation}) : super(tableName: 'incidents') {
    updateTable = IncidentUpdateTable(this);
    roomId = _is.ColumnString(
      'roomId',
      this,
    );
    incidentId = _is.ColumnString(
      'incidentId',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    startedAt = _is.ColumnInt(
      'startedAt',
      this,
    );
    openedAt = _is.ColumnInt(
      'openedAt',
      this,
    );
    level = _is.ColumnDouble(
      'level',
      this,
    );
    cause = _is.ColumnString(
      'cause',
      this,
    );
    byBox = _is.ColumnBool(
      'byBox',
      this,
    );
    oxygen = _is.ColumnDouble(
      'oxygen',
      this,
    );
    steps = _is.ColumnSerializable<List<_ieyz0knb.AlertStep>>(
      'steps',
      this,
    );
    ackBy = _is.ColumnString(
      'ackBy',
      this,
    );
    ackAt = _is.ColumnInt(
      'ackAt',
      this,
    );
    closedAt = _is.ColumnInt(
      'closedAt',
      this,
    );
  }

  late final IncidentUpdateTable updateTable;

  late final _is.ColumnString roomId;

  late final _is.ColumnString incidentId;

  /// open, acknowledged, closed or unresolved.
  late final _is.ColumnString status;

  /// On the room's clock.
  late final _is.ColumnInt startedAt;

  /// On the real clock.
  late final _is.ColumnInt openedAt;

  late final _is.ColumnDouble level;

  /// air or oxygen.
  late final _is.ColumnString cause;

  /// The box raised its own flag before the server's estimate did.
  late final _is.ColumnBool byBox;

  late final _is.ColumnDouble oxygen;

  late final _is.ColumnSerializable<List<_ieyz0knb.AlertStep>> steps;

  late final _is.ColumnString ackBy;

  late final _is.ColumnInt ackAt;

  late final _is.ColumnInt closedAt;

  @override
  List<_is.Column> get columns => [
    id,
    roomId,
    incidentId,
    status,
    startedAt,
    openedAt,
    level,
    cause,
    byBox,
    oxygen,
    steps,
    ackBy,
    ackAt,
    closedAt,
  ];
}

class IncidentInclude extends _is.IncludeObject {
  IncidentInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Incident.t;
}

class IncidentIncludeList extends _is.IncludeList {
  IncidentIncludeList._({
    _is.WhereExpressionBuilder<IncidentTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Incident.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Incident.t;
}

class IncidentRepository {
  const IncidentRepository._();

  /// Returns a list of [Incident]s matching the given query parameters.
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
  Future<List<Incident>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Incident>(
      where: where?.call(Incident.t),
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Incident]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Incident.t`.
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
  _ida.Stream<List<Incident>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Incident>(
      where: where?.call(Incident.t),
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Incident] matching the given query parameters.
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
  Future<Incident?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentTable>? where,
    int? offset,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Incident>(
      where: where?.call(Incident.t),
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Incident] by its [id] or null if no such row exists.
  Future<Incident?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Incident>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Incident]s in the list and returns the inserted rows.
  ///
  /// The returned [Incident]s will have their `id` fields set.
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
  Future<List<Incident>> insert(
    _is.DatabaseSession session,
    List<Incident> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Incident>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Incident] and returns the inserted row.
  ///
  /// The returned [Incident] will have its `id` field set.
  Future<Incident> insertRow(
    _is.DatabaseSession session,
    Incident row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Incident>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Incident]s in the list and returns the resulting rows.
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
  /// The returned [Incident]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Incident>> upsert(
    _is.DatabaseSession session,
    List<Incident> rows, {
    required _is.ColumnSelections<IncidentTable> conflictColumns,
    _is.ColumnSelections<IncidentTable>? updateColumns,
    _is.WhereExpressionBuilder<IncidentTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Incident>(
      rows,
      conflictColumns: conflictColumns(Incident.t),
      updateColumns: updateColumns?.call(Incident.t),
      updateWhere: updateWhere?.call(Incident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Incident] and returns the resulting row.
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
  /// The returned [Incident] will have its `id` field set.
  Future<Incident?> upsertRow(
    _is.DatabaseSession session,
    Incident row, {
    required _is.ColumnSelections<IncidentTable> conflictColumns,
    _is.ColumnSelections<IncidentTable>? updateColumns,
    _is.WhereExpressionBuilder<IncidentTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Incident>(
      row,
      conflictColumns: conflictColumns(Incident.t),
      updateColumns: updateColumns?.call(Incident.t),
      updateWhere: updateWhere?.call(Incident.t),
      transaction: transaction,
    );
  }

  /// Updates all [Incident]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Incident>> update(
    _is.DatabaseSession session,
    List<Incident> rows, {
    _is.ColumnSelections<IncidentTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Incident>(
      rows,
      columns: columns?.call(Incident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Incident]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Incident> updateRow(
    _is.DatabaseSession session,
    Incident row, {
    _is.ColumnSelections<IncidentTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Incident>(
      row,
      columns: columns?.call(Incident.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Incident] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Incident?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<IncidentUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Incident>(
      id,
      columnValues: columnValues(Incident.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Incident]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Incident>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<IncidentUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<IncidentTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Incident>(
      columnValues: columnValues(Incident.t.updateTable),
      where: where(Incident.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Incident]s in the list and returns the deleted rows.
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
  Future<List<Incident>> delete(
    _is.DatabaseSession session,
    List<Incident> rows, {
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Incident>(
      rows,
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Incident].
  Future<Incident> deleteRow(
    _is.DatabaseSession session,
    Incident row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Incident>(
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
  Future<List<Incident>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<IncidentTable> where,
    _is.OrderByBuilder<IncidentTable>? orderBy,
    _is.OrderByListBuilder<IncidentTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Incident>(
      where: where(Incident.t),
      orderBy: orderBy?.call(Incident.t),
      orderByList: orderByList?.call(Incident.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<IncidentTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Incident>(
      where: where?.call(Incident.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Incident] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<IncidentTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Incident>(
      where: where(Incident.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
