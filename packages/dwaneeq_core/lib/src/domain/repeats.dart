import '../parsing/text.dart';
import 'calendar_date.dart';
import 'models.dart';
import 'money.dart';
import 'schedules.dart';

/// Saves something usual with one tap.
final class Shortcut {
  const Shortcut({
    required this.id,
    required this.label,
    required this.kind,
    required this.amount,
    this.walletId,
    this.categoryId,
    this.personId,
    this.isPinned = false,
  });

  final String id;

  /// Also the note of its entries.
  final String label;
  final EntryKind kind;
  final Money amount;

  /// Null uses the default wallet.
  final String? walletId;
  final String? categoryId;
  final String? personId;
  final bool isPinned;
}

/// Something the user may buy later. No money is kept for it.
final class Wish {
  const Wish({
    required this.id,
    required this.name,
    required this.price,
    this.isDone = false,
  });

  final String id;
  final String name;
  final Money price;
  final bool isDone;
}

bool _isLike(Entry entry, Shortcut shortcut) =>
    entry.kind == shortcut.kind &&
    entry.amount.currency == shortcut.amount.currency &&
    comparable(entry.note) == comparable(shortcut.label);

/// Pinned ones first, then what is usual on this weekday at this hour.
List<Shortcut> orderShortcuts(
  List<Shortcut> shortcuts,
  Iterable<Entry> entries, {
  required DateTime now,
}) {
  final today = CalendarDate.fromLocal(now);
  final recent = [
    for (final entry in entries)
      if (today.daysSince(entry.occurredOn) case >= 0 && <= 90) entry,
  ];
  int score(Shortcut shortcut) {
    var score = 0;
    for (final entry in recent.where((entry) => _isLike(entry, shortcut))) {
      final logged = entry.createdAt.toLocal();
      final apart = (logged.hour - now.hour).abs();
      final isSameHour = apart <= 2 || apart >= 22;
      score += 1;
      if (today.daysSince(entry.occurredOn) % 7 == 0) score += 2;
      if (isSameHour) score += 2;
    }
    return score;
  }

  final scores = {for (final each in shortcuts) each.id: score(each)};
  final indexed = shortcuts.indexed.toList()
    ..sort((a, b) {
      if (a.$2.isPinned != b.$2.isPinned) return a.$2.isPinned ? -1 : 1;
      final byScore = scores[b.$2.id]!.compareTo(scores[a.$2.id]!);
      return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
    });
  return [for (final (_, shortcut) in indexed) shortcut];
}

/// What identifies a repeated item. Also used to remember a "no".
String repeatKey(Entry entry) => [
  entry.kind.name,
  entry.amount.currency.code,
  comparable(entry.note),
].join('|');

Map<String, List<Entry>> _repeats(Iterable<Entry> entries) {
  final found = <String, List<Entry>>{};
  for (final entry in entries) {
    final isUsable =
        (entry.kind == EntryKind.expense || entry.kind == EntryKind.income) &&
        entry.groupId == null &&
        entry.scheduleEventId == null &&
        entry.note.trim().isNotEmpty;
    if (isUsable) (found[repeatKey(entry)] ??= []).add(entry);
  }
  return found;
}

/// The latest entry of an item that was logged 3 times in 30 days and has no
/// shortcut. The one logged most comes first.
Entry? suggestShortcut(
  Iterable<Entry> entries,
  List<Shortcut> shortcuts, {
  required CalendarDate today,
  Set<String> declined = const {},
}) {
  final recent = entries.where(
    (entry) => entry.walletId != null && today.daysSince(entry.occurredOn) < 30,
  );
  Entry? best;
  var most = 2;
  for (final MapEntry(:key, value: items) in _repeats(recent).entries) {
    if (items.length <= most || declined.contains(key)) continue;
    final last = items.last;
    if (shortcuts.any((shortcut) => _isLike(last, shortcut))) continue;
    most = items.length;
    best = last;
  }
  return best;
}

/// Items that came once in each of the last 3 months on about the same day,
/// and are not planned yet. The latest entry of each is returned.
List<Entry> suggestSchedules(
  Iterable<Entry> entries,
  List<Schedule> schedules, {
  required CalendarDate today,
  Set<String> declined = const {},
}) {
  const mostDaysApart = 5;
  final from = today.addMonths(-3).firstOfMonth;
  final recent = entries.where(
    (entry) => entry.walletId != null && entry.occurredOn >= from,
  );
  final planned = {for (final each in schedules) comparable(each.name)};
  return [
    for (final MapEntry(:key, value: items) in _repeats(recent).entries)
      if (!declined.contains(key) &&
          !planned.contains(comparable(items.last.note)) &&
          _isMonthly(items, today, mostDaysApart))
        items.last,
  ];
}

bool _isMonthly(List<Entry> items, CalendarDate today, int mostDaysApart) {
  final months = {
    for (final entry in items) entry.occurredOn.firstOfMonth: entry.occurredOn,
  };
  // This month's may still be coming.
  if (months.length != items.length || months.length < 3) return false;
  final newest = items.last.occurredOn.firstOfMonth;
  if (newest < today.addMonths(-1).firstOfMonth) return false;
  final days = [for (final date in months.values) date.day]..sort();
  return days.last - days.first <= mostDaysApart;
}

typedef PriceChange = ({CalendarDate date, Money price});

/// The price of each item that was bought at least 3 times, each time it
/// changed, oldest first. The item bought most comes first.
List<({String name, int count, List<PriceChange> prices})> priceHistory(
  Iterable<Entry> entries,
) {
  final result = [
    for (final items in _repeats(
      entries.where((entry) => entry.kind == EntryKind.expense),
    ).values)
      if (items.length >= 3)
        (
          name: items.last.note,
          count: items.length,
          prices: [
            for (final (index, entry) in items.indexed)
              if (index == 0 || items[index - 1].amount != entry.amount)
                (date: entry.occurredOn, price: entry.amount),
          ],
        ),
  ];
  return result..sort((a, b) => b.count.compareTo(a.count));
}

/// Foreign money changed to base currency, in one wallet.
typedef ConversionSummary = ({
  String toWalletId,
  Currency from,
  int count,
  Money sent,
  Money arrived,

  /// What [sent] was worth at the market rate of each day. Null if a rate is
  /// not known.
  Money? atMarket,
});

List<ConversionSummary> summariseConversions(
  Iterable<Entry> entries,
  Currency baseCurrency,
) {
  final result = <(String, Currency), ConversionSummary>{};
  for (final entry in entries) {
    final arrived = entry.toAmount;
    if (entry.kind != EntryKind.transfer ||
        entry.walletId == null ||
        entry.amount.currency == baseCurrency ||
        arrived?.currency != baseCurrency) {
      continue;
    }
    final key = (entry.toWalletId!, entry.amount.currency);
    final old = result[key];
    final market = entry.rate?.convert(entry.amount, baseCurrency);
    final oldMarket = old == null ? Money.zero(baseCurrency) : old.atMarket;
    result[key] = (
      toWalletId: key.$1,
      from: key.$2,
      count: (old?.count ?? 0) + 1,
      sent: (old?.sent ?? Money.zero(key.$2)) + entry.amount,
      arrived: (old?.arrived ?? Money.zero(baseCurrency)) + arrived!,
      atMarket: market == null || oldMarket == null ? null : oldMarket + market,
    );
  }
  return result.values.toList()..sort((a, b) => b.count.compareTo(a.count));
}
