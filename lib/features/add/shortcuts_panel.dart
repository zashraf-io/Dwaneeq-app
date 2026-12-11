import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/repeats.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../../ui/problems.dart';
import '../entry/entry_tile.dart';

/// Saves the shortcut's entry for today, with a way back.
Future<void> useShortcut(
  ScaffoldMessengerState messenger,
  WidgetRef ref,
  Shortcut shortcut, {
  Money? amount,
}) async {
  final texts = messenger.context.texts;
  final actions = ref.read(actionsProvider);
  try {
    final saved = await actions.shortcuts.use(shortcut.id, amount: amount);
    showUndo(
      messenger,
      message: '${texts.saved}: ${shortcut.label}',
      undoLabel: texts.undo,
      undo: () => actions.entries.delete(saved.id),
    );
  } on EntriesRefused {
    // For example, its wallet is hidden now.
    messenger.showSnackBar(SnackBar(content: Text(texts.problemOther)));
  }
}

/// What the user logs often, as buttons.
class ShortcutsPanel extends ConsumerWidget {
  const ShortcutsPanel({super.key, required this.ledger});

  final Ledger ledger;

  static const _most = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final now = ref.read(clockProvider)();
    final shortcuts = ref.watch(shortcutsProvider).value;
    final declined = ref.watch(declinedProvider).value;
    if (shortcuts == null || declined == null) return const SizedBox.shrink();
    final offer = suggestShortcut(
      ledger.entries,
      shortcuts,
      today: CalendarDate.fromLocal(now),
      declined: declined,
    );
    if (shortcuts.isEmpty && offer == null) return const SizedBox.shrink();
    final actions = ref.read(actionsProvider).shortcuts;
    final help = TextStyle(fontSize: 13, color: context.look.muted);

    return Panel(
      title: texts.shortcuts,
      children: [
        if (shortcuts.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final shortcut in orderShortcuts(
                shortcuts,
                ledger.entries,
                now: now,
              ).take(_most))
                ChoiceButton(
                  icon: shortcut.isPinned ? Icons.push_pin_outlined : null,
                  label:
                      '${shortcut.label}  '
                      '${formatMoney(context, shortcut.amount)}',
                  isChosen: false,
                  onTap: () =>
                      useShortcut(ScaffoldMessenger.of(context), ref, shortcut),
                  onLongPress: () => _open(context, ref, shortcut),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(texts.shortcutsHelp, textAlign: TextAlign.center, style: help),
        ],
        if (offer != null) ...[
          if (shortcuts.isNotEmpty) const Divider(height: 24),
          Text(
            texts.shortcutOffer(offer.note),
            textAlign: TextAlign.center,
            style: help,
          ),
          const SizedBox(height: 8),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => actions.addFrom(offer),
                  child: Text(texts.shortcutMake, textAlign: TextAlign.center),
                ),
              ),
              TextButton(
                onPressed: () async {
                  await actions.decline(offer);
                  ref.invalidate(declinedProvider);
                },
                child: Text(texts.noThanks),
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _open(BuildContext context, WidgetRef ref, Shortcut shortcut) {
    final texts = context.texts;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(actionsProvider).shortcuts;
    Future<Money?> askAmount(String title) => askForAmount(
      context,
      title: '${shortcut.label} · $title',
      initial: shortcut.amount,
    );
    showChoicesSheet(
      context,
      title: shortcut.label,
      choices: [
        (
          icon: Icons.add,
          label: texts.shortcutAmountOnce,
          onTap: () async {
            final amount = await askAmount(texts.amount);
            if (amount == null) return;
            await useShortcut(messenger, ref, shortcut, amount: amount);
          },
        ),
        (
          icon: Icons.edit_outlined,
          label: texts.shortcutAmount,
          onTap: () async {
            final amount = await askAmount(texts.amount);
            if (amount != null) await actions.setAmount(shortcut.id, amount);
          },
        ),
        (
          icon: Icons.push_pin_outlined,
          label: shortcut.isPinned ? texts.shortcutUnpin : texts.shortcutPin,
          onTap: () => actions.pin(shortcut.id, isPinned: !shortcut.isPinned),
        ),
        (
          icon: Icons.delete_outline,
          label: texts.delete,
          onTap: () => actions.delete(shortcut.id),
        ),
      ],
    );
  }
}
