import 'package:dwaneeq/data/ledger.dart';
import 'package:dwaneeq/features/entry/entry_draft.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const egp = Currency.egp;
const usd = Currency.usd;

Money e(String amount) => Money.parse(amount, egp);
Money d(String amount) => Money.parse(amount, usd);

void main() {
  late LocalDatabase database;
  late Actions actions;
  late String cash, card, paypal, omar;
  final today = CalendarDate.parse('2026-03-15');

  setUp(() async {
    var now = DateTime(2026, 3, 15, 20);
    database = LocalDatabase(NativeDatabase.memory());
    actions = Actions(
      database,
      now: () => now = now.add(const Duration(milliseconds: 1)),
    );
    WalletInput wallet(String name, Currency currency) => WalletInput(
      name: name,
      type: WalletType.card,
      opening: Money.zero(currency),
      openingDate: CalendarDate.parse('2026-01-01'),
    );
    await actions.profile.setUp(
      baseCurrency: egp,
      language: 'en',
      wallets: [wallet('Cash', egp), wallet('Card', egp), wallet('PP', usd)],
    );
    [cash, card, paypal] = [
      for (final wallet in await actions.read.wallets.get()) wallet.id,
    ];
    omar = await actions.people.add('Omar');
  });
  tearDown(() => database.close());

  Future<Ledger> ledger() async => Ledger(
    base: egp,
    wallets: await actions.read.wallets.get(),
    categories: await actions.read.categories.get(),
    people: await actions.read.people.get(),
    entries: await actions.read.entries().get(),
  );

  Future<List<EntryInput>> build(EntryDraft draft) async =>
      draft.build(await ledger(), today: today, feeNote: 'fee');

  List<Object?> summary(List<EntryInput> inputs) => [
    for (final input in inputs)
      (
        input.kind,
        input.amount,
        input.walletId,
        input.toWalletId,
        input.toAmount,
        input.personId,
        input.rate,
        input.note,
        input.occurredOn,
      ),
  ];

  final drafts = <String, EntryDraft Function()>{
    'expense': () => EntryDraft(walletId: cash)
      ..amountText = '12.50'
      ..note = 'tea'
      ..personId = omar,
    'shared expense': () => EntryDraft(walletId: cash)
      ..amountText = '300'
      ..personId = omar
      ..returning = Returning.part
      ..myPartText = '100',
    'transfer with a fee': () =>
        EntryDraft(kind: DraftKind.transfer, walletId: card)
          ..toWalletId = cash
          ..amountText = '200'
          ..feeText = '5',
    'conversion': () => EntryDraft(kind: DraftKind.transfer, walletId: paypal)
      ..toWalletId = cash
      ..amountText = '100'
      ..toAmountText = '5000',
    'foreign expense': () => EntryDraft(walletId: paypal)
      ..amountText = '5'
      ..rateText = '50.5',
    'forgiven debt': () => EntryDraft(kind: DraftKind.debt, walletId: cash)
      ..debt = DebtKind.forgivenByMe
      ..personId = omar
      ..amountText = '214',
    'foreign debt': () => EntryDraft(kind: DraftKind.debt, walletId: paypal)
      ..debt = DebtKind.received
      ..personId = omar
      ..amountText = '20',
    'refund': () =>
        EntryDraft(kind: DraftKind.refund, walletId: card)..amountText = '40',
  };
  for (final MapEntry(key: name, value: create) in drafts.entries) {
    test('a saved $name opens in the form as it was', () async {
      // Something to forgive.
      await actions.entries.add([
        EntryInput(
          kind: EntryKind.given,
          occurredOn: today,
          amount: e('214'),
          walletId: cash,
          personId: omar,
        ),
      ]);
      final inputs = await build(create());
      final saved = await actions.entries.add(inputs);
      final read = EntryDraft.of(saved, await ledger())!;
      final again = await build(read);
      expect(summary(again), summary(inputs));
      expect(again.map((input) => input.id), saved.map((entry) => entry.id));
      await actions.entries.edit(saved.first.id, again);
      expect((await ledger()).entries, hasLength(saved.length + 1));
    });
  }

  test('money that all comes back is a debt, not spending', () async {
    final inputs = await build(
      EntryDraft(walletId: cash)
        ..amountText = '50'
        ..personId = omar
        ..returning = Returning.all,
    );
    expect(inputs.single.kind, EntryKind.given);
    expect(inputs.single.categoryId, isNull);
  });

  test('the fee of a foreign transfer gets the typed rate', () async {
    final draft = EntryDraft(kind: DraftKind.transfer, walletId: paypal)
      ..toWalletId = cash
      ..amountText = '100'
      ..toAmountText = '5000'
      ..feeText = '2'
      ..rateText = '50';
    final inputs = await build(draft);
    expect(inputs.first.rate, isNull);
    expect(inputs.last.rate, Rate.parse('50'));
    await actions.entries.add(inputs);
  });

  test('a rate that was not typed stays with its day only', () async {
    await actions.rates.save([
      MarketRate(today, egp, Rate.parse('50')),
      MarketRate(today.addDays(-1), egp, Rate.parse('49')),
    ]);
    final saved = await actions.entries.add(
      await build(EntryDraft(walletId: paypal)..amountText = '5'),
    );
    final draft = EntryDraft.of(saved, await ledger())!;
    expect(draft.rateText, isEmpty);
    expect(draft.rateKept(await ledger(), today), Rate.parse('50'));
    draft.date = today.addDays(-1);
    expect(draft.rateKept(await ledger(), today), isNull);
    final changed = await actions.entries.edit(
      saved.single.id,
      await build(draft),
    );
    expect(changed.single.base, e('245'));
  });

  test('removing a typed rate brings back the rate of the day', () async {
    await actions.rates.save([MarketRate(today, egp, Rate.parse('50'))]);
    final saved = await actions.entries.add(
      await build(
        EntryDraft(walletId: paypal)
          ..amountText = '5'
          ..rateText = '60',
      ),
    );
    expect(saved.single.base, e('300'));
    final draft = EntryDraft.of(saved, await ledger())!..rateText = '';
    final changed = await actions.entries.edit(
      saved.single.id,
      await build(draft),
    );
    expect(changed.single.base, e('250'));
  });

  test('a corrected balance is not opened in the form', () async {
    final entry = await actions.entries.correctBalance(cash, e('10'));
    expect(EntryDraft.of([entry!], await ledger()), isNull);
  });
}
