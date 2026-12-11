import 'package:dwaneeq_core/dwaneeq_core.dart';

const egp = Currency.egp;
const usd = Currency.usd;

Money e(String amount) => Money.parse(amount, egp);
Money d(String amount) => Money.parse(amount, usd);
CalendarDate day(String text) => CalendarDate.parse(text);

Wallet wallet(
  String id, {
  Money? opening,
  String openingDate = '2026-01-01',
  String? openingRate,
}) => Wallet(
  id: id,
  name: id,
  type: WalletType.cash,
  opening: opening ?? const Money.zero(egp),
  openingDate: day(openingDate),
  openingRate: openingRate == null ? null : Rate.parse(openingRate),
);

var _next = 0;

/// An entry whose base value is filled in from [rate] when it is foreign.
Entry entry(
  EntryKind kind,
  Money amount, {
  String on = '2026-01-10',
  String? wallet = 'cash',
  String? to,
  Money? toAmount,
  String? rate,
  Money? base,
  String? category,
  String? person,
  String? refundOf,
  String? scheduleEvent,
  EntrySource source = EntrySource.app,
}) {
  final number = _next++;
  return Entry(
    id: 'entry-${number.toString().padLeft(6, '0')}',
    kind: kind,
    occurredOn: day(on),
    createdAt: DateTime.utc(2026).add(Duration(seconds: number)),
    amount: amount,
    walletId: kind.isForgiveness ? null : wallet,
    toWalletId: to,
    toAmount: to == null ? null : toAmount ?? amount,
    rate: rate == null ? null : Rate.parse(rate),
    base:
        base ??
        (amount.currency == egp
            ? amount
            : rate == null
            ? null
            : Rate.parse(rate).convert(amount, egp)),
    categoryId: category,
    personId: person,
    refundOfId: refundOf,
    scheduleEventId: scheduleEvent,
    source: source,
  );
}

/// Sets up a new user whose only wallet is Cash with 1,000 EGP. Returns its id.
Future<String> startWithCash(Actions actions) async {
  await actions.profile.setUp(
    baseCurrency: egp,
    language: 'en',
    wallets: [
      WalletInput(
        name: 'Cash',
        type: WalletType.cash,
        opening: e('1000'),
        openingDate: day('2026-01-01'),
      ),
    ],
  );
  return (await actions.read.wallets.get()).single.id;
}
