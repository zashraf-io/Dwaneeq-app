import 'calendar_date.dart';
import 'models.dart';
import 'money.dart';

enum EntryProblem {
  amountNotPositive,
  dateInFuture,
  walletMissing,
  walletNotAllowed,
  walletUnknown,
  currencyDiffersFromWallet,
  destinationMissing,
  destinationNotAllowed,
  sameWallet,
  sameCurrencyDifferentAmounts,
  categoryUnknown,
  categoryTypeWrong,
  personMissing,
  personUnknown,
  refundOfUnknown,

  /// More is forgiven than is owed.
  forgivesTooMuch,
  baseValueMissing,
  baseValueWrong,
}

/// Every rule that [entry] breaks. An empty list means it can be saved.
List<EntryProblem> validateEntry(
  Entry entry, {
  required Map<String, Wallet> wallets,
  required Map<String, Category> categories,
  required Currency baseCurrency,
  required CalendarDate today,
}) {
  final problems = <EntryProblem>[];
  void check(bool isBroken, EntryProblem problem) {
    if (isBroken) problems.add(problem);
  }

  final kind = entry.kind;
  final amount = entry.amount;
  check(!amount.isPositive, EntryProblem.amountNotPositive);
  check(entry.occurredOn > today, EntryProblem.dateInFuture);

  final wallet = wallets[entry.walletId];
  if (kind.isForgiveness) {
    check(entry.walletId != null, EntryProblem.walletNotAllowed);
  } else if (entry.walletId == null) {
    check(entry.source != EntrySource.import, EntryProblem.walletMissing);
  } else if (wallet == null) {
    problems.add(EntryProblem.walletUnknown);
  } else {
    check(
      wallet.currency != amount.currency,
      EntryProblem.currencyDiffersFromWallet,
    );
  }

  final toAmount = entry.toAmount;
  if (kind != EntryKind.transfer) {
    check(
      entry.toWalletId != null || toAmount != null,
      EntryProblem.destinationNotAllowed,
    );
  } else if (entry.toWalletId == null || toAmount == null) {
    problems.add(EntryProblem.destinationMissing);
  } else {
    final destination = wallets[entry.toWalletId];
    check(entry.toWalletId == entry.walletId, EntryProblem.sameWallet);
    check(!toAmount.isPositive, EntryProblem.amountNotPositive);
    check(destination == null, EntryProblem.walletUnknown);
    check(
      destination != null && destination.currency != toAmount.currency,
      EntryProblem.currencyDiffersFromWallet,
    );
    // A difference inside one currency is a fee, which is its own expense.
    check(
      toAmount.currency == amount.currency && toAmount != amount,
      EntryProblem.sameCurrencyDifferentAmounts,
    );
  }

  if (entry.categoryId != null) {
    final category = categories[entry.categoryId];
    check(category == null, EntryProblem.categoryUnknown);
    check(
      category != null && category.type != kind.categoryType,
      EntryProblem.categoryTypeWrong,
    );
  }
  check(kind.needsPerson && entry.personId == null, EntryProblem.personMissing);

  final base = entry.base;
  check(
    base == null && _needsBaseValue(entry, baseCurrency),
    EntryProblem.baseValueMissing,
  );
  check(
    base != null &&
        (base.currency != baseCurrency ||
            base.isNegative ||
            (amount.currency == baseCurrency && base != amount)),
    EntryProblem.baseValueWrong,
  );
  return problems;
}

bool _needsBaseValue(Entry entry, Currency base) {
  final kind = entry.kind;
  if (kind == EntryKind.transfer) {
    // Between two foreign currencies, neither side shows the base value.
    final to = entry.toAmount?.currency;
    return to != null &&
        entry.amount.currency != base &&
        to != base &&
        to != entry.amount.currency;
  }
  return kind != EntryKind.given && kind != EntryKind.received;
}

/// Keeps a category when the kind changes only if it still fits.
String? categoryAfterKindChange(Category? category, EntryKind newKind) =>
    category != null && category.type == newKind.categoryType
    ? category.id
    : null;
