import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/appearance.dart';
import '../../data/ledger.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/panels.dart';
import '../entry/entry_draft.dart';
import '../entry/entry_editor.dart';
import '../entry/entry_tile.dart';
import '../schedule/due_panel.dart';
import 'night_question.dart';
import 'notes_form.dart';
import 'shortcuts_panel.dart';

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
      final day = _draft?.date;
      _draft = _newDraft();
      if (day != null) _draft!.date = day;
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
  )..date = nightDay(ref);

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
    final writesNotes = ref.watch(
      appearanceProvider.select((appearance) => appearance.writesNotes),
    );
    final above = [
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Center(
          child: Choices<bool>(
            items: const [false, true],
            labelOf: (notes) => notes ? texts.asNotes : texts.withForm,
            selected: writesNotes,
            onSelected: (notes) => ref
                .read(appearanceProvider.notifier)
                .choose(writesNotes: notes),
          ),
        ),
      ),
      NightQuestion(
        onAnswer: (day) => setState(() {
          if (day != today) draft.date ??= day;
        }),
      ),
      DuePanel(ledger: ledger, most: 2),
      ShortcutsPanel(ledger: ledger),
    ];
    final below = [
      Panel(
        title: todays.isEmpty ? texts.nothingToday : texts.todaysEntries,
        children: [
          if (todays.isNotEmpty) EntryRows(groups: todays, ledger: ledger),
        ],
      ),
    ];
    if (writesNotes) {
      return PageBody(
        title: texts.addTitle,
        children: [...above, const NotesForm(), ...below],
      );
    }
    return EntryEditor(
      // A new draft starts with empty fields.
      key: ObjectKey(draft),
      draft: draft,
      onSaved: _onSaved,
      title: texts.addTitle,
      onClear: () => setState(() => _draft = _newDraft()),
      above: above,
      below: below,
    );
  }
}
