import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/repeats.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../../ui/problems.dart';
import 'calendar_panel.dart';
import 'due_panel.dart';
import 'schedule_form.dart';

void openSchedules(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => const SchedulesPage()),
);

/// Bills and income that come again and again.
class SchedulesPage extends ConsumerWidget {
  const SchedulesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Scaffold();
    final texts = context.texts;
    final today = CalendarDate.fromLocal(ref.read(clockProvider)());
    final next = <String, PendingItem>{};
    for (final item in ledger.waiting(until: today.addMonths(13))) {
      next.putIfAbsent(item.schedule.id, () => item);
    }
    final children = [
      DuePanel(ledger: ledger),
      _Offers(ledger: ledger, today: today),
      if (ledger.schedules.isEmpty)
        Panel(
          children: [Text(texts.schedulesHelp, textAlign: TextAlign.center)],
        )
      else
        Panel(
          title: texts.schedules,
          children: [
            for (final schedule in ledger.schedules)
              _ScheduleLine(schedule, next[schedule.id]),
          ],
        ),
      if (ledger.schedules.isNotEmpty)
        CalendarPanel(ledger: ledger, today: today),
      SizedBox(
        width: double.infinity,
        child: TextButton.icon(
          icon: const Icon(Icons.add, size: 18),
          label: Text(texts.newSchedule),
          onPressed: () => openScheduleForm(context),
        ),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(texts.schedules)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [for (final child in children) Centred(child: child)],
        ),
      ),
    );
  }
}

/// Items that came every month and are not planned yet.
class _Offers extends ConsumerWidget {
  const _Offers({required this.ledger, required this.today});

  final Ledger ledger;
  final CalendarDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final declined = ref.watch(declinedProvider).value;
    if (declined == null) return const SizedBox.shrink();
    final offers = suggestSchedules(
      ledger.entries,
      ledger.schedules,
      today: today,
      declined: declined,
    );
    if (offers.isEmpty) return const SizedBox.shrink();
    final texts = context.texts;
    return Panel(
      children: [
        Text(
          texts.scheduleOffer,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.look.muted),
        ),
        for (final entry in offers.take(3))
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  '${entry.note} · ${formatMoney(context, entry.amount)}',
                ),
              ),
              TextButton(
                onPressed: () => openScheduleForm(context, like: entry),
                child: Text(texts.add),
              ),
              TextButton(
                onPressed: () async {
                  await ref.read(actionsProvider).shortcuts.decline(entry);
                  ref.invalidate(declinedProvider);
                },
                child: Text(texts.noThanks),
              ),
            ],
          ),
      ],
    );
  }
}

class _ScheduleLine extends ConsumerWidget {
  const _ScheduleLine(this.schedule, this.next);

  final Schedule schedule;

  /// Null if it has ended.
  final PendingItem? next;

  void _open(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final next = this.next;
    showChoicesSheet(
      context,
      title: schedule.name,
      choices: [
        if (next != null) ...[
          (
            icon: Icons.check,
            label: texts.confirmNext,
            onTap: () => confirmPlanned(context, next),
          ),
          (
            icon: Icons.skip_next_outlined,
            label: texts.skipNext,
            onTap: () => skipPlanned(context, ref, next),
          ),
        ],
        (
          icon: Icons.edit_outlined,
          label: texts.edit,
          onTap: () => openScheduleForm(context, schedule: schedule),
        ),
        (
          icon: Icons.delete_outline,
          label: texts.delete,
          onTap: () async {
            final isSure = await askToConfirm(
              context,
              title: schedule.name,
              text: texts.deleteScheduleText,
              confirm: texts.delete,
            );
            if (!isSure || !context.mounted) return;
            await tryAction(
              context,
              () => ref.read(actionsProvider).schedules.delete(schedule.id),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final next = this.next;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      title: Text(schedule.name),
      subtitle: Text(
        [
          repeatText(context, schedule.every, schedule.unit),
          if (next == null)
            texts.ended
          else
            formatDate(context, next.payOn, ref.read(clockProvider)()),
          if (schedule.autoSave) texts.automatic,
        ].join(' · '),
        style: TextStyle(color: context.look.muted),
      ),
      trailing: next == null ? null : PlannedAmount(next),
      onTap: () => _open(context, ref),
    );
  }
}

/// Such as "Every month" or "Every 2 weeks".
String repeatText(BuildContext context, int every, RepeatUnit unit) {
  final texts = context.texts;
  if (every == 1) {
    return switch (unit) {
      RepeatUnit.day => texts.everyDay,
      RepeatUnit.week => texts.everyWeek,
      RepeatUnit.month => texts.everyMonth,
    };
  }
  return switch (unit) {
    RepeatUnit.day => texts.everyDays('$every'),
    RepeatUnit.week => texts.everyWeeks('$every'),
    RepeatUnit.month => texts.everyMonths('$every'),
  };
}
