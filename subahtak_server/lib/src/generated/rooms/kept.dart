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

/// Something fetched once and kept, such as tonight's weather forecast.
abstract class Kept implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Kept._({
    this.id,
    required this.key,
    required this.value,
    required this.at,
  });

  factory Kept({
    int? id,
    required String key,
    required String value,
    required DateTime at,
  }) = _KeptImpl;

  factory Kept.fromJson(Map<String, dynamic> jsonSerialization) {
    return Kept(
      id: jsonSerialization['id'] as int?,
      key: jsonSerialization['key'] as String,
      value: jsonSerialization['value'] as String,
      at: _is.DateTimeJsonExtension.fromJson(jsonSerialization['at']),
    );
  }

  static final t = KeptTable();

  static const db = KeptRepository._();

  @override
  int? id;

  String key;

  String value;

  DateTime at;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Kept]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Kept copyWith({
    int? id,
    String? key,
    String? value,
    DateTime? at,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Kept',
      if (id != null) 'id': id,
      'key': key,
      'value': value,
      'at': at.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Kept',
      if (id != null) 'id': id,
      'key': key,
      'value': value,
      'at': at.toJson(),
    };
  }

  static KeptInclude include() {
    return KeptInclude._();
  }

  static KeptIncludeList includeList({
    _is.WhereExpressionBuilder<KeptTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<KeptTable>? orderBy,
    _is.OrderByListBuilder<KeptTable>? orderByList,
    KeptInclude? include,
  }) {
    return KeptIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Kept.t),
      orderByList: orderByList?.call(Kept.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _KeptImpl extends Kept {
  _KeptImpl({
    int? id,
    required String key,
    required String value,
    required DateTime at,
  }) : super._(
         id: id,
         key: key,
         value: value,
         at: at,
       );

  /// Returns a shallow copy of this [Kept]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Kept copyWith({
    Object? id = _Undefined,
    String? key,
    String? value,
    DateTime? at,
  }) {
    return Kept(
      id: id is int? ? id : this.id,
      key: key ?? this.key,
      value: value ?? this.value,
      at: at ?? this.at,
    );
  }
}

class KeptUpdateTable extends _is.UpdateTable<KeptTable> {
  KeptUpdateTable(super.table);

  _is.ColumnValue<String, String> key(String value) => _is.ColumnValue(
    table.key,
    value,
  );

  _is.ColumnValue<String, String> value(String value) => _is.ColumnValue(
    table.value,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> at(DateTime value) => _is.ColumnValue(
    table.at,
    value,
  );
}

class KeptTable extends _is.Table<int?> {
  KeptTable({super.tableRelation}) : super(tableName: 'kept') {
    updateTable = KeptUpdateTable(this);
    key = _is.ColumnString(
      'key',
      this,
    );
    value = _is.ColumnString(
      'value',
      this,
    );
    at = _is.ColumnDateTime(
      'at',
      this,
    );
  }

  late final KeptUpdateTable updateTable;

  late final _is.ColumnString key;

  late final _is.ColumnString value;

  late final _is.ColumnDateTime at;

  @override
  List<_is.Column> get columns => [
    id,
    key,
    value,
    at,
  ];
}

class KeptInclude extends _is.IncludeObject {
  KeptInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Kept.t;
}

class KeptIncludeList extends _is.IncludeList {
  KeptIncludeList._({
    _is.WhereExpressionBuilder<KeptTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Kept.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Kept.t;
}

class KeptRepository {
  const KeptRepository._();

  /// Returns a list of [Kept]s matching the given query parameters.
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
  Future<List<Kept>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<KeptTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<KeptTable>? orderBy,
    _is.OrderByListBuilder<KeptTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Kept>(
      where: where?.call(Kept.t),
      orderBy: orderBy?.call(Kept.t),
      orderByList: orderByList?.call(Kept.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Kept]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Kept.t`.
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
  _ida.Stream<List<Kept>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<KeptTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<KeptTable>? orderBy,
    _is.OrderByListBuilder<KeptTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Kept>(
      where: where?.call(Kept.t),
      orderBy: orderBy?.call(Kept.t),
      orderByList: orderByList?.call(Kept.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Kept] matching the given query parameters.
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
  Future<Kept?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<KeptTable>? where,
    int? offset,
    _is.OrderByBuilder<KeptTable>? orderBy,
    _is.OrderByListBuilder<KeptTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Kept>(
      where: where?.call(Kept.t),
      orderBy: orderBy?.call(Kept.t),
      orderByList: orderByList?.call(Kept.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Kept] by its [id] or null if no such row exists.
  Future<Kept?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Kept>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Kept]s in the list and returns the inserted rows.
  ///
  /// The returned [Kept]s will have their `id` fields set.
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
  Future<List<Kept>> insert(
    _is.DatabaseSession session,
    List<Kept> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Kept>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Kept] and returns the inserted row.
  ///
  /// The returned [Kept] will have its `id` field set.
  Future<Kept> insertRow(
    _is.DatabaseSession session,
    Kept row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Kept>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Kept]s in the list and returns the resulting rows.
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
  /// The returned [Kept]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Kept>> upsert(
    _is.DatabaseSession session,
    List<Kept> rows, {
    required _is.ColumnSelections<KeptTable> conflictColumns,
    _is.ColumnSelections<KeptTable>? updateColumns,
    _is.WhereExpressionBuilder<KeptTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Kept>(
      rows,
      conflictColumns: conflictColumns(Kept.t),
      updateColumns: updateColumns?.call(Kept.t),
      updateWhere: updateWhere?.call(Kept.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Kept] and returns the resulting row.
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
  /// The returned [Kept] will have its `id` field set.
  Future<Kept?> upsertRow(
    _is.DatabaseSession session,
    Kept row, {
    required _is.ColumnSelections<KeptTable> conflictColumns,
    _is.ColumnSelections<KeptTable>? updateColumns,
    _is.WhereExpressionBuilder<KeptTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Kept>(
      row,
      conflictColumns: conflictColumns(Kept.t),
      updateColumns: updateColumns?.call(Kept.t),
      updateWhere: updateWhere?.call(Kept.t),
      transaction: transaction,
    );
  }

  /// Updates all [Kept]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Kept>> update(
    _is.DatabaseSession session,
    List<Kept> rows, {
    _is.ColumnSelections<KeptTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Kept>(
      rows,
      columns: columns?.call(Kept.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Kept]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Kept> updateRow(
    _is.DatabaseSession session,
    Kept row, {
    _is.ColumnSelections<KeptTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Kept>(
      row,
      columns: columns?.call(Kept.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Kept] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Kept?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<KeptUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Kept>(
      id,
      columnValues: columnValues(Kept.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Kept]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Kept>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<KeptUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<KeptTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<KeptTable>? orderBy,
    _is.OrderByListBuilder<KeptTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Kept>(
      columnValues: columnValues(Kept.t.updateTable),
      where: where(Kept.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Kept.t),
      orderByList: orderByList?.call(Kept.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Kept]s in the list and returns the deleted rows.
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
  Future<List<Kept>> delete(
    _is.DatabaseSession session,
    List<Kept> rows, {
    _is.OrderByBuilder<KeptTable>? orderBy,
    _is.OrderByListBuilder<KeptTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Kept>(
      rows,
      orderBy: orderBy?.call(Kept.t),
      orderByList: orderByList?.call(Kept.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Kept].
  Future<Kept> deleteRow(
    _is.DatabaseSession session,
    Kept row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Kept>(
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
  Future<List<Kept>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<KeptTable> where,
    _is.OrderByBuilder<KeptTable>? orderBy,
    _is.OrderByListBuilder<KeptTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Kept>(
      where: where(Kept.t),
      orderBy: orderBy?.call(Kept.t),
      orderByList: orderByList?.call(Kept.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<KeptTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Kept>(
      where: where?.call(Kept.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Kept] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<KeptTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Kept>(
      where: where(Kept.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
