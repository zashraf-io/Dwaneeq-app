import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:dwaneeq/app.dart';
import 'package:dwaneeq/data/app_lock.dart';
import 'package:dwaneeq/data/home_widget.dart';
import 'package:dwaneeq/data/ledger.dart';
import 'package:dwaneeq/data/rates.dart';
import 'package:dwaneeq/data/reminders.dart';
import 'package:dwaneeq/data/update.dart';
import 'package:dwaneeq/features/settings/backup.dart';
import 'package:dwaneeq/ui/look.dart';
import 'package:dwaneeq/ui/panels.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart' hide Actions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const egp = Currency.egp;
const usd = Currency.usd;

Money e(String amount) => Money.parse(amount, egp);

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late LocalDatabase database;
  late Actions actions;
  var now = DateTime(2026, 3, 15, 20);

  late _Phone phone;
  late _Widget widget;
  late String? newRelease;
  late _Installer? installer;
  late _DeviceLock? deviceLock;

  /// What can be downloaded. Nothing, as if there were no internet.
  late Map<String, String> online;
  late String? chosenFile;
  late String? savedFile;

  setUp(() {
    now = DateTime(2026, 3, 15, 20);
    online = {};
    phone = _Phone();
    widget = _Widget();
    newRelease = null;
    installer = null;
    deviceLock = null;
    chosenFile = savedFile = null;
    database = LocalDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    actions = Actions(
      database,
      now: () => now = now.add(const Duration(milliseconds: 1)),
    );
  });
  tearDown(() => database.close());

  /// Also waits for work that shows nothing until it is done.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    await tester.pumpAndSettle();
  }

  Future<void> start(
    WidgetTester tester, {
    String language = 'en',
    String? open,
  }) async {
    // A small phone. Text that does not fit fails the test.
    tester.view
      ..physicalSize = const Size(360 * 2, 1500 * 2)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [Locale(language)];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          actionsProvider.overrideWithValue(actions),
          clockProvider.overrideWithValue(() => now),
          rateSourceProvider.overrideWithValue(
            (date) async => switch (online['$date']) {
              null => null,
              final rate => [MarketRate(date, egp, Rate.parse(rate))],
            },
          ),
          notificationsProvider.overrideWithValue(phone),
          releaseSourceProvider.overrideWithValue(() async => newRelease),
          updateInstallerProvider.overrideWithValue(installer),
          deviceLockProvider.overrideWithValue(deviceLock),
          updateFetchProvider.overrideWithValue(
            (url) async => Stream.value(utf8.encode(online['$url']!)),
          ),
          homeWidgetProvider.overrideWithValue(widget),
          openFileProvider.overrideWithValue(() async => chosenFile),
          saveFileProvider.overrideWithValue((name, text) async {
            savedFile = text;
            return true;
          }),
        ],
        child: const DwaneeqApp(),
      ),
    );
    await settle(tester);
    if (open != null) {
      await tester.tap(find.text(open).last);
      await settle(tester);
    }
  }

  Future<void> setUpCash({String language = 'en'}) => actions.profile.setUp(
    baseCurrency: egp,
    language: language,
    wallets: [
      WalletInput(
        name: 'Cash',
        type: WalletType.cash,
        opening: e('1000'),
        openingDate: CalendarDate.parse('2026-01-01'),
      ),
    ],
  );

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pump();
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await settle(tester);
  }

  Future<void> create(WidgetTester tester, String name) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      name,
    );
    await settle(tester);
    await tap(tester, 'Create');
  }

  Finder under(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(Column));

  Future<void> tapNewUnder(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: under(label).first,
        matching: find.widgetWithText(ChoiceButton, 'New'),
      ),
    );
    await settle(tester);
  }

  testWidgets('from the first start to the first purchase', (tester) async {
    await start(tester);
    expect(find.text('Where is your money?'), findsOneWidget);
    await tap(tester, 'Cash');
    await type(tester, 'walletOpening', '٥٠٠');
    await tap(tester, 'Save');
    await tap(tester, 'Add wallet');
    await type(tester, 'walletName', 'cash');
    await tap(tester, 'Save');
    expect(find.text('This name is already used'), findsOneWidget);
    await type(tester, 'walletName', 'Fawry');
    await tap(tester, 'Save');
    await tap(tester, 'Start');
    await tap(tester, 'Add');

    await type(tester, 'amount', '12٫5');
    await tapNewUnder(tester, 'Category');
    await create(tester, 'Food');
    await type(tester, 'note', 'bread');
    await tap(tester, 'Save');

    final entry = (await actions.read.entries().get()).single;
    expect(entry.amount, e('12.5'));
    expect(entry.note, 'bread');
    expect(find.text('Logged today'), findsOneWidget);
    expect(find.text('bread · Cash'), findsOneWidget);
    final amount = tester.widget<TextFormField>(
      find.descendant(
        of: find.byKey(const Key('amount')),
        matching: find.byType(TextFormField),
      ),
    );
    expect(amount.initialValue, isEmpty);

    await tap(tester, 'Home');
    expect(find.textContaining('487.50'), findsWidgets);
  });

  testWidgets('a missing amount is pointed out and nothing is saved', (
    tester,
  ) async {
    await setUpCash();
    await start(tester, open: 'Add');
    await tap(tester, 'Save');
    expect(find.text('Enter an amount above zero'), findsOneWidget);
    expect(await actions.read.entries().get(), isEmpty);
  });

  testWidgets('a shared purchase is part spending and part debt', (
    tester,
  ) async {
    await setUpCash();
    await actions.people.add('Omar');
    await start(tester, open: 'Add');
    await type(tester, 'amount', '300');
    await tap(tester, 'Omar');
    await tap(tester, 'Yes, their part');
    await type(tester, 'myPart', '300');
    await tap(tester, 'Save');
    expect(find.text('Your part must be less than the total'), findsOneWidget);
    await type(tester, 'myPart', '100');
    await tap(tester, 'Save');

    final saved = await actions.read.entries().get();
    expect(saved.map((entry) => (entry.kind, entry.amount)), [
      (EntryKind.expense, e('100')),
      (EntryKind.given, e('200')),
    ]);
    expect(find.textContaining('-300'), findsOneWidget);
    await tap(tester, 'Home');
    expect(find.text('owes you'), findsOneWidget);
    expect(find.textContaining('200'), findsWidgets);
  });

  testWidgets('an entry can be changed, deleted and brought back', (
    tester,
  ) async {
    await setUpCash();
    await start(tester, open: 'Add');
    await type(tester, 'amount', '20');
    await type(tester, 'note', 'tea');
    await tap(tester, 'Save');
    await tap(tester, 'tea · Cash');
    await type(tester, 'amount', '25');
    await tap(tester, 'Save');
    expect((await actions.read.entries().get()).single.amount, e('25'));

    await tap(tester, 'tea · Cash');
    await tester.tap(find.byTooltip('Delete'));
    await settle(tester);
    expect(await actions.read.entries().get(), isEmpty);
    await tap(tester, 'Undo');
    expect((await actions.read.entries().get()).single.amount, e('25'));
  });

  testWidgets('the same purchase twice is asked about', (tester) async {
    await setUpCash();
    await start(tester, open: 'Add');
    for (var i = 0; i < 2; i++) {
      await type(tester, 'amount', '20');
      await tap(tester, 'Save');
    }
    expect(find.text('Already logged'), findsOneWidget);
    await tap(tester, 'Cancel');
    expect(await actions.read.entries().get(), hasLength(1));
    await tap(tester, 'Save');
    await tap(tester, 'Add again');
    expect(await actions.read.entries().get(), hasLength(2));
  });

  Future<void> addPayPal() => actions.wallets.add(
    WalletInput(
      name: 'PayPal',
      type: WalletType.online,
      opening: const Money.zero(usd),
      openingDate: CalendarDate.parse('2026-01-01'),
    ),
  );

  testWidgets('the rate of the day is used without typing it', (tester) async {
    await setUpCash();
    await addPayPal();
    online = {'2026-03-15': '50', '2026-03-14': '49'};
    await start(tester, open: 'Add');
    await tap(tester, 'Income');
    await tap(tester, 'PayPal');
    await type(tester, 'amount', '100');
    expect(find.textContaining('Rate of 15 March 2026'), findsOneWidget);
    await tap(tester, 'Yesterday');
    expect(find.textContaining('Rate of 14 March 2026'), findsOneWidget);
    await tap(tester, 'Save');
    expect((await actions.read.entries().get()).single.base, e('4900'));

    await tap(tester, 'Income');
    await tap(tester, 'PayPal');
    await type(tester, 'amount', '200');
    await tap(tester, 'Other rate');
    await type(tester, 'rate', '48');
    await tap(tester, 'Save');
    final typed = (await actions.read.entries().get()).last;
    expect((typed.base, typed.rateSource), (e('9600'), RateSource.user));
  });

  testWidgets('without internet the last rate is used, then corrected', (
    tester,
  ) async {
    await setUpCash();
    await addPayPal();
    await actions.rates.save([
      MarketRate(CalendarDate.parse('2026-02-01'), egp, Rate.parse('47')),
    ]);
    await start(tester, open: 'Add');
    await tap(tester, 'Income');
    await tap(tester, 'PayPal');
    await type(tester, 'amount', '100');
    expect(find.textContaining('Rate of 1 February 2026'), findsOneWidget);
    await tap(tester, 'Save');
    expect((await actions.read.entries().get()).single.base, e('4700'));

    online = {'2026-03-15': '50'};
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect((await actions.read.entries().get()).single.base, e('5000'));
  });

  testWidgets('a rate is asked for only if none was ever saved', (
    tester,
  ) async {
    await setUpCash();
    await addPayPal();
    await start(tester, open: 'Add');
    await tap(tester, 'Income');
    await tap(tester, 'PayPal');
    await type(tester, 'amount', '100');
    await tap(tester, 'Save');
    expect(find.textContaining('No rate is saved yet'), findsOneWidget);
    await type(tester, 'rate', '50');
    await tap(tester, 'Save');
    expect((await actions.read.entries().get()).single.base, e('5000'));

    await tap(tester, 'Transfer');
    final wallets = under('From').first;
    await tester.tap(
      find.descendant(of: wallets, matching: find.text('PayPal')),
    );
    await settle(tester);
    await tester.tap(
      find.descendant(of: under('To').first, matching: find.text('Cash')),
    );
    await settle(tester);
    await type(tester, 'amount', '100');
    await type(tester, 'arrived', '5100');
    await tap(tester, 'Save');
    expect((await actions.read.entries().get()).last.toAmount, e('5100'));
  });

  testWidgets('forgiving clears a debt and never turns it around', (
    tester,
  ) async {
    await setUpCash();
    final omar = await actions.people.add('Omar');
    await start(tester, open: 'Add');
    await tap(tester, 'Debt');
    await tap(tester, 'Omar');
    await tap(tester, 'I forgave');
    await type(tester, 'amount', '224');
    expect(find.textContaining('Omar owes you nothing'), findsOneWidget);
    await tap(tester, 'Save');
    expect(await actions.read.entries().get(), isEmpty);

    await tap(tester, 'I gave');
    expect(find.textContaining('owes you 224'), findsNothing);
    expect(find.textContaining('224'), findsWidgets);
    await tap(tester, 'Save');
    await tap(tester, 'Home');
    expect(find.text('owes you'), findsOneWidget);
    await tap(tester, 'Omar');
    await tap(tester, 'Forgive');
    await type(tester, 'amount', '225');
    await tap(tester, 'Save');
    expect(find.textContaining('This is more than the'), findsOneWidget);
    await tester.tap(find.textContaining('All of it'));
    await settle(tester);
    await tap(tester, 'Save');
    expect(find.text('nothing between you'), findsOneWidget);
    expect(personBalances(await actions.read.entries().get())[omar], {
      egp: e('0'),
    });
  });

  testWidgets('Stats shows a month, and a category opens its entries', (
    tester,
  ) async {
    await setUpCash();
    final wallet = (await actions.read.wallets.get()).single.id;
    final food = await actions.categories.add('Food', CategoryType.expense);
    for (final (on, kind, amount, category) in [
      ('2026-01-05', EntryKind.expense, '70', food),
      ('2026-03-02', EntryKind.income, '900', null),
      ('2026-03-03', EntryKind.expense, '30', food),
      ('2026-03-04', EntryKind.expense, '10', null),
    ]) {
      await actions.entries.add([
        EntryInput(
          kind: kind,
          occurredOn: CalendarDate.parse(on),
          amount: e(amount),
          walletId: wallet,
          categoryId: category,
          note: on,
        ),
      ]);
    }
    await start(tester, open: 'Stats');
    // All time, then March.
    expect(find.text('\u2066790\u2069 EGP'), findsOneWidget);
    expect(find.text('\u2066860\u2069 EGP'), findsOneWidget);
    expect(find.text('\u206675.0%\u2069'), findsOneWidget);
    expect(find.text('2026-02'), findsOneWidget);
    await tap(tester, '2026-01');
    expect(find.text('\u2066100.0%\u2069'), findsOneWidget);
    await tap(tester, 'Food');
    expect(
      find.text(
        'Transactions: 1 · Press and hold a transaction to '
        'select several.',
      ),
      findsOneWidget,
    );
    expect(find.text('2026-01-05 · Cash'), findsOneWidget);
    await tap(tester, 'Clear filters');
    expect(find.text('2026-03-04 · Cash'), findsOneWidget);
  });

  testWidgets('Stats looks at any dates, for income too, with subcategories', (
    tester,
  ) async {
    await setUpCash();
    final wallet = (await actions.read.wallets.get()).single.id;
    final food = await actions.categories.add('Food', CategoryType.expense);
    final job = await actions.categories.add('Job', CategoryType.income);
    final bonus = await actions.categories.add(
      'Bonus',
      CategoryType.income,
      parentId: job,
    );
    for (final (on, kind, amount, category) in [
      ('2026-01-05', EntryKind.expense, '70', food),
      ('2026-02-10', EntryKind.expense, '20', food),
      ('2026-03-03', EntryKind.expense, '30', food),
      ('2026-03-04', EntryKind.expense, '10', null),
      ('2026-03-05', EntryKind.income, '800', job),
      ('2026-03-06', EntryKind.income, '200', bonus),
    ]) {
      await actions.entries.add([
        EntryInput(
          kind: kind,
          occurredOn: CalendarDate.parse(on),
          amount: e(amount),
          walletId: wallet,
          categoryId: category,
          note: on,
        ),
      ]);
    }
    await start(tester, open: 'Stats');
    // This month by default: 30 of 40.
    expect(find.text('\u206675.0%\u2069'), findsOneWidget);
    await tap(tester, 'Last month');
    expect(find.text('\u2066100.0%\u2069'), findsOneWidget);
    await tap(tester, 'This year');
    expect(find.text('\u206692.3%\u2069'), findsOneWidget);
    expect(find.text('\u20667.7%\u2069'), findsOneWidget);

    await tap(tester, 'Income');
    expect(find.text('Job'), findsOneWidget);
    expect(find.text('Bonus'), findsNothing);
    await tap(tester, 'Show subcategories');
    expect(find.text('Bonus'), findsOneWidget);
    expect(find.text('Without a subcategory'), findsOneWidget);
    expect(find.text('\u206620.0%\u2069'), findsOneWidget);
    expect(find.text('\u206680.0%\u2069'), findsOneWidget);
    // A subcategory opens its own entries.
    await tap(tester, 'Bonus');
    expect(find.text('2026-03-06 · Cash'), findsOneWidget);
    expect(find.text('2026-03-05 · Cash'), findsNothing);
  });

  testWidgets('History filters offer the categories that fit the type', (
    tester,
  ) async {
    await setUpCash();
    final wallet = (await actions.read.wallets.get()).single.id;
    final food = await actions.categories.add('Food', CategoryType.expense);
    final snacks = await actions.categories.add(
      'Snacks',
      CategoryType.expense,
      parentId: food,
    );
    await actions.categories.add('Salary', CategoryType.income);
    for (final (note, category) in [('bread', food), ('chips', snacks)]) {
      await actions.entries.add([
        EntryInput(
          kind: EntryKind.expense,
          occurredOn: CalendarDate.parse('2026-03-10'),
          amount: e('20'),
          walletId: wallet,
          categoryId: category,
          note: note,
        ),
      ]);
    }
    await start(tester, open: 'History');

    // Income lists only income categories.
    await tap(tester, 'Type: All');
    await tap(tester, 'Income');
    await tap(tester, 'Category: All');
    expect(find.text('Salary'), findsOneWidget);
    expect(find.text('Food'), findsNothing);
    await tester.tapAt(Offset.zero);
    await settle(tester);

    // Expenses list the others, and a chosen category offers its own.
    await tap(tester, 'Type: Income');
    await tap(tester, 'Expense');
    await tap(tester, 'Category: All');
    expect(find.text('Salary'), findsNothing);
    await tap(tester, 'Food');
    await tap(tester, 'Subcategory: All');
    await tap(tester, 'Snacks');
    expect(find.text('chips · Cash'), findsOneWidget);
    expect(find.text('bread · Cash'), findsNothing);

    // A type that has no such category clears it.
    await tap(tester, 'Type: Expense');
    await tap(tester, 'Income');
    expect(find.textContaining('Subcategory'), findsNothing);
    expect(find.textContaining('Category'), findsOneWidget);
  });

  testWidgets('transfer fees are found in History, and not offered to pick', (
    tester,
  ) async {
    await setUpCash();
    final wallet = (await actions.read.wallets.get()).single.id;
    await actions.categories.add('Food', CategoryType.expense);
    await actions.entries.add([
      EntryInput(
        kind: EntryKind.expense,
        occurredOn: CalendarDate.parse('2026-03-10'),
        amount: e('5'),
        walletId: wallet,
        categoryId: BuiltInCategory.transferFees,
        note: 'bank',
      ),
    ]);
    await start(tester, open: 'History');
    await tap(tester, 'Category: All');
    // The entry shows it too.
    expect(find.text('Transfer fees'), findsNWidgets(2));
    await tap(tester, 'Transfer fees');
    expect(find.text('bank · Cash'), findsOneWidget);

    await tap(tester, 'Add');
    await tap(tester, 'Expense');
    expect(find.text('Food'), findsWidgets);
    expect(find.text('Transfer fees'), findsNothing);
  });

  testWidgets('several entries are deleted and brought back together', (
    tester,
  ) async {
    await setUpCash();
    final wallet = (await actions.read.wallets.get()).single.id;
    for (final note in ['one', 'two', 'three']) {
      await actions.entries.add([
        EntryInput(
          kind: EntryKind.expense,
          occurredOn: CalendarDate.parse('2026-03-10'),
          amount: e('20'),
          walletId: wallet,
          note: note,
        ),
      ]);
    }
    await start(tester, open: 'History');
    await tester.longPress(find.text('one · Cash').last);
    await settle(tester);
    await tap(tester, 'two · Cash');
    await tap(tester, 'Delete selected');
    expect((await actions.read.entries().get()).single.note, 'three');
    await tap(tester, 'Undo');
    expect(await actions.read.entries().get(), hasLength(3));
  });

  testWidgets('settings change the look, and a copy brings data back', (
    tester,
  ) async {
    await setUpCash();
    await actions.categories.add('Food', CategoryType.expense);
    await start(tester, open: 'Menu');
    await tap(tester, 'Settings');
    await tap(tester, 'Light');
    await tap(tester, 'Blue');
    final look = tester.element(find.text('Blue')).look;
    expect(look.page, Look.of(ColourTheme.blue, Brightness.light).page);

    await tap(tester, 'Save a copy');
    chosenFile = savedFile;
    await tap(tester, 'Open a copy');
    expect(
      find.text('Everything in this file is already here'),
      findsOneWidget,
    );
    chosenFile = 'something else';
    await tap(tester, 'Open a copy');
    expect(find.textContaining('not a Dwaneeq copy'), findsOneWidget);

    await tap(tester, 'Categories');
    await tap(tester, 'Food');
    await tap(tester, 'Rename');
    await tester.enterText(find.byType(TextFormField).last, 'Meals');
    await tap(tester, 'Save');
    expect(
      (await actions.read.categories.get())
          .singleWhere((category) => !category.isBuiltIn)
          .name,
      'Meals',
    );
  });

  testWidgets('the calculator and the plan use the latest rate', (
    tester,
  ) async {
    await setUpCash();
    await addPayPal();
    online = {'2026-03-15': '50'};
    await start(tester, open: 'Menu');
    await tap(tester, 'Currency calculator');
    await type(tester, 'calculatorAmount', '20');
    expect(find.text('\u20661,000\u2069 EGP'), findsOneWidget);
    await tester.tap(find.byTooltip('Swap'));
    await settle(tester);
    expect(find.text('\u20660.40\u2069 \$'), findsOneWidget);

    await tap(tester, 'Menu');
    await tap(tester, 'Free to spend');
    await type(tester, 'price', '300');
    expect(find.text('\u2066700\u2069 EGP'), findsOneWidget);
  });

  testWidgets('correcting a balance shows what will be saved', (tester) async {
    await setUpCash();
    await start(tester);
    await tap(tester, 'Home');
    await tap(tester, 'Cash');
    await tap(tester, 'Correct balance');
    await type(tester, 'realBalance', '950');
    expect(
      find.textContaining('will be saved as unrecorded spending'),
      findsOneWidget,
    );
    await tap(tester, 'Save');
    expect(
      (await actions.read.entries().get()).single.kind,
      EntryKind.adjustDown,
    );
  });

  Future<String> addBill({
    String start = '2026-03-10',
    AmountMode mode = AmountMode.average,
    bool autoSave = false,
  }) async => actions.schedules.add(
    ScheduleInput(
      name: 'Internet',
      kind: EntryKind.expense,
      amount: e('300'),
      startOn: CalendarDate.parse(start),
      unit: RepeatUnit.month,
      amountMode: mode,
      autoSave: autoSave,
      walletId: (await actions.read.wallets.get()).single.id,
    ),
  );

  testWidgets('a bill is added, and its money is kept for it', (tester) async {
    await setUpCash();
    await start(tester, open: 'Home');
    await tap(tester, 'Menu');
    await tap(tester, 'Free to spend');
    await tap(tester, 'Repeating');
    await tap(tester, 'New repeating item');
    await tap(tester, 'Save');
    expect(find.text('Enter an amount above zero'), findsOneWidget);
    await type(tester, 'scheduleName', 'Internet');
    await type(tester, 'scheduleAmount', '300');
    await tap(tester, 'Save');
    final schedule = (await actions.read.schedules.get()).single;
    expect(schedule.amount, e('300'));
    expect(schedule.startOn, CalendarDate.parse('2026-03-15'));
    expect(find.text('Waiting for you'), findsOneWidget);

    await tester.pageBack();
    await settle(tester);
    expect(find.text('Bills left this month'), findsOneWidget);
    expect(find.textContaining('700'), findsWidgets);
  });

  testWidgets('a bill is confirmed with its real amount, and undone', (
    tester,
  ) async {
    await setUpCash();
    await addBill();
    await start(tester);
    await tap(tester, 'Confirm');
    expect(find.text('Fee'), findsNothing);
    await type(tester, 'amount', '320');
    await tap(tester, 'Confirm');

    final entry = (await actions.read.entries().get()).single;
    expect(entry.amount, e('320'));
    expect(entry.occurredOn, CalendarDate.parse('2026-03-10'));
    expect(find.text('Waiting for you'), findsNothing);
    await tap(tester, 'Undo');
    expect(await actions.read.entries().get(), isEmpty);
    expect(find.text('Waiting for you'), findsOneWidget);
  });

  testWidgets('a bill is skipped or postponed, and both can be undone', (
    tester,
  ) async {
    await setUpCash();
    await addBill();
    await start(tester);
    await tap(tester, 'Skip');
    expect(find.text('Waiting for you'), findsNothing);
    await tap(tester, 'Undo');
    expect(find.text('Waiting for you'), findsOneWidget);

    await tap(tester, 'Postpone');
    await tap(tester, 'OK');
    final event = (await actions.read.scheduleEvents.get()).single;
    expect(event.postponedTo, CalendarDate.parse('2026-03-16'));
    expect(find.text('Waiting for you'), findsNothing);
    await tap(tester, 'Undo');
    expect(find.text('Waiting for you'), findsOneWidget);
  });

  testWidgets('an automatic bill is saved when the app opens', (tester) async {
    await setUpCash();
    await addBill(mode: AmountMode.fixed, autoSave: true);
    await start(tester);
    expect(find.text('Saved automatically: Internet'), findsOneWidget);
    expect((await actions.read.entries().get()).single.amount, e('300'));
    expect(find.text('Waiting for you'), findsNothing);
  });

  testWidgets('notes are read, checked and saved together', (tester) async {
    await setUpCash();
    await actions.categories.add('Coffee', CategoryType.expense);
    await start(tester, open: 'Add');
    await tap(tester, 'Notes');
    await type(tester, 'notes', '''
12/3
20 coffee
100 income gift
13/3
10 pens (3)
30 bread
5 bread''');
    await tap(tester, 'Review');
    expect(find.text('Friday 13 March'), findsOneWidget);

    await tap(tester, 'Save all (5)');
    expect(await actions.read.entries().get(), isEmpty);
    expect(find.text('Check the 1 marked lines first'), findsOneWidget);
    await tap(tester, 'It is right');

    // A category that is chosen once is used for the same words.
    await tester.tap(find.text('bread · Cash').first);
    await settle(tester);
    await tapNewUnder(tester, 'Category');
    await create(tester, 'Food');
    await tap(tester, 'Done');
    expect(find.text('Food'), findsNWidgets(2));

    await tap(tester, 'Save all (5)');
    final entries = await actions.read.entries().get();
    expect(
      [for (final entry in entries) '${entry.occurredOn.day} ${entry.amount}'],
      [
        '12 ${e('20')}',
        '12 ${e('100')}',
        '13 ${e('10')}',
        '13 ${e('30')}',
        '13 ${e('5')}',
      ],
    );
    expect(entries.first.rawText, '20 coffee');
    expect(entries.first.categoryId, isNotNull);
    expect(entries[1].kind, EntryKind.income);
    expect(await actions.drafts.read('notes'), isEmpty);

    await tap(tester, 'Undo');
    expect(await actions.read.entries().get(), isEmpty);
  });

  testWidgets('what is typed is kept, and old notes change no wallet', (
    tester,
  ) async {
    await setUpCash();
    await start(tester, open: 'Add');
    await tap(tester, 'Notes');
    await type(tester, 'notes', '12/3\n20 coffee');
    await tester.pumpWidget(const SizedBox());
    await start(tester, open: 'Add');
    await tap(tester, 'Notes');
    expect(find.text('12/3\n20 coffee'), findsOneWidget);

    await tap(tester, 'Old notes');
    await tap(tester, 'Review');
    await tap(tester, 'Save all (1)');
    final entry = (await actions.read.entries().get()).single;
    expect(entry.walletId, isNull);
    expect(entry.isReportOnly, isTrue);
    final wallets = await actions.read.wallets.get();
    expect(walletBalances(wallets, [entry]).values.single, e('1000'));
  });

  testWidgets('a wrong letter is corrected only if the user agrees', (
    tester,
  ) async {
    await setUpCash();
    await actions.categories.add('Transport', CategoryType.expense);
    await start(tester, open: 'Add');
    await tap(tester, 'Notes');
    await type(tester, 'notes', '76 transprot');
    await tap(tester, 'Review');
    expect(find.text('Transport'), findsNothing);
    await tap(tester, 'Did you mean “Transport”?');
    expect(find.text('Transport'), findsOneWidget);
  });

  testWidgets('after midnight the day is asked once', (tester) async {
    now = DateTime(2026, 3, 16, 1);
    await setUpCash();
    await start(tester, open: 'Add');
    await tester.tap(find.text('Yesterday').first);
    await settle(tester);
    expect(find.textContaining('after midnight'), findsNothing);
    for (final amount in ['20', '30']) {
      await type(tester, 'amount', amount);
      await tap(tester, 'Save');
    }
    final entries = await actions.read.entries().get();
    expect(entries.map((entry) => '${entry.occurredOn}').toSet(), {
      '2026-03-15',
    });
  });

  testWidgets('the reminder is planned again when something changes', (
    tester,
  ) async {
    await setUpCash();
    final walletId = (await actions.read.wallets.get()).single.id;
    final category = await actions.categories.add(
      'Transport',
      CategoryType.expense,
    );
    EntryInput trip(String on) => EntryInput(
      kind: EntryKind.expense,
      occurredOn: CalendarDate.parse(on),
      amount: e('76'),
      walletId: walletId,
      categoryId: category,
    );
    // The same weekday, three weeks in a row.
    for (final on in ['2026-02-22', '2026-03-01', '2026-03-08']) {
      await actions.entries.add([trip(on)]);
    }
    await start(tester, open: 'Menu');
    await tap(tester, 'Settings');
    expect(phone.planned, isEmpty);

    phone.isAllowed = false;
    await tap(tester, 'Remind me to log');
    expect((await actions.read.profile.get())!.reminderTime, isNull);

    phone.isAllowed = true;
    await tap(tester, 'Remind me to log');
    expect(phone.planned, hasLength(14));
    expect(phone.planned.first.at, DateTime(2026, 3, 15, 22));
    expect(
      phone.planned.first.text,
      'Nothing is logged today yet\n'
      'Usual today and not logged: Transport',
    );

    await actions.entries.add([trip('2026-03-15')]);
    await settle(tester);
    expect(phone.planned.first.text, 'Logged today: 1');
    expect(phone.planned.first.text, isNot(contains('76')));

    await tap(tester, 'Remind me to log');
    expect(phone.planned, isEmpty);
  });

  Future<void> logTimes(
    String note,
    List<String> days, {
    String amount = '9',
  }) async {
    final wallet = (await actions.read.wallets.get()).first.id;
    for (final on in days) {
      await actions.entries.add([
        EntryInput(
          kind: EntryKind.expense,
          occurredOn: CalendarDate.parse(on),
          amount: e(amount),
          walletId: wallet,
          note: note,
        ),
      ]);
    }
  }

  testWidgets('a shortcut is offered, used once and changed', (tester) async {
    await setUpCash();
    await logTimes('coffee', ['2026-03-10', '2026-03-11', '2026-03-12']);
    await start(tester, open: 'Add');
    await tap(tester, 'Add a shortcut');
    final button = find.textContaining('coffee  ');
    await tester.tap(button);
    await settle(tester);
    expect(await actions.read.entries().get(), hasLength(4));
    await tap(tester, 'Undo');
    expect(await actions.read.entries().get(), hasLength(3));

    await tester.longPress(button);
    await settle(tester);
    await tap(tester, 'Save with another amount');
    await type(tester, 'askedAmount', '12');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Save'),
      ),
    );
    await settle(tester);
    expect((await actions.read.entries().get()).last.amount, e('12'));
    expect((await actions.read.shortcuts.get()).single.amount, e('9'));
  });

  testWidgets('many entries get a category at once, with undo', (tester) async {
    await setUpCash();
    await actions.categories.add('Drinks', CategoryType.expense);
    await logTimes('coffee', ['2026-03-10', '2026-03-11']);
    await start(tester, open: 'History');
    await tester.longPress(find.textContaining('coffee').first);
    await settle(tester);
    await tester.tap(find.textContaining('coffee').last);
    await settle(tester);
    await tap(tester, 'Change');
    await tap(tester, 'Drinks');
    await tap(tester, 'Apply');
    Future<Set<String?>> categories() async => {
      for (final entry in await actions.read.entries().get()) entry.categoryId,
    };
    expect(await categories(), isNot(contains(null)));
    await tap(tester, 'Undo');
    expect(await categories(), {null});
  });

  testWidgets('a tap on the home-screen widget saves the shortcut', (
    tester,
  ) async {
    await setUpCash();
    await logTimes('coffee', ['2026-03-10']);
    final id = await actions.shortcuts.addFrom(
      (await actions.read.entries().get()).single,
    );
    await start(tester);
    expect(widget.shown.single.id, id);
    expect(widget.shown.single.label, 'coffee\n9');
    widget
      ..tapped = id
      ..onTapped!();
    await settle(tester);
    expect(await actions.read.entries().get(), hasLength(2));
    await tap(tester, 'Undo');
    expect(await actions.read.entries().get(), hasLength(1));
  });

  testWidgets('a newer version is shown on Home', (tester) async {
    await setUpCash();
    newRelease = '{"tag_name":"v99.0.0"}';
    await start(tester);
    expect(find.text('Download version 99.0.0'), findsOneWidget);
  });

  testWidgets('on Windows the update is installed after asking', (
    tester,
  ) async {
    await setUpCash();
    const site =
        'https://github.com/zashraf-io/Dwaneeq-app/releases/download/v99.0.0';
    const app = 'the new app';
    online = {
      '$site/Dwaneeq-99.0.0-setup.exe': app,
      '$site/SHA256SUMS':
          '${sha256.convert(utf8.encode(app))}  Dwaneeq-99.0.0-setup.exe\n',
    };
    newRelease = jsonEncode({
      'tag_name': 'v99.0.0',
      'assets': [
        for (final (name, size) in [
          ('Dwaneeq-99.0.0-setup.exe', app.length),
          ('SHA256SUMS', 100),
        ])
          {'name': name, 'browser_download_url': '$site/$name', 'size': size},
      ],
    });
    final windows = installer = _Installer();
    await start(tester);
    await tap(tester, 'Update to version 99.0.0');
    expect(find.text('Update to version 99.0.0?'), findsOneWidget);
    await tap(tester, 'Cancel');
    expect(windows.installed, isNull);

    await tap(tester, 'Update to version 99.0.0');
    await tester.tap(find.text('Update now'));
    // The download writes a real file, which takes real time.
    for (var i = 0; i < 200 && !windows.done.isCompleted; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(windows.installed, app);
  });

  testWidgets('the fingerprint lock covers the app after a minute away', (
    tester,
  ) async {
    await setUpCash();
    final lock = deviceLock = _DeviceLock();
    await start(tester, open: 'Menu');
    await tap(tester, 'Settings');

    // Turning it on needs the fingerprint too.
    lock.passes = false;
    await tap(tester, 'Lock with fingerprint');
    expect(lock.asked, 1);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile).last).value,
      isFalse,
    );
    lock.passes = true;
    await tap(tester, 'Lock with fingerprint');
    expect(lock.asked, 2);
    expect(find.text('Dwaneeq is locked'), findsNothing);

    Future<void> away(Duration time) async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      now = now.add(time);
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await settle(tester);
    }

    // A short trip, such as choosing a file, does not lock it.
    await away(const Duration(seconds: 20));
    expect(lock.asked, 2);
    expect(find.text('Dwaneeq is locked'), findsNothing);

    lock.passes = false;
    await away(const Duration(minutes: 2));
    expect(lock.asked, 3);
    expect(find.text('Dwaneeq is locked'), findsOneWidget);
    expect(find.text('Lock with fingerprint'), findsNothing);

    lock.passes = true;
    await tap(tester, 'Unlock');
    expect(lock.asked, 4);
    expect(find.text('Dwaneeq is locked'), findsNothing);
    expect(find.text('Lock with fingerprint'), findsOneWidget);
  });

  testWidgets('a wish is kept and compared with the free money', (
    tester,
  ) async {
    await setUpCash();
    await start(tester, open: 'Menu');
    await tap(tester, 'Free to spend');
    await type(tester, 'price', '1200');
    await tap(tester, 'Add to what I want');
    await create(tester, 'Shoes');
    expect(find.textContaining('200'), findsWidgets);
    expect(find.textContaining('missing'), findsOneWidget);
    await tap(tester, 'Shoes');
    await tap(tester, 'I bought it');
    expect(find.text('Shoes'), findsNothing);
  });

  testWidgets('a monthly item becomes a schedule and is in the calendar', (
    tester,
  ) async {
    await setUpCash();
    await logTimes('Internet', ['2026-01-20', '2026-02-20'], amount: '300');
    await logTimes('Internet', ['2025-12-20'], amount: '300');
    await start(tester, open: 'Menu');
    await tap(tester, 'Free to spend');
    await tap(tester, 'Repeating');
    await tester.tap(find.widgetWithText(TextButton, 'Add').first);
    await settle(tester);
    await tap(tester, 'Save');
    final schedule = (await actions.read.schedules.get()).single;
    expect(schedule.startOn, CalendarDate.parse('2026-03-20'));
    await tap(tester, '20');
    expect(find.textContaining('Nothing is planned'), findsNothing);
  });

  testWidgets('the table file has every entry and no formulas', (tester) async {
    await setUpCash();
    await logTimes('=1+1, "x"', ['2026-03-10']);
    await start(tester, open: 'Menu');
    await tap(tester, 'Settings');
    await tester.drag(find.byType(ListView).last, const Offset(0, -1500));
    await settle(tester);
    await tap(tester, 'Save as a table (CSV)');
    expect(savedFile, startsWith('﻿Date,'));
    expect(savedFile, contains('2026-03-10,Expense,9.00,EGP,9.00,'));
    expect(savedFile, contains('"\'=1+1, ""x"""'));
  });

  testWidgets('Arabic runs from right to left and searches all spellings', (
    tester,
  ) async {
    await setUpCash(language: 'ar');
    for (final note in ['قهوة', 'عيش']) {
      await actions.entries.add([
        EntryInput(
          kind: EntryKind.expense,
          occurredOn: CalendarDate.parse('2026-03-10'),
          amount: e('20'),
          walletId: (await actions.read.wallets.get()).single.id,
          note: note,
        ),
      ]);
    }
    await start(tester);
    expect(
      Directionality.of(tester.element(find.text('السجل'))),
      TextDirection.rtl,
    );
    await tap(tester, 'السجل');
    expect(find.text('الثلاثاء 10 مارس'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('search')), 'قهوه');
    await settle(tester);
    expect(find.text('قهوة · Cash'), findsOneWidget);
    expect(find.text('عيش · Cash'), findsNothing);
  });
}

final class _Phone implements Notifications {
  bool isAllowed = true;
  List<Reminder> planned = const [];

  @override
  Future<bool> ask() async => isAllowed;

  @override
  Future<void> replace(List<Reminder> reminders) async => planned = reminders;
}

class _Widget implements HomeWidget {
  List<({String id, String label})> shown = const [];
  String? tapped;

  @override
  void Function()? onTapped;

  @override
  Future<String?> takeTapped() async {
    final result = tapped;
    tapped = null;
    return result;
  }

  @override
  Future<void> show(List<({String id, String label})> shortcuts) async =>
      shown = shortcuts;
}

class _Installer implements UpdateInstaller {
  String? installed;
  final done = Completer<void>();

  @override
  String get fileEnding => '-setup.exe';

  @override
  bool get asksFirst => true;

  @override
  Future<InstallStart> install(File file) async {
    installed = file.readAsStringSync();
    done.complete();
    return InstallStart.started;
  }
}

class _DeviceLock implements DeviceLock {
  var passes = true;
  var asked = 0;

  @override
  Future<bool> canUse() async => true;

  @override
  Future<bool> unlock(String reason) async {
    asked++;
    return passes;
  }
}
