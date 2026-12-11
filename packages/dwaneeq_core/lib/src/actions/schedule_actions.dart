import 'package:drift/drift.dart';

import '../data/changes.dart';
import '../data/database.dart';
import '../domain/calendar_date.dart';
import '../domain/models.dart';
import '../domain/money.dart';
import '../domain/schedules.dart';
import 'context.dart';
import 'entry_actions.dart';
import 'problems.dart';

final class ScheduleInput {
  const ScheduleInput({
    required this.name,
    required this.kind,
    required this.amount,
    required this.startOn,
    required this.unit,
    required this.walletId,
    this.every = 1,
    this.amountMode = AmountMode.average,
    this.endOn,
    this.toWalletId,
    this.categoryId,
    this.personId,
    this.autoSave = false,
  });

  final String name;
  final EntryKind kind;
  final Money amount;
  final CalendarDate startOn;
  final RepeatUnit unit;
  final String walletId;
  final int every;
  final AmountMode amountMode;
  final CalendarDate? endOn;
  final String? toWalletId;
  final String? categoryId;
  final String? personId;
  final bool autoSave;
}

final class ScheduleActions {
  const ScheduleActions(this._context, this._entries);

  final ActionContext _context;
  final EntryActions _entries;
  LocalDatabase get _db => _context.database;

  Future<String> add(ScheduleInput input) => _context.change((change) async {
    final id = newId();
    final row = await _checked(input);
    await change.insert(
      _db.schedules,
      row.copyWith(id: Value(id), createdAt: Value(change.at)),
    );
    return id;
  });

  /// If the dates change, the new ones must start after every date that was
  /// already dealt with. Otherwise paid bills would be asked for again.
  Future<void> edit(String id, ScheduleInput input) =>
      _context.change((change) async {
        final old = await _find(id);
        final row = await _checked(input);
        final areDatesNew =
            old.startOn != input.startOn ||
            old.unit != input.unit ||
            old.every != input.every;
        if (areDatesNew) {
          for (final event in await _context.read.scheduleEvents.get()) {
            if (event.scheduleId != id) continue;
            if (event.dueOn >= input.startOn ||
                event.status == ScheduleEventStatus.postponed) {
              throw const ActionRefused(ActionProblem.scheduleStartTooEarly);
            }
          }
        }
        await change.update(_db.schedules, id, row);
      });

  /// Entries it already created stay.
  Future<void> delete(String id) => _context.change((change) async {
    await _find(id);
    await change.delete(_db.schedules, id);
  });

  /// Saves the real entry for the date [dueOn].
  Future<Entry> confirm(
    String scheduleId,
    CalendarDate dueOn,
    EntryInput input,
  ) => _context.change((change) async {
    final id = await _waitingEvent(scheduleId, dueOn);
    final entry = await _entries.addForEvent(id, input);
    await _saveEvent(
      change,
      id,
      scheduleId,
      dueOn,
      ScheduleEventStatus.confirmed,
      entryId: entry.id,
    );
    return entry;
  });

  Future<void> skip(String scheduleId, CalendarDate dueOn) =>
      _context.change((change) async {
        final id = await _waitingEvent(scheduleId, dueOn);
        await _saveEvent(
          change,
          id,
          scheduleId,
          dueOn,
          ScheduleEventStatus.skipped,
        );
      });

  Future<void> postpone(
    String scheduleId,
    CalendarDate dueOn,
    CalendarDate until,
  ) => _context.change((change) async {
    final id = await _waitingEvent(scheduleId, dueOn);
    if (until <= dueOn) {
      throw const ActionRefused(ActionProblem.postponedDateWrong);
    }
    await _saveEvent(
      change,
      id,
      scheduleId,
      dueOn,
      ScheduleEventStatus.postponed,
      postponedTo: until,
    );
  });

  /// Undoes [skip] or [postpone]. A confirmed date is undone by deleting its
  /// entry.
  Future<void> reset(String scheduleId, CalendarDate dueOn) =>
      _context.change((change) async {
        final id = eventIdOf(scheduleId, '$dueOn');
        final events = await _context.read.scheduleEvents.get();
        final event = events.find((event) => event.id == id);
        if (event.status == ScheduleEventStatus.confirmed) {
          throw const ActionRefused(ActionProblem.inUse);
        }
        await change.delete(_db.scheduleEvents, id);
      });

  /// Saves the waiting dates of schedules that the user made automatic. A date
  /// that cannot be saved, for example without a rate, keeps waiting.
  Future<List<Entry>> saveAutomatic() async {
    final waiting = pendingItems(
      schedules: (await _context.read.schedules.get()).where((s) => s.autoSave),
      events: await _context.read.scheduleEvents.get(),
      entries: const [],
      until: _context.today,
    );
    final saved = <Entry>[];
    for (final item in waiting) {
      final schedule = item.schedule;
      try {
        saved.add(
          await confirm(
            schedule.id,
            item.dueOn,
            EntryInput(
              kind: schedule.kind,
              occurredOn: item.payOn,
              amount: item.expected,
              walletId: schedule.walletId,
              toWalletId: schedule.toWalletId,
              toAmount: schedule.toWalletId == null ? null : item.expected,
              categoryId: schedule.categoryId,
              personId: schedule.personId,
              note: schedule.name,
            ),
          ),
        );
      } on EntriesRefused {
        continue;
      } on ActionRefused {
        // The user dealt with it at the same moment.
        continue;
      }
    }
    return saved;
  }

  Future<Schedule> _find(String id) async =>
      (await _context.read.schedules.get()).find((s) => s.id == id);

  /// The id of the event for [dueOn], which must still be waiting.
  Future<String> _waitingEvent(String scheduleId, CalendarDate dueOn) async {
    final schedule = await _find(scheduleId);
    final id = eventIdOf(scheduleId, '$dueOn');
    final isPlanned = schedule.dueDates(until: dueOn).contains(dueOn);
    final isDone = (await _context.read.scheduleEvents.get()).any(
      (event) =>
          event.id == id && event.status != ScheduleEventStatus.postponed,
    );
    if (!isPlanned || isDone) {
      throw const ActionRefused(ActionProblem.notWaiting);
    }
    return id;
  }

  Future<void> _saveEvent(
    Change change,
    String id,
    String scheduleId,
    CalendarDate dueOn,
    ScheduleEventStatus status, {
    CalendarDate? postponedTo,
    String? entryId,
  }) => change.put(
    _db.scheduleEvents,
    id,
    ScheduleEventsCompanion.insert(
      id: id,
      createdAt: change.at,
      scheduleId: scheduleId,
      dueOn: dueOn,
      status: status,
      postponedTo: Value(postponedTo),
      entryId: Value(entryId),
    ),
  );

  Future<SchedulesCompanion> _checked(ScheduleInput input) async {
    final name = cleanName(input.name);
    final wallets = await _context.read.wallets.get();
    final wallet = wallets.find((wallet) => wallet.id == input.walletId);
    final isTransfer = input.kind == EntryKind.transfer;
    final toWallet = input.toWalletId == null
        ? null
        : wallets.find((wallet) => wallet.id == input.toWalletId);
    if (input.personId != null) {
      (await _context.read.people.get()).find((p) => p.id == input.personId);
    }
    final category = input.categoryId == null
        ? null
        : (await _context.read.categories.get()).find(
            (category) => category.id == input.categoryId,
          );
    final isKindAllowed =
        isTransfer ||
        input.kind == EntryKind.expense ||
        input.kind == EntryKind.income;
    final isConversion =
        toWallet != null && toWallet.currency != wallet.currency;
    if (!isKindAllowed ||
        !input.amount.isPositive ||
        input.amount.currency != wallet.currency ||
        isTransfer != (toWallet != null) ||
        toWallet?.id == wallet.id ||
        (category != null && category.type != input.kind.categoryType) ||
        input.every < 1 ||
        (input.endOn != null && input.endOn! < input.startOn) ||
        // A conversion's second amount is known only when it happens.
        (input.autoSave &&
            (input.amountMode != AmountMode.fixed || isConversion))) {
      throw const ActionRefused(ActionProblem.scheduleWrong);
    }
    return SchedulesCompanion(
      name: Value(name),
      kind: Value(input.kind),
      currency: Value(input.amount.currency),
      amountMinor: Value(input.amount.minor),
      amountMode: Value(input.amountMode),
      walletId: Value(input.walletId),
      toWalletId: Value(input.toWalletId),
      categoryId: Value(input.categoryId),
      personId: Value(input.personId),
      startOn: Value(input.startOn),
      everyN: Value(input.every),
      unit: Value(input.unit),
      endOn: Value(input.endOn),
      autoSave: Value(input.autoSave),
    );
  }
}
