import 'package:dwaneeq_core/dwaneeq_core.dart';

import '../ui/charts.dart' show MonthAmounts;
import 'ledger.dart';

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
