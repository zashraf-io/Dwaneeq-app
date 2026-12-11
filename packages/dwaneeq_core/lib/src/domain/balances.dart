import 'models.dart';
import 'money.dart';

/// Whether [entry] changes [wallet]. Entries from before the wallet's opening
/// date are already part of its opening balance.
bool countsInWallet(Entry entry, Wallet? wallet) =>
    wallet != null && entry.occurredOn >= wallet.openingDate;

/// The balance of every wallet, by wallet id.
Map<String, Money> walletBalances(
  Iterable<Wallet> wallets,
  Iterable<Entry> entries,
) {
  final byId = {for (final wallet in wallets) wallet.id: wallet};
  final balances = {
    for (final wallet in byId.values) wallet.id: wallet.opening,
  };
  void change(String? walletId, Entry entry, Money by) {
    if (walletId == null || !countsInWallet(entry, byId[walletId])) return;
    balances[walletId] = balances[walletId]! + by;
  }

  for (final entry in entries) {
    final sign = entry.kind.walletSign;
    if (sign != 0) {
      change(entry.walletId, entry, sign > 0 ? entry.amount : -entry.amount);
    }
    if (entry.kind == EntryKind.transfer && entry.toAmount != null) {
      change(entry.toWalletId, entry, entry.toAmount!);
    }
  }
  return balances;
}

/// What each person owes the user, by person id and currency. A negative
/// amount is what the user owes them.
Map<String, Map<Currency, Money>> personBalances(Iterable<Entry> entries) {
  final balances = <String, Map<Currency, Money>>{};
  for (final entry in entries) {
    final sign = entry.kind.personSign;
    final person = entry.personId;
    if (sign == 0 || person == null || entry.isReportOnly) continue;
    final currency = entry.amount.currency;
    final change = sign > 0 ? entry.amount : -entry.amount;
    final own = balances.putIfAbsent(person, () => {});
    own[currency] = (own[currency] ?? Money.zero(currency)) + change;
  }
  return balances;
}

/// How much of a person's [balance] can be forgiven with [kind]. Only money
/// that is owed can be forgiven, so a debt never turns into its opposite.
Money owedUnder(EntryKind kind, Money balance) {
  final owed = kind == EntryKind.forgivenByMe ? balance : -balance;
  return owed.isPositive ? owed : Money.zero(balance.currency);
}

/// The correction that makes a wallet match its real balance, or null if it
/// already does.
({EntryKind kind, Money amount})? balanceCorrection({
  required Money calculated,
  required Money real,
}) {
  final difference = real - calculated;
  if (difference.isZero) return null;
  return (
    kind: difference.isPositive ? EntryKind.adjustUp : EntryKind.adjustDown,
    amount: difference.abs(),
  );
}
