import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  // Each simulated device has its own database.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late LocalDatabase database;
  late Actions actions;
  final opened = <LocalDatabase>[];

  Actions open() {
    final database = LocalDatabase(NativeDatabase.memory());
    opened.add(database);
    var now = DateTime(2026, 3, 15, 20);
    return Actions(
      database,
      now: () => now = now.add(const Duration(milliseconds: 1)),
    );
  }

  setUp(() async {
    actions = open();
    database = opened.single;
    await _fill(actions);
  });
  tearDown(() async {
    for (final database in opened) {
      await database.close();
    }
    opened.clear();
  });

  Map<String, dynamic> parsed(String text) =>
      jsonDecode(text) as Map<String, dynamic>;

  Future<String> changed(
    void Function(Map<String, List<dynamic>> tables) change,
  ) async {
    final file = parsed(await actions.backup.export());
    change((file['tables'] as Map<String, dynamic>).cast());
    return jsonEncode(file);
  }

  Matcher refuses(ImportProblem problem) => throwsA(
    isA<ImportRefused>().having(
      (error) => error.invalid.map((row) => row.problem).toSet(),
      'problems',
      {problem},
    ),
  );

  test('a new phone gets back exactly the same data', () async {
    final backup = await actions.backup.export();
    final phone = open();
    final preview = await phone.backup.import(backup);
    expect(preview.alreadyPresent, 0);
    expect(preview.newRows['entries'], 6);
    expect(await phone.backup.export(), backup);
    expect(await _summary(phone), await _summary(actions));
  });

  test('importing twice, or into the same account, adds nothing', () async {
    final backup = await actions.backup.export();
    final sentBefore = await database.select(database.outbox).get();
    final preview = await actions.backup.import(backup);
    expect(preview.newCount, 0);
    expect(preview.alreadyPresent, greaterThan(10));
    expect(
      await database.select(database.outbox).get(),
      hasLength(sentBefore.length),
    );
  });

  test('an old backup does not undo later edits and deletes', () async {
    final backup = await actions.backup.export();
    final entries = await actions.read.entries().get();
    final tea = entries.firstWhere((entry) => entry.note == 'tea');
    await actions.entries.edit(tea.id, [
      EntryInput(
        id: tea.id,
        kind: tea.kind,
        occurredOn: tea.occurredOn,
        amount: e('99'),
        walletId: tea.walletId,
      ),
    ]);
    final rent = entries.firstWhere((entry) => entry.note == 'rent');
    await actions.entries.delete(rent.id);
    final before = await _summary(actions);
    await actions.backup.import(backup);
    expect(await _summary(actions), before);
  });

  group('into another account', () {
    late Actions friend;

    setUp(() async {
      friend = open();
      await startWithCash(friend);
    });

    test('all rows arrive with new ids, once', () async {
      final backup = await actions.backup.export();
      final preview = await friend.backup.import(backup);
      expect(preview.alreadyPresent, 0);
      expect((await friend.backup.import(backup)).newCount, 0);

      final theirs = await friend.read.entries().get();
      final ours = await actions.read.entries().get();
      expect(
        theirs.map((entry) => entry.note),
        ours.map((entry) => entry.note),
      );
      expect(
        theirs.map((entry) => entry.id).toSet().intersection({
          for (final entry in ours) entry.id,
        }),
        isEmpty,
      );
      // The friend also has a Cash wallet of their own.
      final balances = walletBalances(
        await friend.read.wallets.get(),
        theirs,
      ).values.map((balance) => '$balance');
      final ourBalances = walletBalances(
        await actions.read.wallets.get(),
        ours,
      ).values.map((balance) => '$balance');
      expect(balances, unorderedEquals(['1000.00 EGP', ...ourBalances]));
    });

    test('the friend keeps their settings and default wallet', () async {
      final profile = (await friend.read.profile.get())!;
      final wallet = (await friend.read.wallets.get()).single.id;
      await friend.backup.import(await actions.backup.export());
      expect((await friend.read.profile.get())!.id, profile.id);
      final defaults = (await friend.read.wallets.get()).where(
        (wallet) => wallet.isDefault,
      );
      expect(defaults.single.id, wallet);
    });

    test('a postponed bill can be paid and is not asked for again', () async {
      await friend.backup.import(await actions.backup.export());
      Future<List<PendingItem>> waiting() async => pendingItems(
        schedules: await friend.read.schedules.get(),
        events: await friend.read.scheduleEvents.get(),
        entries: await friend.read.entries().get(),
        until: day('2026-03-15'),
      );
      final item = (await waiting()).single;
      expect(item.payOn, day('2026-03-12'));
      await friend.schedules.confirm(
        item.schedule.id,
        item.dueOn,
        EntryInput(
          kind: EntryKind.expense,
          occurredOn: day('2026-03-12'),
          amount: e('300'),
          walletId: item.schedule.walletId,
        ),
      );
      expect(await waiting(), isEmpty);
      expect(await friend.read.scheduleEvents.get(), hasLength(1));
    });

    test('a different base currency is refused', () async {
      final american = open();
      await american.profile.setUp(
        baseCurrency: usd,
        language: 'en',
        wallets: [
          WalletInput(
            name: 'Cash',
            type: WalletType.cash,
            opening: const Money.zero(usd),
            openingDate: day('2026-01-01'),
          ),
        ],
      );
      await expectLater(
        american.backup.import(await actions.backup.export()),
        throwsA(
          isA<ActionRefused>().having(
            (error) => error.problem,
            'problem',
            ActionProblem.baseCurrencyFixed,
          ),
        ),
      );
    });
  });

  group('a damaged file', () {
    Future<void> expectRefused(
      ImportProblem problem,
      void Function(Map<String, List<dynamic>> tables) change,
    ) async {
      final phone = open();
      await expectLater(
        phone.backup.import(await changed(change)),
        refuses(problem),
      );
      expect(await phone.read.profile.get(), isNull);
      expect(await phone.read.entries().get(), isEmpty);
    }

    test('that is cut short, or is something else, is not read', () async {
      final backup = await actions.backup.export();
      for (final text in [
        '',
        '[]',
        '{}',
        backup.substring(0, backup.length ~/ 2),
      ]) {
        await expectLater(
          open().backup.preview(text),
          throwsA(
            isA<BackupUnreadable>().having(
              (error) => error.fault,
              'fault',
              BackupFault.notABackup,
            ),
          ),
        );
      }
    });

    test('from a newer app is not read', () async {
      final file = parsed(await actions.backup.export())..['version'] = 2;
      await expectLater(
        open().backup.preview(jsonEncode(file)),
        throwsA(
          isA<BackupUnreadable>().having(
            (error) => error.fault,
            'fault',
            BackupFault.tooNew,
          ),
        ),
      );
    });

    final unreadable = <String, Object?>{
      'amount_minor': 12.5,
      'kind': 'gift',
      'occurred_on': '2026-2-1',
      'created_at': 'yesterday',
      'id': 'not-an-id',
      'currency': null,
    };
    for (final MapEntry(key: column, value: value) in unreadable.entries) {
      test('with a wrong $column saves nothing', () async {
        await expectRefused(
          ImportProblem.unreadable,
          (tables) => tables['entries']!.last[column] = value,
        );
      });
    }

    test('with a column that is missing or unknown saves nothing', () async {
      await expectRefused(
        ImportProblem.unreadable,
        (tables) => (tables['entries']!.last as Map).remove('note'),
      );
      await expectRefused(
        ImportProblem.unreadable,
        (tables) => tables['entries']!.last['extra'] = 1,
      );
    });

    test('with a row that is there twice saves nothing', () async {
      await expectRefused(
        ImportProblem.repeatedId,
        (tables) => tables['people']!.add(tables['people']!.first),
      );
    });

    test('with a missing person saves nothing', () async {
      await expectRefused(
        ImportProblem.missingReference,
        (tables) => tables['people']!.clear(),
      );
    });

    test('that breaks a rule saves nothing', () async {
      await expectRefused(
        ImportProblem.breaksRules,
        (tables) => tables['entries']!.last['amount_minor'] = -5,
      );
      await expectRefused(
        ImportProblem.breaksRules,
        (tables) => tables['entries']!.last['base_minor'] = 1,
      );
      await expectRefused(
        ImportProblem.breaksRules,
        (tables) => tables['schedules']!.last['every_n'] = 0,
      );
      await expectRefused(ImportProblem.breaksRules, (tables) {
        for (final wallet in tables['wallets']!) {
          wallet['opening_rate'] = null;
        }
      });
    });
  });
}

/// A bit of everything: groups, foreign money, a deleted entry, a merged
/// category, a debt and a postponed bill.
Future<void> _fill(Actions actions) async {
  final cash = await startWithCash(actions);
  final dollars = await actions.wallets.add(
    WalletInput(
      name: 'Dollars',
      type: WalletType.online,
      opening: d('100'),
      openingDate: day('2026-01-01'),
      openingRate: Rate.parse('40.5'),
    ),
  );
  final mona = await actions.people.add('Mona', aliases: ['منى']);
  final food = await actions.categories.add('Food', CategoryType.expense);
  final drinks = await actions.categories.add(
    'Drinks',
    CategoryType.expense,
    parentId: food,
  );
  final old = await actions.categories.add('Eating', CategoryType.expense);

  EntryInput input(
    EntryKind kind,
    Money amount,
    String note, {
    String? category,
    String? person,
    String? to,
    Money? toAmount,
  }) => EntryInput(
    kind: kind,
    occurredOn: day('2026-03-10'),
    amount: amount,
    walletId: amount.currency == usd ? dollars : cash,
    toWalletId: to,
    toAmount: toAmount,
    categoryId: category,
    personId: person,
    rate: amount.currency == usd ? Rate.parse('50.25') : null,
    note: note,
  );

  await actions.entries.add([
    input(EntryKind.expense, e('5'), 'tea', category: drinks),
  ]);
  await actions.entries.add([
    input(EntryKind.expense, e('300'), 'rent', category: old),
    input(EntryKind.given, e('200'), 'her part', person: mona),
  ]);
  await actions.entries.add([input(EntryKind.income, d('20'), 'design')]);
  await actions.entries.add([
    input(
      EntryKind.transfer,
      d('50'),
      'exchange',
      to: cash,
      toAmount: e('2500'),
    ),
  ]);
  final wrong = await actions.entries.add([
    input(EntryKind.expense, e('7'), 'a mistake', category: old),
  ]);
  await actions.entries.delete(wrong.single.id);
  await actions.categories.merge(old, food);

  final bill = await actions.schedules.add(
    ScheduleInput(
      name: 'Internet',
      kind: EntryKind.expense,
      amount: e('300'),
      startOn: day('2026-03-01'),
      unit: RepeatUnit.month,
      walletId: cash,
    ),
  );
  await actions.schedules.postpone(bill, day('2026-03-01'), day('2026-03-12'));
}

Future<Map<String, Object>> _summary(Actions actions) async {
  final entries = await actions.read.entries().get();
  return {
    'balances': {
      for (final MapEntry(:key, :value) in walletBalances(
        await actions.read.wallets.get(),
        entries,
      ).entries)
        key: '$value',
    },
    'debts': '${personBalances(entries)}',
    'entries': [
      for (final entry in entries)
        '${entry.id} ${entry.note} ${entry.amount} ${entry.base}',
    ],
    'categories': [
      for (final category in await actions.read.categories.get())
        '${category.name} ${category.parentId} ${category.mergedIntoId}',
    ],
  };
}
