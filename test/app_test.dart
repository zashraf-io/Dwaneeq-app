import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:dwaneeq/app.dart';
import 'package:dwaneeq/data/ledger.dart';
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

  setUp(() {
    now = DateTime(2026, 3, 15, 20);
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

  Future<void> start(WidgetTester tester, {String language = 'en'}) async {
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
        ],
        child: const DwaneeqApp(),
      ),
    );
    await tester.pumpAndSettle();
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
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pumpAndSettle();
  }

  Future<void> create(WidgetTester tester, String name) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      name,
    );
    await tester.pumpAndSettle();
    await tap(tester, 'Create');
  }

  Finder under(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(Column));

  Future<void> tapNewUnder(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: under(label).first,
        matching: find.byType(ActionChip),
      ),
    );
    await tester.pumpAndSettle();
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
    await start(tester);
    await tap(tester, 'Save');
    expect(find.text('Enter an amount above zero'), findsOneWidget);
    expect(await actions.read.entries().get(), isEmpty);
  });

  testWidgets('a shared purchase is part spending and part debt', (
    tester,
  ) async {
    await setUpCash();
    await actions.people.add('Omar');
    await start(tester);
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
    expect(find.textContaining('200'), findsOneWidget);
  });

  testWidgets('an entry can be changed, deleted and brought back', (
    tester,
  ) async {
    await setUpCash();
    await start(tester);
    await type(tester, 'amount', '20');
    await type(tester, 'note', 'tea');
    await tap(tester, 'Save');
    await tap(tester, 'tea · Cash');
    await type(tester, 'amount', '25');
    await tap(tester, 'Save');
    expect((await actions.read.entries().get()).single.amount, e('25'));

    await tap(tester, 'tea · Cash');
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(await actions.read.entries().get(), isEmpty);
    await tap(tester, 'Undo');
    expect((await actions.read.entries().get()).single.amount, e('25'));
  });

  testWidgets('the same purchase twice is asked about', (tester) async {
    await setUpCash();
    await start(tester);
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

  testWidgets('dollars ask for their rate, and converting for both amounts', (
    tester,
  ) async {
    await setUpCash();
    await actions.wallets.add(
      WalletInput(
        name: 'PayPal',
        type: WalletType.online,
        opening: const Money.zero(usd),
        openingDate: CalendarDate.parse('2026-01-01'),
      ),
    );
    await start(tester);
    await tap(tester, 'Income');
    await tap(tester, 'PayPal');
    await type(tester, 'amount', '100');
    await tap(tester, 'Save');
    expect(find.text('Enter the exchange rate'), findsOneWidget);
    await type(tester, 'rate', '50');
    await tap(tester, 'Save');
    expect((await actions.read.entries().get()).single.base, e('5000'));

    await tap(tester, 'Transfer');
    final wallets = under('From').first;
    await tester.tap(
      find.descendant(of: wallets, matching: find.text('PayPal')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: under('To').first, matching: find.text('Cash')),
    );
    await tester.pumpAndSettle();
    await type(tester, 'amount', '100');
    await type(tester, 'arrived', '5100');
    await tap(tester, 'Save');
    expect((await actions.read.entries().get()).last.toAmount, e('5100'));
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
      Directionality.of(tester.element(find.byType(NavigationBar))),
      TextDirection.rtl,
    );
    await tap(tester, 'السجل');
    expect(find.text('الثلاثاء 10 مارس'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'قهوه');
    await tester.pumpAndSettle();
    expect(find.text('قهوة · Cash'), findsOneWidget);
    expect(find.text('عيش · Cash'), findsNothing);
  });
}
