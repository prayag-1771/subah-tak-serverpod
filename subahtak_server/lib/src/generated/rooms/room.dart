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

/// A room: who sleeps there, what its box last said, and tonight's story so far.
abstract class RoomRecord
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      updatedAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = RoomRecordTable();

  static const db = RoomRecordRepository._();

  @override
  int? id;

  /// The short name in the room's link, such as `demo`.
  String roomId;

  /// The room's whole state as JSON. One request changes it at a time, with the row locked.
  String state;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [RoomRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static RoomRecordInclude include() {
    return RoomRecordInclude._();
  }

  static RoomRecordIncludeList includeList({
    _is.WhereExpressionBuilder<RoomRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomRecordTable>? orderBy,
    _is.OrderByListBuilder<RoomRecordTable>? orderByList,
    RoomRecordInclude? include,
  }) {
    return RoomRecordIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RoomRecord.t),
      orderByList: orderByList?.call(RoomRecord.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class RoomRecordUpdateTable extends _is.UpdateTable<RoomRecordTable> {
  RoomRecordUpdateTable(super.table);

  _is.ColumnValue<String, String> roomId(String value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<String, String> state(String value) => _is.ColumnValue(
    table.state,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class RoomRecordTable extends _is.Table<int?> {
  RoomRecordTable({super.tableRelation}) : super(tableName: 'rooms') {
    updateTable = RoomRecordUpdateTable(this);
    roomId = _is.ColumnString(
      'roomId',
      this,
    );
    state = _is.ColumnString(
      'state',
      this,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
    );
  }

  late final RoomRecordUpdateTable updateTable;

  /// The short name in the room's link, such as `demo`.
  late final _is.ColumnString roomId;

  /// The room's whole state as JSON. One request changes it at a time, with the row locked.
  late final _is.ColumnString state;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    roomId,
    state,
    updatedAt,
  ];
}

class RoomRecordInclude extends _is.IncludeObject {
  RoomRecordInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => RoomRecord.t;
}

class RoomRecordIncludeList extends _is.IncludeList {
  RoomRecordIncludeList._({
    _is.WhereExpressionBuilder<RoomRecordTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RoomRecord.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => RoomRecord.t;
}

class RoomRecordRepository {
  const RoomRecordRepository._();

  /// Returns a list of [RoomRecord]s matching the given query parameters.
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
  Future<List<RoomRecord>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomRecordTable>? orderBy,
    _is.OrderByListBuilder<RoomRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RoomRecord>(
      where: where?.call(RoomRecord.t),
      orderBy: orderBy?.call(RoomRecord.t),
      orderByList: orderByList?.call(RoomRecord.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RoomRecord]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RoomRecord.t`.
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
  _ida.Stream<List<RoomRecord>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomRecordTable>? orderBy,
    _is.OrderByListBuilder<RoomRecordTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RoomRecord>(
      where: where?.call(RoomRecord.t),
      orderBy: orderBy?.call(RoomRecord.t),
      orderByList: orderByList?.call(RoomRecord.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RoomRecord] matching the given query parameters.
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
  Future<RoomRecord?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomRecordTable>? where,
    int? offset,
    _is.OrderByBuilder<RoomRecordTable>? orderBy,
    _is.OrderByListBuilder<RoomRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RoomRecord>(
      where: where?.call(RoomRecord.t),
      orderBy: orderBy?.call(RoomRecord.t),
      orderByList: orderByList?.call(RoomRecord.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RoomRecord] by its [id] or null if no such row exists.
  Future<RoomRecord?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RoomRecord>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RoomRecord]s in the list and returns the inserted rows.
  ///
  /// The returned [RoomRecord]s will have their `id` fields set.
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
  Future<List<RoomRecord>> insert(
    _is.DatabaseSession session,
    List<RoomRecord> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RoomRecord>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RoomRecord] and returns the inserted row.
  ///
  /// The returned [RoomRecord] will have its `id` field set.
  Future<RoomRecord> insertRow(
    _is.DatabaseSession session,
    RoomRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RoomRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RoomRecord]s in the list and returns the resulting rows.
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
  /// The returned [RoomRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoomRecord>> upsert(
    _is.DatabaseSession session,
    List<RoomRecord> rows, {
    required _is.ColumnSelections<RoomRecordTable> conflictColumns,
    _is.ColumnSelections<RoomRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<RoomRecordTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RoomRecord>(
      rows,
      conflictColumns: conflictColumns(RoomRecord.t),
      updateColumns: updateColumns?.call(RoomRecord.t),
      updateWhere: updateWhere?.call(RoomRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RoomRecord] and returns the resulting row.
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
  /// The returned [RoomRecord] will have its `id` field set.
  Future<RoomRecord?> upsertRow(
    _is.DatabaseSession session,
    RoomRecord row, {
    required _is.ColumnSelections<RoomRecordTable> conflictColumns,
    _is.ColumnSelections<RoomRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<RoomRecordTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RoomRecord>(
      row,
      conflictColumns: conflictColumns(RoomRecord.t),
      updateColumns: updateColumns?.call(RoomRecord.t),
      updateWhere: updateWhere?.call(RoomRecord.t),
      transaction: transaction,
    );
  }

  /// Updates all [RoomRecord]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoomRecord>> update(
    _is.DatabaseSession session,
    List<RoomRecord> rows, {
    _is.ColumnSelections<RoomRecordTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RoomRecord>(
      rows,
      columns: columns?.call(RoomRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RoomRecord]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RoomRecord> updateRow(
    _is.DatabaseSession session,
    RoomRecord row, {
    _is.ColumnSelections<RoomRecordTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RoomRecord>(
      row,
      columns: columns?.call(RoomRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RoomRecord] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RoomRecord?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RoomRecordUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RoomRecord>(
      id,
      columnValues: columnValues(RoomRecord.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RoomRecord]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoomRecord>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RoomRecordUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RoomRecordTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoomRecordTable>? orderBy,
    _is.OrderByListBuilder<RoomRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RoomRecord>(
      columnValues: columnValues(RoomRecord.t.updateTable),
      where: where(RoomRecord.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RoomRecord.t),
      orderByList: orderByList?.call(RoomRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RoomRecord]s in the list and returns the deleted rows.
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
  Future<List<RoomRecord>> delete(
    _is.DatabaseSession session,
    List<RoomRecord> rows, {
    _is.OrderByBuilder<RoomRecordTable>? orderBy,
    _is.OrderByListBuilder<RoomRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RoomRecord>(
      rows,
      orderBy: orderBy?.call(RoomRecord.t),
      orderByList: orderByList?.call(RoomRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RoomRecord].
  Future<RoomRecord> deleteRow(
    _is.DatabaseSession session,
    RoomRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RoomRecord>(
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
  Future<List<RoomRecord>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoomRecordTable> where,
    _is.OrderByBuilder<RoomRecordTable>? orderBy,
    _is.OrderByListBuilder<RoomRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RoomRecord>(
      where: where(RoomRecord.t),
      orderBy: orderBy?.call(RoomRecord.t),
      orderByList: orderByList?.call(RoomRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoomRecordTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RoomRecord>(
      where: where?.call(RoomRecord.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RoomRecord] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoomRecordTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RoomRecord>(
      where: where(RoomRecord.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
