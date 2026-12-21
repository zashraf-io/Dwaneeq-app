import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ledger.dart';

enum KindFilter {
  all,
  expense,
  income,
  transfer,
  debt,
  refund,
  correction;

  bool includes(EntryKind kind) => switch (this) {
    all => true,
    expense => kind == EntryKind.expense,
    income => kind == EntryKind.income,
    transfer => kind == EntryKind.transfer,
    debt => kind.needsPerson,
    refund => kind == EntryKind.refund,
    correction => kind == EntryKind.adjustUp || kind == EntryKind.adjustDown,
  };

  /// The categories that fit this choice: both while nothing is chosen, and
  /// none for kinds that take no category.
  Set<CategoryType> get categoryTypes => switch (this) {
    all => CategoryType.values.toSet(),
    expense || refund => {CategoryType.expense},
    income => {CategoryType.income},
    transfer || debt || correction => const {},
  };
}

/// What History shows. A group of entries is shown if one of them passes.
final class HistoryFilter {
  const HistoryFilter({
    this.search = '',
    this.kind = KindFilter.all,
    this.walletId,
    this.categoryId,
    this.currency,
    this.from,
    this.to,
  });

  /// Stands for entries that have no category.
  static const unsorted = '';

  final String search;
  final KindFilter kind;
  final String? walletId;

  /// A top-level category includes its subcategories.
  final String? categoryId;
  final Currency? currency;
  final CalendarDate? from;
  final CalendarDate? to;

  bool get isEmpty =>
      search.trim().isEmpty &&
      kind == KindFilter.all &&
      walletId == null &&
      categoryId == null &&
      currency == null &&
      from == null &&
      to == null;

  HistoryFilter copyWith({
    String? search,
    KindFilter? kind,
    String? Function()? walletId,
    String? Function()? categoryId,
    Currency? Function()? currency,
    CalendarDate? Function()? from,
    CalendarDate? Function()? to,
  }) => HistoryFilter(
    search: search ?? this.search,
    kind: kind ?? this.kind,
    walletId: walletId == null ? this.walletId : walletId(),
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    currency: currency == null ? this.currency : currency(),
    from: from == null ? this.from : from(),
    to: to == null ? this.to : to(),
  );

  /// Changes the kind, and drops a category that no longer fits it.
  HistoryFilter withKind(KindFilter newKind, Ledger ledger) {
    final id = categoryId;
    final category = id == null || id == unsorted
        ? null
        : ledger.tree.resolve(id);
    final fits =
        id == null ||
        (id == unsorted
            ? newKind.categoryTypes.isNotEmpty
            : category != null &&
                  newKind.categoryTypes.contains(category.type));
    return HistoryFilter(
      search: search,
      kind: newKind,
      walletId: walletId,
      categoryId: fits ? id : null,
      currency: currency,
      from: from,
      to: to,
    );
  }

  bool matches(Ledger ledger, List<Entry> group) {
    final text = comparable(search);
    return group.any(
      (entry) =>
          kind.includes(entry.kind) &&
          isInPeriod(entry.occurredOn, from: from, to: to) &&
          (walletId == null ||
              entry.walletId == walletId ||
              entry.toWalletId == walletId) &&
          (currency == null ||
              entry.amount.currency == currency ||
              entry.toAmount?.currency == currency) &&
          _isInCategory(ledger, entry) &&
          (text.isEmpty || _contains(ledger, entry, text)),
    );
  }

  bool _isInCategory(Ledger ledger, Entry entry) {
    if (categoryId == null) return true;
    final category = ledger.tree.resolve(entry.categoryId);
    if (categoryId == unsorted) {
      return category == null && entry.kind.categoryType != null;
    }
    return category?.id == categoryId ||
        ledger.tree.topLevel(category?.id)?.id == categoryId;
  }

  bool _contains(Ledger ledger, Entry entry, String text) => [
    entry.note,
    ledger.categoryName(entry.categoryId),
    ledger.peopleById[entry.personId]?.name,
    ledger.walletsById[entry.walletId]?.name,
    ledger.walletsById[entry.toWalletId]?.name,
    entry.amount.toDecimalString(),
  ].any((value) => value != null && comparable(value).contains(text));
}

final historyFilterProvider =
    NotifierProvider<HistoryFilterState, HistoryFilter>(HistoryFilterState.new);

class HistoryFilterState extends Notifier<HistoryFilter> {
  @override
  HistoryFilter build() => const HistoryFilter();

  void show(HistoryFilter filter) => state = filter;
}
