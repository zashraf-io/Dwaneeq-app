import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import 'entry_draft.dart';
import 'entry_editor.dart';

/// Entries that were saved together are shown as one, newest first.
List<List<Entry>> groupsOf(Iterable<Entry> entries) {
  final groups = <String, List<Entry>>{};
  for (final entry in entries) {
    (groups[entry.groupId ?? entry.id] ??= []).add(entry);
  }
  return groups.values.toList().reversed.toList();
}

/// Entries as the striped rows of a table.
class EntryRows extends StatelessWidget {
  const EntryRows({
    super.key,
    required this.groups,
    required this.ledger,
    this.showsDate = false,
    this.selected = const {},
    this.onSelect,
  });

  final List<List<Entry>> groups;
  final Ledger ledger;
  final bool showsDate;

  /// The first entry id of every selected group.
  final Set<String> selected;

  /// Adds or removes a group. Null if this list has no selection.
  final ValueChanged<List<Entry>>? onSelect;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(Look.corner),
    child: Column(
      children: [
        for (final (index, group) in groups.indexed)
          EntryTile(
            group: group,
            ledger: ledger,
            isStriped: index.isEven,
            showsDate: showsDate,
            isSelected: selected.contains(group.first.id),
            onTap: selected.isEmpty ? null : () => onSelect!(group),
            onLongPress: onSelect == null ? null : () => onSelect!(group),
          ),
      ],
    ),
  );
}

class EntryTile extends StatelessWidget {
  const EntryTile({
    super.key,
    required this.group,
    required this.ledger,
    this.isStriped = false,
    this.showsDate = false,
    this.isSelected = false,
    this.onTap,
    this.onLongPress,
  });

  final List<Entry> group;
  final Ledger ledger;
  final bool isStriped;
  final bool showsDate;
  final bool isSelected;

  /// Null opens the entry.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final look = context.look;
    final main = group.firstWhere(
      (entry) => entry.kind == EntryKind.transfer,
      orElse: () => group.first,
    );
    final given = group.length == 1
        ? null
        : group.where((entry) => entry.kind == EntryKind.given).firstOrNull;
    final isShared = given != null && main.kind == EntryKind.expense;
    final fee = main.kind == EntryKind.transfer && group.length > 1
        ? group.last
        : null;

    final category = ledger.categoryName(main.categoryId);
    final title = switch (main.kind) {
      EntryKind.expense ||
      EntryKind.income ||
      EntryKind.refund => category ?? texts.unsorted,
      EntryKind.transfer => texts.transfer,
      EntryKind.given => texts.given,
      EntryKind.received => texts.received,
      EntryKind.forgivenByMe => texts.forgivenByMe,
      EntryKind.forgivenToMe => texts.forgivenToMe,
      EntryKind.adjustDown => texts.unrecorded,
      EntryKind.adjustUp => texts.correction,
    };
    final wallet = ledger.walletsById[main.walletId]?.name;
    final details = [
      if (showsDate) '\u2066${main.occurredOn}\u2069',
      if (main.kind == EntryKind.refund) texts.refund,
      if (main.note.isNotEmpty) main.note,
      ?ledger.peopleById[(given ?? main).personId]?.name,
      if (isShared) texts.ofWhichMine(formatMoney(context, main.amount)),
      if (main.kind == EntryKind.transfer)
        '$wallet ${context.isArabic ? '←' : '→'} '
            '${ledger.walletsById[main.toWalletId]?.name}'
      else
        ?wallet,
      if (main.toAmount != null && main.toAmount != main.amount)
        formatMoney(context, main.toAmount!),
      if (fee != null) texts.withFee(formatMoney(context, fee.amount)),
    ].join(' · ');

    final isIn = main.kind.walletSign > 0;
    final hasSign =
        main.kind.walletSign != 0 && main.kind != EntryKind.transfer;
    final icon = switch (main.kind) {
      EntryKind.transfer => Icons.swap_horiz,
      EntryKind.refund => Icons.undo,
      EntryKind.forgivenByMe ||
      EntryKind.forgivenToMe => Icons.handshake_outlined,
      EntryKind.adjustDown || EntryKind.adjustUp => Icons.balance,
      _ when isIn => Icons.south_west,
      _ => Icons.north_east,
    };
    final colour = !hasSign ? look.text : (isIn ? look.good : look.bad);
    return Material(
      color: isSelected
          ? look.chosen.withValues(alpha: 0.28)
          : (isStriped ? look.tile : look.panel),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        selected: isSelected,
        leading: Icon(
          isSelected ? Icons.check_circle : icon,
          size: 20,
          color: isSelected ? look.text : colour,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: look.text,
          ),
        ),
        subtitle: details.isEmpty
            ? null
            : Text(details, style: TextStyle(fontSize: 13, color: look.muted)),
        trailing: Text(
          formatMoney(
            context,
            isShared ? main.amount + given.amount : main.amount,
            sign: !hasSign ? '' : (isIn ? '+' : '-'),
          ),
          style: TextStyle(
            fontSize: 15,
            color: colour,
            fontWeight: FontWeight.w700,
          ),
        ),
        onLongPress: onLongPress,
        onTap:
            onTap ??
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => EntryPage(group: group, ledger: ledger),
              ),
            ),
      ),
    );
  }
}

/// Keeps a message off the buttons at the bottom.
const aboveButtons = EdgeInsets.fromLTRB(16, 0, 16, 80);

/// Shows "Saved" or "Deleted" with a way back.
void showUndo(
  ScaffoldMessengerState messenger, {
  required String message,
  required String undoLabel,
  required Future<void> Function() undo,
}) {
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        behavior: SnackBarBehavior.floating,
        margin: aboveButtons,
        action: SnackBarAction(label: undoLabel, onPressed: undo),
      ),
    );
}

/// Changes or deletes one saved entry or group.
class EntryPage extends ConsumerStatefulWidget {
  const EntryPage({super.key, required this.group, required this.ledger});

  final List<Entry> group;
  final Ledger ledger;

  @override
  ConsumerState<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends ConsumerState<EntryPage> {
  late final _draft = EntryDraft.of(widget.group, widget.ledger);

  Future<void> _delete() async {
    final texts = context.texts;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final entries = ref.read(actionsProvider).entries;
    final id = widget.group.first.id;
    await entries.delete(id);
    navigator.pop();
    showUndo(
      messenger,
      message: texts.deleted,
      undoLabel: texts.undo,
      undo: () => entries.restore(id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final draft = _draft;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.texts.edit),
        actions: [
          IconButton(
            tooltip: context.texts.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: _delete,
          ),
        ],
      ),
      body: SafeArea(
        child: draft == null
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(context.texts.cannotEdit),
              )
            : EntryEditor(
                draft: draft,
                editedId: widget.group.first.id,
                below: [
                  if (draft.isReportOnly) Text(context.texts.onlyInReports),
                ],
                onSaved: (_) => Navigator.pop(context),
              ),
      ),
    );
  }
}
