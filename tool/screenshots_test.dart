// Renders the screenshots in docs/screenshots from made-up demo data, on
// Windows, where the Segoe UI font has both Latin and Arabic letters:
//   flutter test tool/screenshots_test.dart --update-goldens
// It is not in test/, so it does not run with the other tests.
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:dwaneeq/app.dart';
import 'package:dwaneeq/data/appearance.dart';
import 'package:dwaneeq/data/ledger.dart';
import 'package:dwaneeq/data/rates.dart';
import 'package:dwaneeq/data/section.dart';
import 'package:dwaneeq/data/update.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart' hide Actions;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const egp = Currency.egp;
const usd = Currency.usd;
Money e(String amount) => Money.parse(amount, egp);
Money d(String amount) => Money.parse(amount, usd);
final today = CalendarDate.parse('2026-11-24');
final now = DateTime(2026, 11, 24, 19, 30);

/// Market rates per US dollar, the same on every day.
const perUsd = {
  'EGP': '50.5',
  'SAR': '3.75',
  'AED': '3.6725',
  'EUR': '0.92',
  'GBP': '0.78',
  'KWD': '0.307',
};

List<MarketRate> ratesOn(CalendarDate day) => [
  for (final MapEntry(:key, :value) in perUsd.entries)
    MarketRate(day, Currency.of(key), Rate.parse(value)),
];

/// The theme asks for Roboto, so Segoe UI is loaded under that name.
Future<void> loadFonts() async {
  Future<ByteData> read(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());
  final text = FontLoader('Roboto');
  for (final name in ['segoeui', 'seguisb', 'segoeuib', 'segoeuil']) {
    text.addFont(read('C:/Windows/Fonts/$name.ttf'));
  }
  await text.load();
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['USERPROFILE']}/flutter';
  await (FontLoader('MaterialIcons')..addFont(
        read(
          '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
        ),
      ))
      .load();
}

/// A believable two months of an invented person, named in [language].
Future<void> fillDemo(Actions actions, String language) async {
  String n(String en, String ar) => language == 'ar' ? ar : en;
  for (var day = today.addDays(-70); day <= today; day = day.addDays(1)) {
    await actions.rates.save(ratesOn(day));
  }
  final start = today.addDays(-70);
  await actions.profile.setUp(
    baseCurrency: egp,
    language: language,
    wallets: [
      WalletInput(
        name: n('Cash', 'كاش'),
        type: WalletType.cash,
        opening: e('1200'),
        openingDate: start,
      ),
      WalletInput(
        name: n('Bank card', 'بطاقة البنك'),
        type: WalletType.card,
        opening: e('14200'),
        openingDate: start,
      ),
      WalletInput(
        name: n('Dollars', 'دولارات'),
        type: WalletType.online,
        opening: d('240'),
        openingDate: start,
        openingRate: Rate.parse('50.5'),
      ),
    ],
  );
  final wallets = await actions.read.wallets.get();
  final cash = wallets[0].id, card = wallets[1].id, dollars = wallets[2].id;

  final cats = actions.categories;
  final food = await cats.add(n('Food', 'طعام'), CategoryType.expense);
  final coffee = await cats.add(
    n('Coffee', 'قهوة'),
    CategoryType.expense,
    parentId: food,
  );
  final groceries = await cats.add(
    n('Groceries', 'بقالة'),
    CategoryType.expense,
    parentId: food,
  );
  final transport = await cats.add(
    n('Transport', 'مواصلات'),
    CategoryType.expense,
  );
  final bills = await cats.add(n('Bills', 'فواتير'), CategoryType.expense);
  final health = await cats.add(n('Health', 'صحة'), CategoryType.expense);
  final fun = await cats.add(n('Going out', 'خروجات'), CategoryType.expense);
  final salary = await cats.add(n('Salary', 'مرتب'), CategoryType.income);
  final freelance = await cats.add(
    n('Freelance', 'عمل حر'),
    CategoryType.income,
  );
  final omar = await actions.people.add(n('Omar', 'عمر'));

  // Each entry on its own: a list given to add() is one grouped entry.
  Future<void> add(
    int daysAgo,
    EntryKind kind,
    Money amount,
    String walletId, {
    String? category,
    String? person,
    String? toWallet,
    String note = '',
    Rate? rate,
  }) => actions.entries.add([
    EntryInput(
      kind: kind,
      occurredOn: today.addDays(-daysAgo),
      amount: amount,
      walletId: walletId,
      toWalletId: toWallet,
      toAmount: toWallet == null ? null : amount,
      categoryId: category,
      personId: person,
      note: note,
      rate: rate,
    ),
  ]);

  for (var day = 53; day >= 0; day--) {
    if (day % 14 == 0) {
      await add(day, EntryKind.transfer, e('2000'), card, toWallet: cash);
    }
    if (day % 7 != 5) {
      await add(
        day,
        EntryKind.expense,
        e('35'),
        cash,
        category: coffee,
        note: n('Coffee', 'قهوة'),
      );
    }
    if (day % 7 < 5) {
      await add(
        day,
        EntryKind.expense,
        e('${40 + day % 3 * 10}'),
        cash,
        category: transport,
        note: n('Metro', 'مترو'),
      );
    }
    if (day % 4 == 1) {
      await add(
        day,
        EntryKind.expense,
        e('${380 + day * 7 % 260}'),
        card,
        category: groceries,
      );
    }
  }
  for (final day in [53, 23]) {
    await add(day, EntryKind.income, e('22000'), card, category: salary);
    await add(
      day - 1,
      EntryKind.expense,
      e('950'),
      card,
      category: bills,
      note: n('Internet and phone', 'إنترنت وموبايل'),
    );
    await add(
      day - 2,
      EntryKind.expense,
      e('6500'),
      card,
      category: bills,
      note: n('Rent', 'إيجار'),
    );
  }
  await add(
    40,
    EntryKind.income,
    d('300'),
    dollars,
    category: freelance,
    note: n('Logo design', 'تصميم شعار'),
    rate: Rate.parse('50.5'),
  );
  await add(
    9,
    EntryKind.income,
    d('180'),
    dollars,
    category: freelance,
    note: n('Website fixes', 'تعديلات موقع'),
    rate: Rate.parse('50.5'),
  );
  await add(
    33,
    EntryKind.expense,
    e('640'),
    card,
    category: health,
    note: n('Dentist', 'دكتور أسنان'),
  );
  await add(
    18,
    EntryKind.expense,
    e('420'),
    card,
    category: fun,
    note: n('Cinema and dinner', 'سينما وعشاء'),
  );
  await add(6, EntryKind.expense, e('310'), cash, category: fun);
  await add(
    12,
    EntryKind.given,
    e('500'),
    cash,
    person: omar,
    note: n('Until payday', 'لحد القبض'),
  );
  await add(3, EntryKind.received, e('200'), cash, person: omar);

  final entries = await actions.read.entries().get();
  for (final category in [coffee, transport]) {
    await actions.shortcuts.addFrom(
      entries.firstWhere((x) => x.categoryId == category),
    );
  }

  await actions.schedules.add(
    ScheduleInput(
      name: n('Rent', 'إيجار'),
      kind: EntryKind.expense,
      amount: e('6500'),
      startOn: CalendarDate.parse('2026-12-01'),
      unit: RepeatUnit.month,
      walletId: card,
      categoryId: bills,
      amountMode: AmountMode.fixed,
    ),
  );
  await actions.schedules.add(
    ScheduleInput(
      name: n('Gym', 'الجيم'),
      kind: EntryKind.expense,
      amount: e('800'),
      startOn: today,
      unit: RepeatUnit.month,
      walletId: card,
      categoryId: health,
      amountMode: AmountMode.fixed,
    ),
  );
  await actions.wishes.add(n('Headphones', 'سماعات'), e('3200'));
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late LocalDatabase database;
  late Actions actions;

  setUpAll(loadFonts);
  setUp(() {
    database = LocalDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    actions = Actions(database, now: () => now);
  });
  tearDown(() => database.close());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
  }

  Future<ProviderContainer> start(
    WidgetTester tester, {
    required Size size,
    double ratio = 2.5,
    String language = 'en',
    bool writesNotes = false,
  }) async {
    await tester.runAsync(() => fillDemo(actions, language));
    // Real shadows, as on a device. Put back after the picture.
    debugDisableShadows = false;
    tester.view
      ..physicalSize = size * ratio
      ..devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [Locale(language)];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      RepaintBoundary(
        child: ProviderScope(
          overrides: [
            actionsProvider.overrideWithValue(actions),
            clockProvider.overrideWithValue(() => now),
            rateSourceProvider.overrideWithValue((day) async => ratesOn(day)),
            releaseSourceProvider.overrideWithValue(() async => null),
          ],
          child: const DwaneeqApp(),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DwaneeqApp)),
    );
    container
        .read(appearanceProvider.notifier)
        .choose(writesNotes: writesNotes);
    await settle(tester);
    return container;
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    await settle(tester);
    // Pictures load outside the test's clock.
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
    });
    await settle(tester);
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('../docs/screenshots/$name.png'),
    );
    debugDisableShadows = true;
  }

  const phone = Size(400, 860);
  const desktop = Size(1280, 800);

  for (final (name, section) in [
    ('home', Section.home),
    ('add', Section.add),
    ('history', Section.history),
    ('free-to-spend', Section.plan),
    ('stats', Section.stats),
    ('settings', Section.settings),
    ('calculator', Section.calculator),
  ]) {
    testWidgets('phone: $name', (tester) async {
      final app = await start(tester, size: phone);
      app.read(sectionProvider.notifier).open(section);
      await shoot(tester, 'phone-$name');
    });
  }

  testWidgets('phone: home in Arabic', (tester) async {
    await start(tester, size: phone, language: 'ar');
    await shoot(tester, 'phone-home-ar');
  });

  testWidgets('phone: notes', (tester) async {
    final app = await start(tester, size: phone, writesNotes: true);
    app.read(sectionProvider.notifier).open(Section.add);
    await settle(tester);
    await tester.enterText(
      find.byKey(const Key('notes')),
      '23/11\n60 transport\n520 groceries\n310 going out\n150 health',
    );
    await settle(tester);
    await tester.ensureVisible(find.text('Review').last);
    await settle(tester);
    await tester.tap(find.text('Review').last);
    await shoot(tester, 'phone-notes');
  });

  for (final (name, section) in [
    ('home', Section.home),
    ('history', Section.history),
    ('stats', Section.stats),
  ]) {
    testWidgets('desktop: $name', (tester) async {
      final app = await start(tester, size: desktop, ratio: 1.5);
      app.read(sectionProvider.notifier).open(section);
      await shoot(tester, 'desktop-$name');
    });
  }
}
