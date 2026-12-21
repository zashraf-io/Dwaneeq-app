import 'package:dwaneeq_core/dwaneeq_core.dart';

import '../../data/ledger.dart';

enum DraftKind { expense, income, transfer, debt, refund }

enum DebtKind {
  given(EntryKind.given),
  received(EntryKind.received),
  forgivenByMe(EntryKind.forgivenByMe),
  forgivenToMe(EntryKind.forgivenToMe);

  const DebtKind(this.entryKind);

  final EntryKind entryKind;
}

/// Whether money spent for a person comes back ("هيرجعوا؟").
enum Returning { none, all, part }

enum DraftProblem {
  amount,
  fee,
  arrivedAmount,
  rate,
  person,
  wallet,
  toWallet,
  myPart,

  /// More is forgiven than is owed.
  forgive,
}

final class DraftIncomplete implements Exception {
  const DraftIncomplete(this.problem);

  final DraftProblem problem;
}

/// What is typed and chosen in the entry form, and how it becomes entries.
final class EntryDraft {
  EntryDraft({this.kind = DraftKind.expense, this.walletId});

  /// Reads saved entries back into the form. Null if this form could not have
  /// made them.
  static EntryDraft? of(List<Entry> group, Ledger data) {
    Entry? only(EntryKind kind) {
      final found = group.where((entry) => entry.kind == kind);
      return found.length == 1 ? found.single : null;
    }

    if (group.length == 1) return _ofMain(group.single, data);
    if (group.length != 2) return null;
    final expense = only(EntryKind.expense);
    final transfer = only(EntryKind.transfer);
    final given = only(EntryKind.given);
    if (expense == null || expense.walletId == null) return null;
    if (transfer != null && expense.walletId == transfer.walletId) {
      return _ofMain(transfer, data)
        ?..feeText = textOf(expense.amount)
        .._fee = expense;
    }
    if (given != null && expense.walletId == given.walletId) {
      return _ofMain(expense, data)
        ?..amountText = textOf(expense.amount + given.amount)
        ..myPartText = textOf(expense.amount)
        ..personId = given.personId
        ..returning = Returning.part
        .._givenId = given.id;
    }
    return null;
  }

  /// The entry that confirms a planned date, with what is expected filled in.
  static EntryDraft ofPlanned(PendingItem item, {required CalendarDate today}) {
    final schedule = item.schedule;
    return EntryDraft(
        kind: switch (schedule.kind) {
          EntryKind.income => DraftKind.income,
          EntryKind.transfer => DraftKind.transfer,
          _ => DraftKind.expense,
        },
        walletId: schedule.walletId,
      )
      ..isPlanned = true
      ..amountText = textOf(item.expected)
      ..toWalletId = schedule.toWalletId
      ..categoryId = schedule.categoryId
      ..personId = schedule.personId
      ..note = schedule.name
      ..date = item.payOn < today ? item.payOn : null;
  }

  /// What was read from one line of the user's notes.
  static EntryDraft ofNote(
    NoteLine line, {
    required bool isReportOnly,
    CalendarDate? dayWithoutDate,
  }) =>
      EntryDraft(
          kind: line.kind == EntryKind.income
              ? DraftKind.income
              : DraftKind.expense,
          walletId: line.walletId,
        )
        ..isReportOnly = isReportOnly
        ..currency = line.currency
        ..amountText = line.amount == null ? '' : textOf(line.amount!)
        ..categoryId = line.categoryId
        ..personId = line.personId
        ..note = line.note
        ..date = line.date ?? dayWithoutDate
        ..rawText = line.text;

  static EntryDraft? _ofMain(Entry entry, Ledger data) {
    final kind = switch (entry.kind) {
      EntryKind.expense => DraftKind.expense,
      EntryKind.income => DraftKind.income,
      EntryKind.refund => DraftKind.refund,
      EntryKind.transfer => DraftKind.transfer,
      EntryKind.adjustDown || EntryKind.adjustUp => null,
      _ => DraftKind.debt,
    };
    if (kind == null) return null;
    return EntryDraft(kind: kind, walletId: entry.walletId)
      .._mainId = entry.id
      .._refundOfId = entry.refundOfId
      ..isReportOnly = entry.isReportOnly
      ..debt = DebtKind.values.firstWhere(
        (debt) => debt.entryKind == entry.kind,
        orElse: () => DebtKind.given,
      )
      ..amountText = textOf(entry.amount)
      ..currency = entry.amount.currency
      ..toWalletId = entry.toWalletId
      ..toAmountText = entry.toAmount == null ? '' : textOf(entry.toAmount!)
      ..categoryId = data.tree.resolve(entry.categoryId)?.id
      ..personId = entry.personId
      .._savedRate = entry
      // Any other rate was not typed, and stays as it is while nothing that
      // decides it changes.
      ..rateText = entry.rateSource == RateSource.user ? '${entry.rate}' : ''
      ..note = entry.note
      ..date = entry.occurredOn;
  }

  /// [money] as the user would type it.
  static String textOf(Money money) {
    final text = money.toDecimalString();
    final point = text.indexOf('.');
    return text.substring(point + 1).contains(RegExp('[1-9]'))
        ? text
        : text.substring(0, point);
  }

  String? _mainId;
  Entry? _fee;
  String? _givenId;
  String? _refundOfId;
  Entry? _savedRate;

  /// The saved entries that this form changes.
  Set<String> get ownIds => {?_mainId, ?_fee?.id, ?_givenId};

  /// The rate that saving keeps although none is typed.
  Rate? rateKept(Ledger data, CalendarDate today) {
    final saved = _savedRate;
    return saved != null &&
            saved.rateSource != RateSource.user &&
            saved.amount.currency == currencyIn(data) &&
            saved.occurredOn == (date ?? today)
        ? saved.rate
        : null;
  }

  DraftKind kind;
  DebtKind debt = DebtKind.given;
  Returning returning = Returning.none;
  String amountText = '';
  String toAmountText = '';
  String feeText = '';
  String myPartText = '';
  String rateText = '';
  String note = '';
  String? walletId;
  String? toWalletId;
  String? categoryId;
  String? personId;

  /// Null means the day on which it is saved.
  CalendarDate? date;

  /// Used when there is no wallet that decides it.
  Currency? currency;

  /// Imported history, which has no wallet.
  bool isReportOnly = false;

  /// Confirms a planned date, which is always one entry of a known kind.
  bool isPlanned = false;

  /// What the user wrote in the text box.
  String? rawText;

  bool get hasWallet => !isReportOnly && !isForgiving;

  bool get isForgiving =>
      kind == DraftKind.debt && debt.entryKind.isForgiveness;

  /// What the chosen person owes before this entry. Negative is what the user
  /// owes them.
  Money debtBefore(Ledger data) {
    final currency = currencyIn(data);
    return data.debtsOf(personId, except: ownIds)[currency] ??
        Money.zero(currency);
  }

  /// The same after it, or null while the amount is not a number.
  Money? debtAfter(Ledger data) {
    final before = debtBefore(data);
    try {
      final amount = Money.parse(cleanNumber(amountText), before.currency);
      return debt.entryKind.personSign > 0 ? before + amount : before - amount;
    } on FormatException {
      return null;
    }
  }

  Money canForgive(Ledger data) => owedUnder(debt.entryKind, debtBefore(data));

  CategoryType? get categoryType => switch (kind) {
    DraftKind.expense || DraftKind.refund => CategoryType.expense,
    DraftKind.income => CategoryType.income,
    _ => null,
  };

  bool get asksIfReturning =>
      kind == DraftKind.expense && personId != null && hasWallet && !isPlanned;

  Currency currencyIn(Ledger data) =>
      (hasWallet ? data.walletsById[walletId]?.currency : currency) ??
      data.base;

  bool needsArrivedAmount(Ledger data) {
    final to = data.walletsById[toWalletId]?.currency;
    return kind == DraftKind.transfer && to != null && to != currencyIn(data);
  }

  /// Whether the value in base currency is only known from a rate.
  ///
  /// It is filled in from the saved rates if the user does not type one.
  bool needsRate(Ledger data) {
    if (currencyIn(data) == data.base) return false;
    return switch (kind) {
      // A fee is spending, so it needs a value too.
      DraftKind.transfer =>
        feeText.trim().isNotEmpty || _isBetweenForeign(data),
      DraftKind.debt => isForgiving,
      DraftKind.expense => !(asksIfReturning && returning == Returning.all),
      _ => true,
    };
  }

  bool _isBetweenForeign(Ledger data) =>
      needsArrivedAmount(data) &&
      currencyIn(data) != data.base &&
      data.walletsById[toWalletId]!.currency != data.base;

  /// The entries to save. Throws [DraftIncomplete].
  List<EntryInput> build(
    Ledger data, {
    required CalendarDate today,
    required String feeNote,
  }) {
    Never stop(DraftProblem problem) => throw DraftIncomplete(problem);

    final currency = currencyIn(data);
    Money read(String text, Currency currency, DraftProblem problem) {
      try {
        final money = Money.parse(cleanNumber(text), currency);
        return money.isPositive ? money : stop(problem);
      } on FormatException {
        stop(problem);
      }
    }

    final amount = read(amountText, currency, DraftProblem.amount);
    if (hasWallet && walletId == null) stop(DraftProblem.wallet);
    final isTransfer = kind == DraftKind.transfer;
    if (isTransfer && (toWalletId == null || toWalletId == walletId)) {
      stop(DraftProblem.toWallet);
    }
    if (kind == DraftKind.debt && personId == null) stop(DraftProblem.person);

    Rate? rate;
    if (needsRate(data) && rateText.trim().isNotEmpty) {
      try {
        rate = Rate.parse(cleanNumber(rateText));
      } on FormatException {
        stop(DraftProblem.rate);
      }
    }

    if (isForgiving && amount > canForgive(data)) stop(DraftProblem.forgive);

    final returning = asksIfReturning ? this.returning : Returning.none;
    EntryInput entry(
      EntryKind kind,
      Money amount, {
      String? id,
      String? categoryId,
      String? personId,
      String? note,
    }) => EntryInput(
      id: id,
      kind: kind,
      occurredOn: date ?? today,
      amount: amount,
      walletId: hasWallet ? walletId : null,
      categoryId: categoryId,
      personId: personId,
      rate: kind == EntryKind.given || kind == EntryKind.received ? null : rate,
      note: note ?? this.note,
      rawText: rawText,
    );

    switch (kind) {
      case DraftKind.expense when returning == Returning.all:
        return [
          entry(EntryKind.given, amount, id: _mainId, personId: personId),
        ];
      case DraftKind.expense when returning == Returning.part:
        final mine = read(myPartText, currency, DraftProblem.myPart);
        if (!(mine < amount)) stop(DraftProblem.myPart);
        return [
          entry(EntryKind.expense, mine, id: _mainId, categoryId: categoryId),
          entry(
            EntryKind.given,
            amount - mine,
            id: _givenId,
            personId: personId,
          ),
        ];
      case DraftKind.transfer:
        final fee = feeText.trim().isEmpty
            ? null
            : read(feeText, currency, DraftProblem.fee);
        return [
          EntryInput(
            id: _mainId,
            kind: EntryKind.transfer,
            occurredOn: date ?? today,
            amount: amount,
            walletId: walletId,
            toWalletId: toWalletId,
            toAmount: needsArrivedAmount(data)
                ? read(
                    toAmountText,
                    data.walletsById[toWalletId]!.currency,
                    DraftProblem.arrivedAmount,
                  )
                : amount,
            rate: _isBetweenForeign(data) ? rate : null,
            note: note,
            rawText: rawText,
          ),
          if (fee != null)
            EntryInput(
              id: _fee?.id,
              kind: EntryKind.expense,
              occurredOn: date ?? today,
              amount: fee,
              walletId: walletId,
              categoryId: _fee?.categoryId ?? BuiltInCategory.transferFees,
              personId: _fee?.personId,
              rate: rate,
              note: _fee?.note ?? feeNote,
            ),
        ];
      case DraftKind.refund:
        return [
          EntryInput(
            id: _mainId,
            kind: EntryKind.refund,
            occurredOn: date ?? today,
            amount: amount,
            walletId: hasWallet ? walletId : null,
            categoryId: categoryId,
            personId: personId,
            rate: rate,
            refundOfId: _refundOfId,
            note: note,
            rawText: rawText,
          ),
        ];
      case DraftKind.debt:
        return [entry(debt.entryKind, amount, id: _mainId, personId: personId)];
      case DraftKind.expense || DraftKind.income:
        return [
          entry(
            kind == DraftKind.income ? EntryKind.income : EntryKind.expense,
            amount,
            id: _mainId,
            categoryId: categoryId,
            personId: personId,
          ),
        ];
    }
  }
}

/// What the user typed, in a form that can be read as a number.
String cleanNumber(String text) => westernDigits(text).trim();
