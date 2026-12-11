/// Turns a Dwaneeq V1 database into a backup file for V2.
///
/// 1. `dart run tool/import_v1.dart plan <v1.db> <plan.json>`
///    writes a list of the V1 categories. Edit it before the next step.
/// 2. `dart run tool/import_v1.dart convert <v1.db> <plan.json> <out.dwaneeq.json>`
///    writes the backup file and compares every month with V1.
///
/// The V1 database is only read. Keep all of these files outside the repo.
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:dwaneeq_core/src/data/backup_file.dart';
import 'package:dwaneeq_core/src/data/changes.dart';
import 'package:dwaneeq_core/src/data/database.dart';
import 'package:dwaneeq_core/src/data/reader.dart';
import 'package:sqlite3/sqlite3.dart' show OpenMode, sqlite3;

/// Any fixed id. It keeps V1 ids apart from all others.
const _v1Space = '6f1c1f0e-7a52-4a0c-9d0b-2f6f0a5d3c11';

Future<void> main(List<String> arguments) async {
  try {
    switch (arguments) {
      case ['plan', final database, final plan]:
        _writeNew(plan, makePlan(readV1(database)));
        stdout.writeln('Edit $plan, then run "convert".');
      case ['convert', final database, final plan, final output]:
        final v1 = readV1(database);
        final result = await convert(v1, File(plan).readAsStringSync());
        stdout.writeln(report(result));
        if (!result.months.every((month) => month.matches)) {
          throw const V1Problem('The totals differ, so nothing was written');
        }
        _writeNew(output, result.backup);
        stdout.writeln('Written: $output');
      default:
        stdout.writeln(
          'plan <v1.db> <plan.json>\n'
          'convert <v1.db> <plan.json> <out.dwaneeq.json>',
        );
        exitCode = 64;
    }
  } on V1Problem catch (problem) {
    stderr.writeln(problem.message);
    exitCode = 1;
  }
}

void _writeNew(String path, String text) {
  final file = File(path);
  if (file.existsSync()) throw V1Problem('$path already exists');
  file.writeAsStringSync(text, flush: true);
}

final class V1Problem implements Exception {
  const V1Problem(this.message);

  final String message;

  @override
  String toString() => message;
}

final class V1Entry {
  const V1Entry({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.note,
    required this.categoryKey,
  });

  final int id;
  final CategoryType type;
  final Money amount;
  final CalendarDate date;
  final String note;

  /// Null if the category is missing or belongs to the other type.
  final String? categoryKey;
}

final class V1Category {
  const V1Category(this.key, this.name, this.type);

  final String key;
  final String name;
  final CategoryType type;
}

final class V1Data {
  const V1Data(this.accountId, this.currency, this.categories, this.entries);

  final String accountId;
  final Currency currency;
  final Map<String, V1Category> categories;
  final List<V1Entry> entries;
}

V1Data readV1(String path) {
  if (!File(path).existsSync()) throw V1Problem('There is no file $path');
  final db = sqlite3.open(path, mode: OpenMode.readOnly);
  try {
    final columns = db
        .select('PRAGMA table_info(transactions)')
        .map((row) => row['name'])
        .toSet();
    if (!columns.contains('category_id')) {
      throw const V1Problem(
        'This is not a V1 database, or it is an older one. '
        'Open it once with the last V1 version first.',
      );
    }
    final users = db.select(
      'SELECT DISTINCT t.user_id, u.signup_date, s.lang, s.main_currency '
      'FROM transactions t LEFT JOIN users u USING (user_id) '
      'LEFT JOIN settings s USING (user_id)',
    );
    if (users.length != 1) {
      throw V1Problem('Expected the entries of 1 user, found ${users.length}');
    }
    final user = users.single;

    final rows = db.select(
      'SELECT t.*, c.key, c.type AS category_type, '
      '(SELECT name FROM category_translations x '
      ' WHERE x.category_id = c.category_id AND x.lang = ?) AS name '
      'FROM transactions t LEFT JOIN categories c USING (category_id) '
      'ORDER BY t.transaction_id',
      [user['lang'] ?? 'ar'],
    );
    final currencies = {for (final row in rows) row['currency'] as String};
    if (currencies.length != 1) {
      throw V1Problem(
        'Entries in several currencies need their old rates: $currencies',
      );
    }
    final currency = Currency.of(currencies.single);

    final categories = <String, V1Category>{};
    final entries = <V1Entry>[];
    for (final row in rows) {
      final id = row['transaction_id'] as int;
      final type = CategoryType.values.byName(row['type'] as String);
      final fits = row['key'] != null && row['category_type'] == type.name;
      final key = fits ? row['key'] as String : null;
      if (key != null) {
        final name = (row['name'] as String?)?.trim() ?? '';
        categories[key] = V1Category(key, name.isEmpty ? key : name, type);
      }
      entries.add(
        V1Entry(
          id: id,
          type: type,
          amount: _money(id, row['amount'] as num, currency),
          date: CalendarDate.parse(row['date'] as String),
          note: (row['note'] as String?)?.trim() ?? '',
          categoryKey: key,
        ),
      );
    }
    return V1Data(
      derivedId(_v1Space, 'account ${user['signup_date']}'),
      currency,
      categories,
      entries,
    );
  } finally {
    db.dispose();
  }
}

/// V1 stored money as a floating point number.
Money _money(int id, num amount, Currency currency) {
  final exact = amount * (currency == Currency.kwd ? 1000 : 100);
  final minor = exact.round();
  if (minor <= 0 || (exact - minor).abs() > 0.001) {
    throw V1Problem('Entry $id has the amount $amount');
  }
  return Money(minor, currency);
}

/// A list that the user edits before converting.
String makePlan(V1Data v1) {
  final counts = <String?, int>{};
  for (final entry in v1.entries) {
    counts[entry.categoryKey] = (counts[entry.categoryKey] ?? 0) + 1;
  }
  final ordered = v1.categories.values.toList()
    ..sort((a, b) => counts[b.key]!.compareTo(counts[a.key]!));
  return const JsonEncoder.withIndent('  ').convert({
    'help': [
      'category: the name in V2, or null to leave the entries unsorted.',
      'subcategory: a second level, or null.',
      'kind: expense, income, or refund (money back for a purchase).',
      'A refund needs the category of what was bought, or null.',
      'leave_out: V1 numbers of entries that should not be imported, such as '
          'card balances that were logged as income.',
    ],
    'categories': {
      for (final category in ordered)
        category.key: {
          'v1_name': category.name,
          'entries': counts[category.key],
          'kind': category.key == 'refund' ? 'refund' : category.type.name,
          'category': category.key == 'refund' ? null : category.name,
          'subcategory': null,
        },
    },
    'leave_out': <int>[],
  });
}

typedef _Target = ({EntryKind kind, String? category, String? subcategory});

final class _Plan {
  const _Plan(this.targets, this.leaveOut);

  factory _Plan.parse(String text, V1Data v1) {
    try {
      final plan =
          jsonDecode(text.replaceFirst('﻿', '')) as Map<String, dynamic>;
      final rows = (plan['categories'] as Map<String, dynamic>)
          .cast<String, Map<String, dynamic>>();
      final leaveOut = (plan['leave_out'] as List<dynamic>).cast<int>().toSet();
      final known = {for (final entry in v1.entries) entry.id};
      if (!known.containsAll(leaveOut)) {
        throw V1Problem('Not in V1: ${leaveOut.difference(known)}');
      }
      final targets = <String, _Target>{};
      for (final category in v1.categories.values) {
        final row = rows[category.key];
        if (row == null) {
          throw V1Problem('The plan has no category "${category.key}"');
        }
        final kind = EntryKind.values.byName(row['kind'] as String);
        final isAllowed = category.type == CategoryType.expense
            ? kind == EntryKind.expense
            : kind == EntryKind.income || kind == EntryKind.refund;
        if (!isAllowed) {
          throw V1Problem('"${category.name}" cannot be ${kind.name}');
        }
        final name = _clean(row['category']);
        final subcategory = _clean(row['subcategory']);
        if (name == null && subcategory != null) {
          throw V1Problem('"$subcategory" needs a category above it');
        }
        targets[category.key] = (
          kind: kind,
          category: name,
          subcategory: subcategory,
        );
      }
      return _Plan(targets, leaveOut);
    } on V1Problem {
      rethrow;
    } catch (error) {
      throw V1Problem('The plan cannot be read: $error');
    }
  }

  final Map<String, _Target> targets;
  final Set<int> leaveOut;
}

String? _clean(Object? name) {
  final text = (name as String?)?.trim().replaceAll(RegExp(r'\s+'), ' ') ?? '';
  return text.isEmpty ? null : text;
}

/// One month in V1, and in V2 after really importing the file.
final class MonthCheck {
  const MonthCheck({
    required this.month,
    required this.v1Income,
    required this.v1Spending,
    required this.leftOutIncome,
    required this.leftOutSpending,
    required this.refunds,
    required this.v2Income,
    required this.v2Spending,
  });

  final CalendarDate month;
  final Money v1Income;
  final Money v1Spending;
  final Money leftOutIncome;
  final Money leftOutSpending;

  /// Income in V1, less spending in V2.
  final Money refunds;
  final Money v2Income;
  final Money v2Spending;

  bool get matches =>
      v2Income == v1Income - leftOutIncome - refunds &&
      v2Spending == v1Spending - leftOutSpending - refunds;
}

final class V1Result {
  const V1Result(this.backup, this.months, this.leftOut, this.unsorted);

  final String backup;
  final List<MonthCheck> months;
  final List<V1Entry> leftOut;
  final int unsorted;
}

Future<V1Result> convert(V1Data v1, String planText) async {
  final plan = _Plan.parse(planText, v1);
  final backup = await _writeBackup(v1, plan);

  // The check uses what the app would show, not what was just calculated.
  final database = LocalDatabase(NativeDatabase.memory());
  try {
    final actions = Actions(database);
    await actions.profile.setUp(
      baseCurrency: v1.currency,
      language: 'ar',
      wallets: [
        WalletInput(
          name: 'Cash',
          type: WalletType.cash,
          opening: Money.zero(v1.currency),
          openingDate: CalendarDate.parse('2000-01-01'),
        ),
      ],
    );
    await actions.backup.import(backup);
    final entries = await actions.read.entries().get();
    return V1Result(
      backup,
      _compare(v1, plan, entries),
      [
        for (final entry in v1.entries)
          if (plan.leaveOut.contains(entry.id)) entry,
      ],
      entries.where((entry) => entry.categoryId == null).length,
    );
  } finally {
    await database.close();
  }
}

Future<String> _writeBackup(V1Data v1, _Plan plan) async {
  final database = LocalDatabase(NativeDatabase.memory());
  try {
    final start = DateTime.utc(2000);
    final categoryIds = <String, String>{};
    Future<String> category(
      CategoryType type,
      String name,
      String? parentId,
    ) async {
      final path = '${type.name} ${parentId ?? ''} ${name.toLowerCase()}';
      final id = derivedId(v1.accountId, path);
      if (categoryIds.containsKey(id)) return id;
      categoryIds[id] = name;
      await database
          .into(database.categories)
          .insert(
            CategoriesCompanion.insert(
              id: id,
              createdAt: start.add(Duration(microseconds: categoryIds.length)),
              name: name,
              type: type,
              parentId: Value(parentId),
            ),
          );
      return id;
    }

    for (final entry in v1.entries) {
      if (plan.leaveOut.contains(entry.id)) continue;
      final target = plan.targets[entry.categoryKey];
      final kind =
          target?.kind ??
          (entry.type == CategoryType.income
              ? EntryKind.income
              : EntryKind.expense);
      String? categoryId;
      if (target?.category case final name?) {
        categoryId = await category(kind.categoryType!, name, null);
        if (target?.subcategory case final name?) {
          categoryId = await category(kind.categoryType!, name, categoryId);
        }
      }
      await database
          .into(database.entries)
          .insert(
            rowOfEntry(
              Entry(
                id: derivedId(v1.accountId, 'entry ${entry.id}'),
                kind: kind,
                occurredOn: entry.date,
                // V1 has no times. Its numbers give the order in a day.
                createdAt: start.add(Duration(seconds: entry.id)),
                amount: entry.amount,
                base: entry.amount,
                categoryId: categoryId,
                note: entry.note,
                source: EntrySource.import,
              ),
            ),
          );
    }
    final file = await BackupFile.read(
      database,
      accountId: v1.accountId,
      baseCurrency: v1.currency,
    );
    return file.encode();
  } finally {
    await database.close();
  }
}

List<MonthCheck> _compare(V1Data v1, _Plan plan, List<Entry> entries) {
  final zero = Money.zero(v1.currency);
  final months = {
    for (final entry in v1.entries) entry.date.firstOfMonth,
  }.toList()..sort();
  return [
    for (final month in months)
      () {
        Money sum(bool Function(V1Entry entry) test) => v1.entries
            .where((entry) => entry.date.firstOfMonth == month && test(entry))
            .fold(zero, (total, entry) => total + entry.amount);
        bool isOut(V1Entry entry) => plan.leaveOut.contains(entry.id);
        bool isIncome(V1Entry entry) => entry.type == CategoryType.income;
        final v2 = totalsFor(
          entries,
          const [],
          v1.currency,
          from: month,
          to: month.lastOfMonth,
        );
        return MonthCheck(
          month: month,
          v1Income: sum(isIncome),
          v1Spending: sum((entry) => !isIncome(entry)),
          leftOutIncome: sum((entry) => isIncome(entry) && isOut(entry)),
          leftOutSpending: sum((entry) => !isIncome(entry) && isOut(entry)),
          refunds: sum(
            (entry) =>
                !isOut(entry) &&
                plan.targets[entry.categoryKey]?.kind == EntryKind.refund,
          ),
          v2Income: v2.income,
          v2Spending: v2.spending,
        );
      }(),
  ];
}

String report(V1Result result) {
  final lines = [
    [
      'Month',
      'V1 income',
      'Left out',
      'V2 income',
      'V1 spending',
      'Left out',
      'V2 spending',
      'Refunds',
      '',
    ],
    for (final month in result.months)
      [
        month.month.toString().substring(0, 7),
        month.v1Income.toDecimalString(),
        month.leftOutIncome.toDecimalString(),
        month.v2Income.toDecimalString(),
        month.v1Spending.toDecimalString(),
        month.leftOutSpending.toDecimalString(),
        month.v2Spending.toDecimalString(),
        month.refunds.toDecimalString(),
        month.matches ? 'ok' : 'DIFFERENT',
      ],
  ];
  return [
    for (final line in lines)
      line.map((cell) => cell.padLeft(12)).join().trimRight(),
    '',
    'Left out: ${result.leftOut.length} entries',
    for (final entry in result.leftOut)
      '  ${entry.id}  ${entry.date}  ${entry.amount}  ${entry.note}',
    'Without a category: ${result.unsorted}',
  ].join('\n');
}
