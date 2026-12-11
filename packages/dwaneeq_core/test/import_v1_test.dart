import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

import '../tool/import_v1.dart';
import 'helpers.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory folder;
  late String path;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('dwaneeq_v1_test');
    path = '${folder.path}/v1.db';
    _writeV1(path);
  });
  tearDown(() => folder.deleteSync(recursive: true));

  void run(String sql) => sqlite3.open(path)
    ..execute(sql)
    ..dispose();

  Map<String, dynamic> plan() =>
      jsonDecode(makePlan(readV1(path))) as Map<String, dynamic>;

  Future<List<Entry>> imported(String backup, {int times = 1}) async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final actions = Actions(database);
    await startWithCash(actions);
    for (var i = 0; i < times; i++) {
      await actions.backup.import(backup);
    }
    final balances = walletBalances(
      await actions.read.wallets.get(),
      await actions.read.entries().get(),
    );
    expect(balances.values, [e('1000')], reason: 'history changes no wallet');
    return actions.read.entries().get();
  }

  test('the unedited plan keeps every category and total', () async {
    final result = await convert(readV1(path), jsonEncode(plan()));
    expect(result.months.map((month) => month.matches), [true, true]);
    expect(result.months.first.v2Income, e('500'));
    expect(result.months.first.v2Spending, e('12.75') - e('40'));
    expect(result.months.first.refunds, e('40'));
    final entries = await imported(result.backup, times: 2);
    expect(entries.map((entry) => entry.note), [
      'card balance',
      'bus',
      'shirt returned',
      'wrong type',
      'bread',
    ]);
    expect(entries.every((entry) => entry.isReportOnly), isTrue);
  });

  test('entries can be left out, and categories joined', () async {
    final edited = plan()..['leave_out'] = [1];
    (edited['categories'] as Map<String, dynamic>)
      ..['food']['category'] = 'Daily'
      ..['food']['subcategory'] = 'Food'
      ..['transportations']['category'] = 'Daily';
    final result = await convert(readV1(path), jsonEncode(edited));
    expect(result.months.map((month) => month.matches), [true, true]);
    expect(result.months.first.v2Income, e('0'));
    expect(result.leftOut.single.note, 'card balance');
    final entries = await imported(result.backup);
    expect(entries, hasLength(4));
    final tables =
        (jsonDecode(result.backup) as Map<String, dynamic>)['tables']
            as Map<String, dynamic>;
    expect([
      for (final row in tables['categories'] as List) row['name'],
    ], unorderedEquals(['Daily', 'Food']));
  });

  test('an expense saved under an income category needs sorting', () async {
    final result = await convert(readV1(path), jsonEncode(plan()));
    final wrong = (await imported(
      result.backup,
    )).singleWhere((entry) => entry.note == 'wrong type');
    expect(wrong.kind, EntryKind.expense);
    expect(wrong.categoryId, isNull);
  });

  test('a plan with mistakes is refused', () {
    void change(void Function(Map<String, dynamic> plan) edit) {
      final edited = plan();
      edit(edited);
      expect(
        () => convert(readV1(path), jsonEncode(edited)),
        throwsA(isA<V1Problem>()),
      );
    }

    change((plan) => plan['leave_out'] = [99]);
    change((plan) => (plan['categories'] as Map).remove('food'));
    change((plan) => plan['categories']['food']['kind'] = 'income');
    change((plan) => plan['categories']['food']['kind'] = 'gift');
  });

  test('data that cannot be converted exactly is refused', () {
    for (final sql in [
      'UPDATE transactions SET amount = 1.234 WHERE transaction_id = 2',
      'UPDATE transactions SET amount = 0 WHERE transaction_id = 2',
      "UPDATE transactions SET currency = 'USD' WHERE transaction_id = 2",
      'UPDATE transactions SET user_id = 2 WHERE transaction_id = 2',
    ]) {
      _writeV1(path);
      run(sql);
      expect(() => readV1(path), throwsA(isA<V1Problem>()), reason: sql);
    }
  });
}

void _writeV1(String path) {
  if (File(path).existsSync()) File(path).deleteSync();
  sqlite3.open(path)
    ..execute('''
      CREATE TABLE users (user_id INTEGER PRIMARY KEY, signup_date TEXT);
      CREATE TABLE settings (user_id INTEGER, lang TEXT, main_currency TEXT);
      CREATE TABLE categories (category_id INTEGER PRIMARY KEY, key TEXT,
        type TEXT);
      CREATE TABLE category_translations (category_id INTEGER, lang TEXT,
        name TEXT);
      CREATE TABLE transactions (transaction_id INTEGER PRIMARY KEY,
        user_id INTEGER, type TEXT, category_id INTEGER, amount REAL,
        currency TEXT, date TEXT, note TEXT);
      INSERT INTO users VALUES (1, '2026-01-01');
      INSERT INTO settings VALUES (1, 'en', 'EGP');
      INSERT INTO categories VALUES (1, 'salary', 'income'),
        (2, 'refund', 'income'), (3, 'food', 'expense'),
        (4, 'transportations', 'expense');
      INSERT INTO category_translations VALUES (1, 'en', 'Salary'),
        (3, 'en', 'Food'), (3, 'ar', 'طعام'), (4, 'en', 'Transport');
      INSERT INTO transactions VALUES
        (1, 1, 'income', 1, 500, 'EGP', '2026-01-05', 'card balance'),
        (2, 1, 'expense', 4, 10.1, 'EGP', '2026-01-31', 'bus'),
        (3, 1, 'income', 2, 40, 'EGP', '2026-01-31', 'shirt returned'),
        (4, 1, 'expense', 1, 2.65, 'EGP', '2026-01-31', 'wrong type'),
        (5, 1, 'expense', 3, 30, 'EGP', '2026-02-01', 'bread');
    ''')
    ..dispose();
}
