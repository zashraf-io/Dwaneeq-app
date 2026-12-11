import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'converters.dart';
import 'database.dart';
import 'tables.dart';

const _uuid = Uuid();

String newId() => _uuid.v4();

/// The same id on every device for the same [name] under [parentId].
String derivedId(String parentId, String name) => _uuid.v5(parentId, name);

/// [dueOn] is written as `yyyy-mm-dd`.
String eventIdOf(String scheduleId, String dueOn) =>
    derivedId(scheduleId, dueOn);

/// Writes synced rows. Every write is stored together with the outbox item
/// that will send it to the server, or not at all.
final class ChangeWriter {
  ChangeWriter(this._database, {required DateTime Function() now}) : _now = now;

  final LocalDatabase _database;
  final DateTime Function() _now;

  /// Runs [work] as one change: everything in it is saved and synced together.
  /// Inside another change, it becomes part of that one.
  Future<T> change<T>(Future<T> Function(Change change) work) {
    final outer = Zone.current[this] as Change?;
    if (outer != null) {
      return _database.transaction(() async {
        final before = outer._rows.length;
        try {
          return await work(outer);
        } catch (_) {
          outer._rows.length = before;
          rethrow;
        }
      });
    }
    final change = Change._(_database, _now().toUtc());
    return runZoned(
      () => _database.transaction(() async {
        final result = await work(change);
        if (change._rows.isNotEmpty) {
          await _database
              .into(_database.outbox)
              .insert(
                OutboxCompanion.insert(
                  changeId: newId(),
                  createdAt: change.at,
                  payload: jsonEncode(change._rows),
                ),
              );
        }
        return result;
      }),
      zoneValues: {this: change},
    );
  }
}

/// The rows written so far in one change.
final class Change {
  Change._(this._database, this.at);

  final LocalDatabase _database;

  /// The time of the whole change, in UTC.
  final DateTime at;

  final List<Map<String, Object?>> _rows = [];

  /// Adds a row. [row] must contain its id and creation time.
  Future<void> insert<T extends SyncedTable, D>(
    TableInfo<T, D> table,
    Insertable<D> row,
  ) async {
    await _database.into(table).insert(row);
    final values = _valuesOf(row);
    _log('insert', table, values.remove('id')! as String, values);
  }

  /// Adds a row from an import, given as values by column name.
  Future<void> insertValues(
    TableInfo<Table, Object?> table,
    Map<String, Object?> row,
  ) async {
    final places = List.filled(row.length, '?').join(', ');
    await _database.customInsert(
      'INSERT INTO ${table.actualTableName} (${row.keys.join(', ')}) '
      'VALUES ($places)',
      variables: [for (final value in row.values) Variable(_raw(value))],
      updates: {table},
    );
    final values = {...row};
    _log('insert', table, values.remove('id')! as String, values);
  }

  /// Writes the values in [row] that differ from what is stored.
  Future<void> update<T extends SyncedTable, D>(
    TableInfo<T, D> table,
    String id,
    Insertable<D> row,
  ) async {
    final stored = await _stored(table, id);
    if (stored == null || stored['deleted_at'] != null) {
      throw StateError('There is no row $id in ${table.actualTableName}');
    }
    final values = _changeableValuesOf(row)
      ..removeWhere((column, value) => stored[column] == _raw(value));
    if (values.isEmpty) return;
    await _set(table, id, values);
    _log('update', table, id, values);
  }

  /// Marks a row as deleted. Deleting it again does nothing.
  Future<void> delete<T extends SyncedTable, D>(
    TableInfo<T, D> table,
    String id,
  ) async {
    final stored = await _stored(table, id);
    if (stored == null || stored['deleted_at'] != null) return;
    final values = {'deleted_at': const TimeText().toSql(at)};
    await _set(table, id, values);
    _log('delete', table, id, values);
  }

  /// Brings back a deleted row, and changes it to [row] if given.
  Future<void> restore<T extends SyncedTable, D>(
    TableInfo<T, D> table,
    String id, [
    Insertable<D>? row,
  ]) async {
    final values = {
      if (row != null) ..._changeableValuesOf(row),
      'deleted_at': null,
    };
    await _set(table, id, values);
    _log('restore', table, id, values);
  }

  /// Saves a row whose id is always the same for the same thing. It may be
  /// new, stored already, or deleted earlier.
  Future<void> put<T extends SyncedTable, D>(
    TableInfo<T, D> table,
    String id,
    Insertable<D> row,
  ) async {
    final stored = await _stored(table, id);
    if (stored == null) return insert(table, row);
    if (stored['deleted_at'] != null) return restore(table, id, row);
    return update(table, id, row);
  }

  void _log(
    String action,
    TableInfo<Table, Object?> table,
    String id,
    Map<String, Object?> values,
  ) => _rows.add({
    'table': table.actualTableName,
    'id': id,
    'action': action,
    'values': values,
  });

  Future<Map<String, Object?>?> _stored(
    TableInfo<Table, Object?> table,
    String id,
  ) async {
    final row = await _database
        .customSelect(
          'SELECT * FROM ${table.actualTableName} WHERE id = ?',
          variables: [Variable.withString(id)],
        )
        .getSingleOrNull();
    return row?.data;
  }

  Future<void> _set(
    TableInfo<Table, Object?> table,
    String id,
    Map<String, Object?> values,
  ) async {
    final columns = values.keys.map((column) => '$column = ?').join(', ');
    final count = await _database.customUpdate(
      'UPDATE ${table.actualTableName} SET $columns WHERE id = ?',
      variables: [
        for (final value in values.values) Variable(_raw(value)),
        Variable.withString(id),
      ],
      updates: {table},
      updateKind: UpdateKind.update,
    );
    if (count != 1) {
      throw StateError('There is no row $id in ${table.actualTableName}');
    }
  }
}

Map<String, Object?> _valuesOf(Insertable<Object?> row) => {
  for (final MapEntry(key: column, value: expression)
      in row.toColumns(false).entries)
    column: (expression as Variable).value,
};

Map<String, Object?> _changeableValuesOf(Insertable<Object?> row) =>
    _valuesOf(row)
      ..remove('id')
      ..remove('created_at');

/// SQLite has no booleans; the server does.
Object? _raw(Object? value) => value is bool ? (value ? 1 : 0) : value;
