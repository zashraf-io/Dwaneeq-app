import 'calendar_date.dart';
import 'currency_cost.dart';
import 'models.dart';
import 'money.dart';

/// What [entry] adds to spending. A refund is negative.
Money spendingOf(Entry entry, Currency baseCurrency) =>
    _signedBase(entry, entry.kind.spendingSign, baseCurrency);

Money incomeOf(Entry entry, Currency baseCurrency) =>
    _signedBase(entry, entry.kind.incomeSign, baseCurrency);

Money _signedBase(Entry entry, int sign, Currency baseCurrency) {
  if (sign == 0) return Money.zero(baseCurrency);
  final base = entry.base;
  if (base == null) throw StateError('Entry ${entry.id} needs a base value');
  return sign > 0 ? base : -base;
}

final class Totals {
  const Totals({
    required this.income,
    required this.spending,
    required this.unrecorded,
    required this.exchangeGain,
  });

  final Money income;

  /// After refunds, and including [unrecorded].
  final Money spending;

  /// The part of [spending] that comes from correcting balances downwards.
  final Money unrecorded;

  /// Shown on its own line. Never part of [income].
  final Money exchangeGain;
}

/// Totals for the days from [from] to [to]. A missing side has no limit.
Totals totalsFor(
  Iterable<Entry> entries,
  Iterable<ExchangeGain> gains,
  Currency baseCurrency, {
  CalendarDate? from,
  CalendarDate? to,
}) {
  var income = Money.zero(baseCurrency);
  var spending = Money.zero(baseCurrency);
  var unrecorded = Money.zero(baseCurrency);
  var exchangeGain = Money.zero(baseCurrency);
  for (final entry in entries) {
    if (!isInPeriod(entry.occurredOn, from: from, to: to)) continue;
    income += incomeOf(entry, baseCurrency);
    final spent = spendingOf(entry, baseCurrency);
    spending += spent;
    if (entry.kind == EntryKind.adjustDown) unrecorded += spent;
  }
  for (final gain in gains) {
    if (isInPeriod(gain.date, from: from, to: to)) exchangeGain += gain.amount;
  }
  return Totals(
    income: income,
    spending: spending,
    unrecorded: unrecorded,
    exchangeGain: exchangeGain,
  );
}

bool isInPeriod(CalendarDate date, {CalendarDate? from, CalendarDate? to}) =>
    (from == null || date >= from) && (to == null || date <= to);

/// Finds a category's current place after merges.
final class CategoryTree {
  CategoryTree(Iterable<Category> categories)
    : _byId = {for (final category in categories) category.id: category};

  final Map<String, Category> _byId;

  /// The category that now holds entries saved under [id].
  Category? resolve(String? id) {
    var category = _byId[id];
    final visited = <String>{};
    while (category?.mergedIntoId != null && visited.add(category!.id)) {
      category = _byId[category.mergedIntoId] ?? category;
    }
    return category;
  }

  /// The top-level category above [id], or the category itself.
  Category? topLevel(String? id) {
    final category = resolve(id);
    return category?.parentId == null
        ? category
        : resolve(category!.parentId) ?? category;
  }
}

/// Spending by category id. The key is null for entries still to be sorted.
Map<String?, Money> spendingByCategory(
  Iterable<Entry> entries,
  CategoryTree categories,
  Currency baseCurrency, {
  bool topLevelOnly = false,
}) {
  final result = <String?, Money>{};
  for (final entry in entries) {
    // Forgiven debts and corrections have their own lines in reports.
    if (entry.kind.categoryType != CategoryType.expense) continue;
    final category = topLevelOnly
        ? categories.topLevel(entry.categoryId)
        : categories.resolve(entry.categoryId);
    result[category?.id] =
        (result[category?.id] ?? Money.zero(baseCurrency)) +
        spendingOf(entry, baseCurrency);
  }
  return result;
}

/// Income by category id, in the same way as [spendingByCategory]. Debts
/// forgiven to the user have no category, and are not here.
Map<String?, Money> incomeByCategory(
  Iterable<Entry> entries,
  CategoryTree categories,
  Currency baseCurrency, {
  bool topLevelOnly = false,
}) {
  final result = <String?, Money>{};
  for (final entry in entries) {
    if (entry.kind.categoryType != CategoryType.income) continue;
    final category = topLevelOnly
        ? categories.topLevel(entry.categoryId)
        : categories.resolve(entry.categoryId);
    result[category?.id] =
        (result[category?.id] ?? Money.zero(baseCurrency)) +
        incomeOf(entry, baseCurrency);
  }
  return result;
}

/// Spending for each person, by person id.
Map<String, Money> spendingByPerson(
  Iterable<Entry> entries,
  Currency baseCurrency,
) {
  final result = <String, Money>{};
  for (final entry in entries) {
    final person = entry.personId;
    if (person == null || entry.kind.spendingSign == 0) continue;
    result[person] =
        (result[person] ?? Money.zero(baseCurrency)) +
        spendingOf(entry, baseCurrency);
  }
  return result;
}
