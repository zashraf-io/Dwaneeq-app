import 'package:dwaneeq_core/dwaneeq_core.dart';

import '../ui/charts.dart' show MonthAmounts;
import 'ledger.dart';

/// A top-level category, its amount, and the parts that make it up.
typedef CategoryShare = ({
  String? id,
  Money amount,
  List<(String?, Money)> parts,
});

/// Where the spending of one period went. Every amount is in base currency,
/// and the lines add up to the total.
final class Report {
  Report(this.ledger, {this.from, this.to})
    : totals = totalsFor(
        ledger.entries,
        ledger.costs.gains,
        ledger.base,
        from: from,
        to: to,
      ),
      _entries = [
        for (final entry in ledger.entries)
          if (isInPeriod(entry.occurredOn, from: from, to: to)) entry,
      ];

  Report.month(Ledger ledger, CalendarDate month)
    : this(ledger, from: month.firstOfMonth, to: month.lastOfMonth);

  final Ledger ledger;
  final CalendarDate? from;
  final CalendarDate? to;
  final Totals totals;
  final List<Entry> _entries;

  Money get net => totals.income - totals.spending;

  /// Top-level categories, the largest first. The key is null for entries
  /// without a category.
  late final List<(String?, Money)> categories = _sorted(
    spendingByCategory(_entries, ledger.tree, ledger.base, topLevelOnly: true),
  );

  /// The parts of every category that has spending in a subcategory. Its own
  /// id stands for what is in none of them.
  late final List<(String, List<(String?, Money)>)> subcategories = () {
    final parts = _sorted(
      spendingByCategory(_entries, ledger.tree, ledger.base),
    );
    return [
      for (final (id, _) in categories)
        if (id != null)
          if ([
                for (final part in parts)
                  if (ledger.tree.topLevel(part.$1)?.id == id) part,
              ]
              case final own when own.any((part) => part.$1 != id))
            (id, own),
    ];
  }();

  /// Top-level income categories, the largest first. The key is null for
  /// income without a category.
  late final List<(String?, Money)> incomeCategories = _sorted(
    incomeByCategory(_entries, ledger.tree, ledger.base, topLevelOnly: true),
  );

  /// Debts that were forgiven to the user. They count as income.
  late final Money forgivenToMe = _entries
      .where((entry) => entry.kind == EntryKind.forgivenToMe)
      .fold(
        Money.zero(ledger.base),
        (sum, entry) => sum + incomeOf(entry, ledger.base),
      );

  /// The top-level categories of spending or income, each with its parts: the
  /// subcategories, and its own id for what is in none of them. A category
  /// without subcategories has one part.
  List<CategoryShare> shares({required bool income}) {
    final top = income ? incomeCategories : categories;
    final parts = _sorted(
      income
          ? incomeByCategory(_entries, ledger.tree, ledger.base)
          : spendingByCategory(_entries, ledger.tree, ledger.base),
    );
    return [
      for (final (id, amount) in top)
        (
          id: id,
          amount: amount,
          parts: id == null
              ? const []
              : [
                  for (final part in parts)
                    if (ledger.tree.topLevel(part.$1)?.id == id) part,
                ],
        ),
    ];
  }

  /// What was received in each foreign currency, and its value.
  late final List<(Money, Money)> foreignIncome = () {
    final sums = <Currency, (Money, Money)>{};
    for (final entry in _entries) {
      final currency = entry.amount.currency;
      if (entry.kind != EntryKind.income || currency == ledger.base) continue;
      final (received, value) =
          sums[currency] ?? (Money.zero(currency), Money.zero(ledger.base));
      sums[currency] = (
        received + entry.amount,
        value + incomeOf(entry, ledger.base),
      );
    }
    return sums.values.toList();
  }();

  late final List<(String, Money)> people = _sorted(
    spendingByPerson(_entries, ledger.base),
  );

  late final Money forgiven = _entries
      .where((entry) => entry.kind == EntryKind.forgivenByMe)
      .fold(
        Money.zero(ledger.base),
        (sum, entry) => sum + spendingOf(entry, ledger.base),
      );

  static List<(K, Money)> _sorted<K>(Map<K, Money> amounts) => [
    for (final MapEntry(:key, :value) in amounts.entries)
      if (!value.isZero) (key, value),
  ]..sort((a, b) => b.$2.compareTo(a.$2));

  /// Every month from the first entry to [today], without gaps.
  static List<MonthAmounts> months(Ledger ledger, CalendarDate today) {
    final income = <String, Money>{};
    final spending = <String, Money>{};
    void add(Map<String, Money> to, CalendarDate date, Money amount) =>
        to['${date.firstOfMonth}'] =
            (to['${date.firstOfMonth}'] ?? Money.zero(ledger.base)) + amount;
    for (final entry in ledger.entries) {
      add(income, entry.occurredOn, incomeOf(entry, ledger.base));
      add(spending, entry.occurredOn, spendingOf(entry, ledger.base));
    }
    final first = ledger.entries.firstOrNull?.occurredOn ?? today;
    return [
      for (
        var month = first.firstOfMonth;
        month <= today;
        month = month.addMonths(1)
      )
        (
          month: month,
          income: income['$month'] ?? Money.zero(ledger.base),
          spending: spending['$month'] ?? Money.zero(ledger.base),
        ),
    ];
  }
}
