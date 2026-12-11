import 'package:drift/drift.dart';

import '../data/changes.dart';
import '../data/database.dart';
import '../data/reader.dart';
import '../domain/calendar_date.dart';
import '../domain/money.dart';
import 'problems.dart';

/// What every group of actions works with.
final class ActionContext {
  ActionContext(this.database, {required DateTime Function() now})
    : _now = now,
      read = Reader(database),
      _writer = ChangeWriter(database, now: now);

  final LocalDatabase database;
  final Reader read;
  final ChangeWriter _writer;
  final DateTime Function() _now;

  /// The user's local date.
  CalendarDate get today => CalendarDate.fromLocal(_now().toLocal());

  Future<T> change<T>(Future<T> Function(Change change) work) =>
      _writer.change(work);

  Future<Currency> baseCurrency() async =>
      (await read.profile.get())?.baseCurrency ??
      (throw const ActionRefused(ActionProblem.notSetUp));

  /// Whether any of [columns] holds [id]. Deleted rows count, because they can
  /// be restored.
  Future<bool> isReferenced(
    String id,
    Map<TableInfo<Table, Object?>, List<String>> columns,
  ) async {
    final checks = [
      for (final MapEntry(key: table, value: names) in columns.entries)
        for (final name in names)
          'EXISTS (SELECT 1 FROM ${table.actualTableName} WHERE $name = ?1)',
    ];
    final row = await database
        .customSelect(
          'SELECT ${checks.join(' OR ')} AS used',
          variables: [Variable.withString(id)],
        )
        .getSingle();
    return row.read<bool>('used');
  }
}

/// [name] without extra spaces. Refuses an empty one.
String cleanName(String name) {
  final clean = name.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (clean.isEmpty) throw const ActionRefused(ActionProblem.nameEmpty);
  return clean;
}

bool isSameName(String a, String b) => a.toLowerCase() == b.toLowerCase();

extension FindOrRefuse<T> on Iterable<T> {
  /// The first item that passes [test]. Refuses if there is none.
  T find(bool Function(T item) test) {
    for (final item in this) {
      if (test(item)) return item;
    }
    throw const ActionRefused(ActionProblem.notFound);
  }
}
