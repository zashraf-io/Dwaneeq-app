import 'calendar_date.dart';
import 'models.dart';
import 'money.dart';
import 'reports.dart';
import 'schedules.dart';

/// The money on the Home screen, in base currency.
final class FreeToSpend {
  const FreeToSpend({
    required this.inWallets,
    required this.notYours,
    required this.billsLeft,
    required this.foreignBills,
    required this.nextMonthReminder,
  });

  final Money inWallets;

  /// Everything the user owes to people.
  final Money notYours;

  /// Unpaid bills up to the end of this month, and older overdue ones.
  final Money billsLeft;

  /// Bills in other currencies, which are listed and not subtracted.
  final List<PendingItem> foreignBills;

  /// Set only in the last 7 days of the month.
  final ({Money total, CalendarDate firstOn})? nextMonthReminder;

  Money get reallyYours => inWallets - notYours;
  Money get free => reallyYours - billsLeft;
}

FreeToSpend calculateFreeToSpend({
  required Map<String, Money> walletBalances,
  required Map<String, Map<Currency, Money>> personBalances,
  required Iterable<Schedule> schedules,
  required Iterable<ScheduleEvent> events,
  required Iterable<Entry> entries,
  required Currency baseCurrency,
  required CalendarDate today,
}) {
  final zero = Money.zero(baseCurrency);
  var inWallets = zero;
  for (final balance in walletBalances.values) {
    if (balance.currency == baseCurrency) inWallets += balance;
  }
  // One person's debt to the user never hides what is owed to another.
  var notYours = zero;
  for (final balances in personBalances.values) {
    final balance = balances[baseCurrency] ?? zero;
    if (balance.isNegative) notYours += balance.abs();
  }

  final monthEnd = today.lastOfMonth;
  final bills = pendingItems(
    schedules: schedules.where((s) => s.kind == EntryKind.expense),
    events: events,
    entries: entries,
    until: monthEnd.addDays(1).lastOfMonth,
  );
  var billsLeft = zero;
  var nextTotal = zero;
  CalendarDate? nextFirst;
  final foreignBills = <PendingItem>[];
  for (final bill in bills) {
    final isThisMonth = bill.payOn <= monthEnd;
    if (bill.expected.currency != baseCurrency) {
      if (isThisMonth) foreignBills.add(bill);
    } else if (isThisMonth) {
      billsLeft += bill.expected;
    } else {
      nextTotal += bill.expected;
      nextFirst ??= bill.payOn;
    }
  }
  final isMonthEnding = monthEnd.daysSince(today) < 7;
  return FreeToSpend(
    inWallets: inWallets,
    notYours: notYours,
    billsLeft: billsLeft,
    foreignBills: foreignBills,
    nextMonthReminder: isMonthEnding && nextFirst != null
        ? (total: nextTotal, firstOn: nextFirst)
        : null,
  );
}

/// Usual daily spending, kept as a total over a number of days so that
/// nothing is rounded.
final class EverydaySpending {
  const EverydaySpending(this.total, this.days);

  final Money total;
  final int days;
}

/// Spending on normal days, or null until there is enough history.
EverydaySpending? everydaySpending({
  required Iterable<Entry> entries,
  required Currency baseCurrency,
  required CalendarDate today,
}) {
  const windowDays = 56;
  final past = entries.where((e) => e.occurredOn < today).toList();
  if (past.isEmpty) return null;
  final first = past.map((e) => e.occurredOn).reduce((a, b) => a < b ? a : b);
  final history = today.daysSince(first);
  final days = history < windowDays ? history : windowDays;
  final recent = past
      .where((e) => today.daysSince(e.occurredOn) <= days)
      .toList();
  final activeDays = recent.map((e) => e.occurredOn).toSet().length;
  if (history < 28 || activeDays < 20) return null;

  final spent = recent
      .where(
        (e) =>
            e.scheduleEventId == null &&
            (e.kind == EntryKind.expense || e.kind == EntryKind.adjustDown),
      )
      .toList();
  if (spent.isEmpty) return EverydaySpending(Money.zero(baseCurrency), days);
  final amounts = [for (final e in spent) spendingOf(e, baseCurrency).minor]
    ..sort();
  final p95 = amounts[((amounts.length * 95 + 99) ~/ 100) - 1];
  final median = _median(amounts);

  var total = Money.zero(baseCurrency);
  final everydayIds = <String>{};
  for (final entry in spent) {
    final amount = spendingOf(entry, baseCurrency);
    final isRareAndLarge = amount.minor > p95 && amount.minor > 5 * median;
    if (isRareAndLarge) continue;
    total += amount;
    everydayIds.add(entry.id);
  }
  for (final entry in recent) {
    // A refund of something that was left out must be left out too.
    final original = entry.refundOfId;
    if (entry.kind == EntryKind.refund &&
        (original == null || everydayIds.contains(original))) {
      total += spendingOf(entry, baseCurrency);
    }
  }
  return EverydaySpending(
    total.isNegative ? Money.zero(baseCurrency) : total,
    days,
  );
}

/// How many days [money] lasts, or null if it lasts longer than a year.
/// [bills] must include everything due in the next 365 days.
int? daysMoneyLasts({
  required Money money,
  required EverydaySpending everyday,
  required Iterable<PendingItem> bills,
  required CalendarDate today,
}) {
  final billsByDay = <int, int>{};
  for (final bill in bills) {
    if (bill.expected.currency != money.currency) continue;
    final day = bill.payOn.daysSince(today);
    // Overdue bills have to be paid now.
    final payDay = day < 0 ? 0 : day;
    billsByDay[payDay] = (billsByDay[payDay] ?? 0) + bill.expected.minor;
  }
  var billsSoFar = 0;
  for (var day = 0; day <= 365; day++) {
    billsSoFar += billsByDay[day] ?? 0;
    final spent = proportion(everyday.total.minor, day, everyday.days);
    if (spent + billsSoFar > money.minor) return day == 0 ? 0 : day - 1;
  }
  return null;
}

/// A category whose spending this month is unusually high.
final class HeadsUp {
  const HeadsUp(this.categoryId, this.thisMonth, this.usual);

  final String categoryId;
  final Money thisMonth;

  /// The usual amount by the same day of the month.
  final Money usual;
}

/// Top-level categories above twice their usual level by this day.
List<HeadsUp> findHeadsUps({
  required Iterable<Entry> entries,
  required CategoryTree categories,
  required Currency baseCurrency,
  required CalendarDate today,
}) {
  const monthsCompared = 6;
  final all = entries.where((e) => e.occurredOn <= today).toList();
  if (all.isEmpty) return const [];
  final first = all.map((e) => e.occurredOn).reduce((a, b) => a < b ? a : b);

  Map<String?, Money> spendingUpToDay(int monthsAgo) {
    final end = today.addMonths(-monthsAgo);
    return spendingByCategory(
      all.where(
        (e) => isInPeriod(e.occurredOn, from: end.firstOfMonth, to: end),
      ),
      categories,
      baseCurrency,
      topLevelOnly: true,
    );
  }

  final earlier = [
    for (var ago = 1; ago <= monthsCompared; ago++)
      // A month that started before the history did would look too cheap.
      if (today.addMonths(-ago).firstOfMonth >= first) spendingUpToDay(ago),
  ];
  if (earlier.length < 3) return const [];

  final result = <HeadsUp>[];
  for (final MapEntry(key: id, value: now) in spendingUpToDay(0).entries) {
    if (id == null) continue;
    final amounts = [for (final month in earlier) month[id]?.minor ?? 0]
      ..sort();
    final usual = _median(amounts);
    if (usual > 0 && now.minor > 2 * usual) {
      result.add(HeadsUp(id, now, Money(usual, baseCurrency)));
    }
  }
  return result;
}

/// The categories that are usual on the weekday of [day] and have no entry on
/// it: those used on at least 3 of the 4 same weekdays before.
List<String> missingUsuals({
  required Iterable<Entry> entries,
  required CategoryTree categories,
  required CalendarDate day,
}) {
  final weeks = <String, Set<int>>{};
  for (final entry in entries) {
    final ago = day.daysSince(entry.occurredOn);
    if (ago < 0 || ago > 28 || ago % 7 != 0) continue;
    final id = categories.resolve(entry.categoryId)?.id;
    if (id != null) (weeks[id] ??= {}).add(ago);
  }
  return [
    for (final MapEntry(key: id, value: days) in weeks.entries)
      if (!days.contains(0) && days.length >= 3) id,
  ];
}

int _median(List<int> sorted) {
  final middle = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[middle]
      : ((sorted[middle - 1] + sorted[middle]) / 2).round();
}
