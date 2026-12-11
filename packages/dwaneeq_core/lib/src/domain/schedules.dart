import 'calendar_date.dart';
import 'models.dart';
import 'money.dart';

enum RepeatUnit { day, week, month }

enum AmountMode { fixed, last, average }

final class Schedule {
  Schedule({
    required this.id,
    required this.name,
    required this.kind,
    required this.amount,
    required this.startOn,
    required this.unit,
    this.every = 1,
    this.amountMode = AmountMode.average,
    this.endOn,
    this.walletId,
    this.toWalletId,
    this.categoryId,
    this.personId,
    this.autoSave = false,
  }) {
    if (every < 1) throw ArgumentError.value(every, 'every');
    if (autoSave && amountMode != AmountMode.fixed) {
      throw ArgumentError('Only fixed amounts can be saved automatically');
    }
  }

  final String id;
  final String name;
  final EntryKind kind;

  /// The amount typed by the user.
  final Money amount;
  final AmountMode amountMode;
  final CalendarDate startOn;
  final int every;
  final RepeatUnit unit;
  final CalendarDate? endOn;
  final String? walletId;
  final String? toWalletId;
  final String? categoryId;
  final String? personId;
  final bool autoSave;

  /// The planned dates from the start up to and including [until].
  Iterable<CalendarDate> dueDates({required CalendarDate until}) sync* {
    for (var step = 0; ; step++) {
      // Counting from the start keeps day 31 from drifting to day 28.
      final due = switch (unit) {
        RepeatUnit.day => startOn.addDays(step * every),
        RepeatUnit.week => startOn.addDays(step * every * 7),
        RepeatUnit.month => startOn.addMonths(step * every),
      };
      if (due > until || (endOn != null && due > endOn!)) return;
      yield due;
    }
  }

  /// [realAmounts] are the confirmed amounts, oldest first.
  Money expectedAmount(List<Money> realAmounts) {
    if (realAmounts.isEmpty || amountMode == AmountMode.fixed) return amount;
    if (amountMode == AmountMode.last) return realAmounts.last;
    final recent = realAmounts.length <= 3
        ? realAmounts
        : realAmounts.sublist(realAmounts.length - 3);
    final sum = recent.reduce((a, b) => a + b);
    return Money((sum.minor / recent.length).round(), sum.currency);
  }
}

enum ScheduleEventStatus { confirmed, skipped, postponed }

/// What the user did with one planned date.
final class ScheduleEvent {
  ScheduleEvent({
    required this.id,
    required this.scheduleId,
    required this.dueOn,
    required this.status,
    this.postponedTo,
    this.entryId,
  }) {
    if ((status == ScheduleEventStatus.postponed) != (postponedTo != null)) {
      throw ArgumentError('Only a postponed event has a new date');
    }
  }

  final String id;
  final String scheduleId;
  final CalendarDate dueOn;
  final ScheduleEventStatus status;
  final CalendarDate? postponedTo;
  final String? entryId;
}

/// A planned item that is not confirmed or skipped yet.
final class PendingItem {
  const PendingItem(this.schedule, this.dueOn, this.payOn, this.expected);

  final Schedule schedule;

  /// The original date, which identifies the item.
  final CalendarDate dueOn;

  /// The date it is expected now. Later than [dueOn] if postponed.
  final CalendarDate payOn;
  final Money expected;
}

/// Everything waiting up to [until], earliest first.
List<PendingItem> pendingItems({
  required Iterable<Schedule> schedules,
  required Iterable<ScheduleEvent> events,
  required Iterable<Entry> entries,
  required CalendarDate until,
}) {
  final eventsByDate = {
    for (final event in events) (event.scheduleId, event.dueOn): event,
  };
  final scheduleOfEvent = {
    for (final event in events) event.id: event.scheduleId,
  };
  final confirmed = <String, List<Money>>{};
  for (final entry in entries.toList()..sort(Entry.byTime)) {
    final schedule = scheduleOfEvent[entry.scheduleEventId];
    if (schedule != null) (confirmed[schedule] ??= []).add(entry.amount);
  }

  final result = <PendingItem>[];
  for (final schedule in schedules) {
    final expected = schedule.expectedAmount([
      // A wallet change can leave older amounts in another currency.
      ...?confirmed[schedule.id]?.where(
        (amount) => amount.currency == schedule.amount.currency,
      ),
    ]);
    for (final due in schedule.dueDates(until: until)) {
      final event = eventsByDate[(schedule.id, due)];
      if (event != null && event.status != ScheduleEventStatus.postponed) {
        continue;
      }
      final payOn = event?.postponedTo ?? due;
      if (payOn <= until) {
        result.add(PendingItem(schedule, due, payOn, expected));
      }
    }
  }
  result.sort((a, b) => a.payOn.compareTo(b.payOn));
  return result;
}
