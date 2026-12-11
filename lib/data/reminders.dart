import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/texts.dart';
import 'ledger.dart';

/// One notification at a time of this device.
typedef Reminder = ({DateTime at, String title, String text});

/// The notifications of the device.
abstract interface class Notifications {
  /// Asks the user to allow them. Returns whether they are allowed.
  Future<bool> ask();

  /// Plans exactly [reminders] and forgets all earlier ones.
  Future<void> replace(List<Reminder> reminders);
}

/// Null where there are none, such as in tests.
final notificationsProvider = Provider<Notifications?>((ref) => null);

/// The evenings that are planned ahead, or null while loading.
///
/// A notification cannot look into the data when it appears. So its text is
/// planned again whenever the data changes.
final remindersProvider = Provider<List<Reminder>?>((ref) {
  final ledger = ref.watch(ledgerProvider);
  final profile = ref.watch(profileProvider).value;
  if (ledger == null || profile == null) return null;
  return planReminders(
    ledger,
    time: profile.reminderTime,
    texts: lookupTexts(Locale(profile.language)),
    now: ref.watch(clockProvider)(),
  );
});

/// [time] is `hh:mm`, or null if the user wants no reminder. The text has no
/// amounts, because others can see it on a locked phone.
List<Reminder> planReminders(
  Ledger ledger, {
  required String? time,
  required Texts texts,
  required DateTime now,
  int days = 14,
}) {
  if (time == null) return const [];
  final [hour, minute] = time.split(':').map(int.parse).toList();
  final today = CalendarDate.fromLocal(now);
  final reminders = <Reminder>[];
  for (var ahead = 0; ahead < days; ahead++) {
    final day = today.addDays(ahead);
    final at = DateTime(day.year, day.month, day.day, hour, minute);
    if (!at.isAfter(now)) continue;
    final logged = ledger.entries.reversed
        .skipWhile((entry) => entry.occurredOn > day)
        .takeWhile((entry) => entry.occurredOn == day);
    final missing = missingUsuals(
      entries: ledger.entries,
      categories: ledger.tree,
      day: day,
    ).map(ledger.categoryName).nonNulls;
    final due = {
      for (final item in ledger.waiting(until: day)) item.schedule.name,
    };
    reminders.add((
      at: at,
      title: texts.reminderTitle,
      text: [
        if (logged.isEmpty)
          texts.reminderNothing
        else
          texts.reminderLogged('${logged.length}'),
        if (missing.isNotEmpty) texts.reminderMissing(missing.join('، ')),
        if (due.isNotEmpty) texts.reminderDue(due.join('، ')),
      ].join('\n'),
    ));
  }
  return reminders;
}
