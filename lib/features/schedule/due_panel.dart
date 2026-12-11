import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../../ui/problems.dart';
import '../entry/entry_draft.dart';
import '../entry/entry_editor.dart';
import '../entry/entry_tile.dart';
import 'schedules_page.dart';

/// The planned dates that have come. Takes no space if there are none.
class DuePanel extends ConsumerWidget {
  const DuePanel({super.key, required this.ledger, this.most});

  final Ledger ledger;

  /// How many are shown before a link to all of them.
  final int? most;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final today = CalendarDate.fromLocal(ref.read(clockProvider)());
    final due = ledger.waiting(until: today);
    if (due.isEmpty) return const SizedBox.shrink();
    final shown = due.take(most ?? due.length).toList();
    final hidden = due.length - shown.length;
    return Panel(
      title: texts.dueTitle,
      children: [
        for (final (index, item) in shown.indexed) ...[
          if (index > 0) const Divider(height: 24),
          _DueItem(item: item, today: today),
        ],
        if (hidden > 0) ...[
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => openSchedules(context),
            child: Text(texts.moreDue('$hidden')),
          ),
        ],
      ],
    );
  }
}

class _DueItem extends ConsumerWidget {
  const _DueItem({required this.item, required this.today});

  final PendingItem item;
  final CalendarDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final isLate = item.payOn < today;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.schedule.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    formatDate(context, item.payOn, ref.read(clockProvider)()),
                    style: TextStyle(
                      fontSize: 13,
                      color: isLate ? context.look.bad : context.look.muted,
                    ),
                  ),
                ],
              ),
            ),
            PlannedAmount(item),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => confirmPlanned(context, item),
                child: Text(texts.confirm),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: () => postponePlanned(context, ref, item),
                child: Text(texts.postpone),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: () => skipPlanned(context, ref, item),
                child: Text(texts.skip),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// What is expected. `≈` shows that it is not known exactly.
class PlannedAmount extends StatelessWidget {
  const PlannedAmount(this.item, {super.key});

  final PendingItem item;

  @override
  Widget build(BuildContext context) {
    final schedule = item.schedule;
    final look = context.look;
    final isExact = schedule.amountMode == AmountMode.fixed;
    return Text(
      '${isExact ? '' : '≈ '}${formatMoney(context, item.expected)}',
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: switch (schedule.kind) {
          EntryKind.income => look.good,
          EntryKind.expense => look.bad,
          _ => look.text,
        },
      ),
    );
  }
}

/// Opens the entry form with everything filled in, so the real amount and day
/// can be given.
void confirmPlanned(BuildContext context, PendingItem item) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => _ConfirmPage(item)),
);

Future<void> postponePlanned(
  BuildContext context,
  WidgetRef ref,
  PendingItem item,
) async {
  final today = CalendarDate.fromLocal(ref.read(clockProvider)());
  final earliest = (item.dueOn < today ? today : item.dueOn).addDays(1);
  final until = await pickDate(
    context,
    shown: earliest,
    first: earliest,
    last: earliest.addDays(365),
  );
  if (until == null || !context.mounted) return;
  await _change(
    context,
    ref,
    item,
    (schedules) => schedules.postpone(item.schedule.id, item.dueOn, until),
    context.texts.postponed,
  );
}

Future<void> skipPlanned(
  BuildContext context,
  WidgetRef ref,
  PendingItem item,
) => _change(
  context,
  ref,
  item,
  (schedules) => schedules.skip(item.schedule.id, item.dueOn),
  context.texts.skipped,
);

Future<void> _change(
  BuildContext context,
  WidgetRef ref,
  PendingItem item,
  Future<void> Function(ScheduleActions schedules) change,
  String message,
) {
  final messenger = ScaffoldMessenger.of(context);
  final undoLabel = context.texts.undo;
  final schedules = ref.read(actionsProvider).schedules;
  return tryAction(context, () async {
    await change(schedules);
    showUndo(
      messenger,
      message: message,
      undoLabel: undoLabel,
      undo: () async {
        await schedules.reset(item.schedule.id, item.dueOn);
        // It may have been postponed before.
        if (item.payOn > item.dueOn) {
          await schedules.postpone(item.schedule.id, item.dueOn, item.payOn);
        }
      },
    );
  });
}

class _ConfirmPage extends ConsumerStatefulWidget {
  const _ConfirmPage(this.item);

  final PendingItem item;

  @override
  ConsumerState<_ConfirmPage> createState() => _ConfirmPageState();
}

class _ConfirmPageState extends ConsumerState<_ConfirmPage> {
  late final _draft = EntryDraft.ofPlanned(
    widget.item,
    today: CalendarDate.fromLocal(ref.read(clockProvider)()),
  );

  void _onSaved(List<Entry> saved) {
    final texts = context.texts;
    final actions = ref.read(actionsProvider);
    final item = widget.item;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    showUndo(
      messenger,
      message: texts.saved,
      undoLabel: texts.undo,
      undo: () async {
        await actions.entries.delete(saved.first.id);
        // Deleting an automatic one skips its date.
        if (item.schedule.autoSave) {
          await actions.schedules.reset(item.schedule.id, item.dueOn);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(title: Text(item.schedule.name)),
      body: SafeArea(
        child: EntryEditor(
          draft: _draft,
          saveLabel: context.texts.confirm,
          save: (inputs) async => [
            await ref
                .read(actionsProvider)
                .schedules
                .confirm(item.schedule.id, item.dueOn, inputs.single),
          ],
          onSaved: _onSaved,
        ),
      ),
    );
  }
}
