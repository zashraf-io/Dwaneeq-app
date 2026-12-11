import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/format.dart';
import '../../ui/panels.dart';
import '../entry/entry_draft.dart';
import '../entry/entry_editor.dart';
import '../entry/entry_tile.dart';
import '../schedule/due_panel.dart';

class AddScreen extends ConsumerStatefulWidget {
  const AddScreen({super.key});

  @override
  ConsumerState<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends ConsumerState<AddScreen> {
  EntryDraft? _draft;

  void _onSaved(List<Entry> saved) {
    final texts = context.texts;
    final entries = ref.read(actionsProvider).entries;
    FocusScope.of(context).unfocus();
    setState(() {
      // Yesterday's purchases are usually logged one after the other.
      _draft = _newDraft()..date = _draft?.date;
    });
    showUndo(
      ScaffoldMessenger.of(context),
      message: texts.saved,
      undoLabel: texts.undo,
      undo: () => entries.delete(saved.first.id),
    );
  }

  EntryDraft _newDraft() => EntryDraft(
    walletId: ref
        .read(ledgerProvider)
        ?.wallets
        .where((wallet) => wallet.isDefault)
        .firstOrNull
        ?.id,
  );

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Center(child: CircularProgressIndicator());
    final texts = context.texts;
    final draft = _draft ??= _newDraft();
    final today = CalendarDate.fromLocal(ref.read(clockProvider)());
    final todays = groupsOf(
      ledger.entries.reversed
          .takeWhile((entry) => entry.occurredOn >= today)
          .toList()
          .reversed,
    );
    return EntryEditor(
      // A new draft starts with empty fields.
      key: ObjectKey(draft),
      draft: draft,
      onSaved: _onSaved,
      title: texts.addTitle,
      onClear: () => setState(() => _draft = _newDraft()),
      above: [DuePanel(ledger: ledger, most: 2)],
      below: [
        Panel(
          title: todays.isEmpty ? texts.nothingToday : texts.todaysEntries,
          children: [
            if (todays.isNotEmpty) EntryRows(groups: todays, ledger: ledger),
          ],
        ),
      ],
    );
  }
}
