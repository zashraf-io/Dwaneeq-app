import 'package:drift/native.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late LocalDatabase database;
  late Actions actions;
  late String cash;
  var now = DateTime(2026, 3, 15, 20);
  final today = day('2026-03-15');

  setUp(() async {
    now = DateTime(2026, 3, 15, 20);
    database = LocalDatabase(NativeDatabase.memory());
    actions = Actions(
      database,
      now: () => now = now.add(const Duration(milliseconds: 1)),
    );
    cash = await startWithCash(actions);
  });
  tearDown(() => database.close());

  Future<Entry> log(
    String amount,
    String note, {
    String on = '2026-03-14',
    EntryKind kind = EntryKind.expense,
    String? category,
    String? person,
  }) async => (await actions.entries.add([
    EntryInput(
      kind: kind,
      occurredOn: day(on),
      amount: e(amount),
      walletId: cash,
      categoryId: category,
      personId: person,
      note: note,
    ),
  ])).single;

  Future<List<Entry>> all() => actions.read.entries().get();

  test('an item logged 3 times in 30 days is offered as a shortcut', () async {
    await log('7', 'قهوة', on: '2026-01-01');
    await log('8', 'قهوة', on: '2026-03-01');
    await log('8', 'قهوه', on: '2026-03-05');
    expect(suggestShortcut(await all(), const [], today: today), isNull);
    final last = await log('9', 'قهوة');
    final offered = suggestShortcut(await all(), const [], today: today)!;
    expect(offered.id, last.id);

    await actions.shortcuts.decline(offered);
    expect(
      suggestShortcut(
        await all(),
        const [],
        today: today,
        declined: await actions.shortcuts.declined(),
      ),
      isNull,
    );

    await actions.shortcuts.addFrom(offered);
    final shortcuts = await actions.read.shortcuts.get();
    expect(shortcuts.single.amount, e('9'));
    expect(suggestShortcut(await all(), shortcuts, today: today), isNull);
  });

  test('a shortcut saves today, with its own or another amount', () async {
    final food = await actions.categories.add('Food', CategoryType.expense);
    final id = await actions.shortcuts.addFrom(
      await log('9', 'coffee', category: food),
    );
    final saved = await actions.shortcuts.use(id);
    expect(saved.occurredOn, today);
    expect(saved.amount, e('9'));
    expect(saved.categoryId, food);
    expect(saved.note, 'coffee');
    expect((await actions.shortcuts.use(id, amount: e('12'))).amount, e('12'));
    await actions.shortcuts.setAmount(id, e('10'));
    expect((await actions.shortcuts.use(id)).amount, e('10'));
    await actions.shortcuts.delete(id);
    expect(await actions.read.shortcuts.get(), isEmpty);
  });

  test('pinned shortcuts are first, then what is usual at this time', () async {
    final tea = await actions.shortcuts.addFrom(await log('5', 'tea'));
    await actions.shortcuts.addFrom(await log('6', 'bus'));
    final pen = await actions.shortcuts.addFrom(await log('7', 'pen'));
    await log('6', 'bus', on: '2026-03-08');
    await actions.shortcuts.pin(pen, isPinned: true);
    final ordered = orderShortcuts(
      await actions.read.shortcuts.get(),
      await all(),
      now: now,
    );
    expect(ordered.map((each) => each.label), ['pen', 'bus', 'tea']);
    expect(ordered.last.id, tea);
  });

  test('a monthly item is offered as a schedule', () async {
    for (final on in ['2026-01-04', '2026-02-05']) {
      await log('300', 'internet', on: on);
      await log('40', 'book', on: on);
    }
    expect(suggestSchedules(await all(), const [], today: today), isEmpty);
    await log('320', 'internet', on: '2026-03-03');
    // Not on about the same day.
    await log('40', 'book', on: '2026-03-14');
    final offered = suggestSchedules(await all(), const [], today: today);
    expect(offered.map((entry) => entry.note), ['internet']);
    await log('20', 'internet', on: '2026-03-10');
    expect(suggestSchedules(await all(), const [], today: today), isEmpty);
  });

  test('wishes are added, done and deleted', () async {
    final id = await actions.wishes.add(' Shoes ', e('900'));
    expect((await actions.read.wishes.get()).single.name, 'Shoes');
    await actions.wishes.setDone(id, isDone: true);
    expect((await actions.read.wishes.get()).single.isDone, isTrue);
    await actions.wishes.delete(id);
    expect(await actions.read.wishes.get(), isEmpty);
    await actions.wishes.restore(id);
    expect(await actions.read.wishes.get(), hasLength(1));
  });

  test(
    'many entries get a category, a person or a wallet, with undo',
    () async {
      final food = await actions.categories.add('Food', CategoryType.expense);
      final ali = await actions.people.add('Ali');
      final card = await actions.wallets.add(
        WalletInput(
          name: 'Card',
          type: WalletType.card,
          opening: e('0'),
          openingDate: day('2026-01-01'),
        ),
      );
      final dollars = await actions.wallets.add(
        WalletInput(
          name: 'PayPal',
          type: WalletType.online,
          opening: const Money.zero(usd),
          openingDate: day('2026-01-01'),
        ),
      );
      final lunch = await log('50', 'lunch');
      final wage = await log('900', 'wage', kind: EntryKind.income);
      final ids = [lunch.id, wage.id];

      final before = await actions.entries.reassign(
        ids,
        categoryId: food,
        personId: ali,
        walletId: card,
      );
      Future<Entry> stored(Entry entry) async =>
          (await all()).firstWhere((each) => each.id == entry.id);
      expect((await stored(lunch)).categoryId, food);
      expect((await stored(wage)).categoryId, isNull);
      expect((await stored(wage)).personId, ali);
      expect((await stored(wage)).walletId, card);
      expect((await stored(lunch)).createdAt, lunch.createdAt);

      await actions.entries.replaceAll(before);
      expect((await stored(lunch)).categoryId, isNull);
      expect((await stored(lunch)).walletId, cash);
      expect((await stored(wage)).personId, isNull);

      // Another currency does not fit.
      expect(await actions.entries.reassign(ids, walletId: dollars), isEmpty);
    },
  );

  test('prices are listed when they change', () {
    final entries = [
      for (final (on, amount) in [
        ('2026-01-01', '7'),
        ('2026-01-02', '7'),
        ('2026-02-01', '9'),
      ])
        Entry(
          id: on,
          kind: EntryKind.expense,
          occurredOn: day(on),
          createdAt: DateTime(2026),
          amount: e(amount),
          walletId: 'cash',
          note: 'ride',
        ),
    ];
    final found = priceHistory(entries).single;
    expect(found.count, 3);
    expect(found.prices.map((each) => each.price), [e('7'), e('9')]);
    expect(priceHistory(entries.take(2)), isEmpty);
  });

  test('conversions are compared with the market for each wallet', () {
    final entries = [
      entry(
        EntryKind.transfer,
        d('100'),
        wallet: 'paypal',
        to: 'bank',
        toAmount: e('4800'),
        rate: '50',
      ),
      entry(
        EntryKind.transfer,
        d('50'),
        wallet: 'paypal',
        to: 'bank',
        toAmount: e('2450'),
        rate: '50',
      ),
      entry(EntryKind.transfer, e('10'), to: 'bank'),
    ];
    final found = summariseConversions(entries, egp).single;
    expect(found.count, 2);
    expect(found.sent, d('150'));
    expect(found.arrived, e('7250'));
    expect(found.atMarket, e('7500'));
  });
}
