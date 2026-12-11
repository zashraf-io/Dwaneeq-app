import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../entry/entry_draft.dart';
import '../entry/entry_editor.dart';
import '../entry/entry_tile.dart';
import '../entry/rate_field.dart';

/// One line of the notes and the entry that it becomes.
final class NoteCard {
  NoteCard(this.line, this.draft, {required this.isRepeated});

  NoteLine line;
  EntryDraft draft;

  /// Something very similar is already saved.
  bool isRepeated;

  /// The user looked at it.
  bool isChecked = false;

  /// What saving found missing.
  bool isIncomplete = false;

  bool get needsCheck =>
      isIncomplete || (!isChecked && (line.doubts.isNotEmpty || isRepeated));
}

/// What was read from the notes. All of it is saved, or nothing.
///
/// Returns true if it was saved.
class NotesPage extends ConsumerStatefulWidget {
  const NotesPage({
    super.key,
    required this.text,
    required this.isReportOnly,
    this.dayWithoutDate,
  });

  final String text;
  final bool isReportOnly;

  /// For lines without a date above them. Null is today.
  final CalendarDate? dayWithoutDate;

  @override
  ConsumerState<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends ConsumerState<NotesPage> {
  late final NoteReader _reader;
  late final List<NoteCard> _cards;
  bool _showsOnlyChecks = false;
  bool _isSaving = false;

  CalendarDate get _today => CalendarDate.fromLocal(ref.read(clockProvider)());

  @override
  void initState() {
    super.initState();
    final ledger = ref.read(ledgerProvider)!;
    _reader = NoteReader(
      today: _today,
      baseCurrency: ledger.base,
      wallets: ledger.wallets,
      categories: ledger.tree,
      allCategories: ledger.categories,
      people: ledger.people,
      entries: ledger.entries,
      isReportOnly: widget.isReportOnly,
    );
    _cards = [
      for (final line in _reader.read(widget.text)) _cardOf(line, ledger),
    ];
  }

  NoteCard _cardOf(NoteLine line, Ledger ledger) {
    final draft = EntryDraft.ofNote(
      line,
      isReportOnly: widget.isReportOnly,
      dayWithoutDate: widget.dayWithoutDate,
    );
    var isRepeated = false;
    try {
      isRepeated = ledger.hasLike(_build(draft, ledger).first);
    } on DraftIncomplete {
      // Without an amount it is like nothing.
    }
    return NoteCard(line, draft, isRepeated: isRepeated);
  }

  List<EntryInput> _build(EntryDraft draft, Ledger ledger) =>
      draft.build(ledger, today: _today, feeNote: '');

  void _correct(NoteCard card) => setState(() {
    final corrected = _cardOf(
      _reader.corrected(card.line),
      ref.read(ledgerProvider)!,
    );
    card
      ..line = corrected.line
      ..draft = corrected.draft
      ..isRepeated = corrected.isRepeated;
  });

  Future<void> _edit(NoteCard card) async {
    final result = await Navigator.push<_Edited>(
      context,
      MaterialPageRoute(builder: (_) => _NotePage(card)),
    );
    if (!mounted) return;
    setState(() {
      if (result == _Edited.removed) {
        _cards.remove(card);
      } else if (result == _Edited.changed) {
        card
          ..isChecked = true
          ..isIncomplete = false;
        _alsoForSameWords(card);
      }
    });
  }

  /// The same note is usually written many times, and is fixed only once.
  void _alsoForSameWords(NoteCard card) {
    final draft = card.draft;
    if (draft.categoryId == null) return;
    final words = wordsOf(card.line.note).join(' ');
    if (words.isEmpty) return;
    for (final other in _cards) {
      if (other.draft.categoryId == null &&
          other.draft.kind == draft.kind &&
          wordsOf(other.line.note).join(' ') == words) {
        other.draft.categoryId = draft.categoryId;
      }
    }
  }

  Future<void> _save(Ledger ledger) async {
    if (_isSaving || _cards.isEmpty) return;
    final texts = context.texts;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    void tell(String text) => messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          margin: aboveButtons,
        ),
      );

    final actions = ref.read(actionsProvider);
    final List<List<Entry>> saved;
    setState(() => _isSaving = true);
    try {
      final all = <List<EntryInput>>[];
      for (final card in _cards) {
        final draft = card.draft;
        try {
          all.add(draft.build(ledger, today: _today, feeNote: texts.feeNote));
          card.isIncomplete =
              draft.needsRate(ledger) &&
              draft.rateText.trim().isEmpty &&
              await rateWithoutTyping(ref, (
                    currency: draft.currencyIn(ledger),
                    base: ledger.base,
                    date: draft.date ?? _today,
                  )) ==
                  null;
        } on DraftIncomplete {
          card.isIncomplete = true;
        }
      }
      final left = _cards.where((card) => card.needsCheck).length;
      if (left > 0) {
        if (mounted) setState(() => _showsOnlyChecks = true);
        tell(texts.checkFirst('$left'));
        return;
      }
      saved = await actions.entries.addAll(all, isHistory: widget.isReportOnly);
    } on EntriesRefused {
      tell(texts.problemOther);
      return;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
    navigator.pop(true);
    showUndo(
      messenger,
      message: texts.savedCount('${saved.length}'),
      undoLabel: texts.undo,
      undo: () => actions.together(() async {
        for (final group in saved) {
          await actions.entries.delete(group.first.id);
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Scaffold();
    final texts = context.texts;
    final now = ref.read(clockProvider)();
    final toCheck = _cards.where((card) => card.needsCheck).length;
    final isFiltered = _showsOnlyChecks && toCheck > 0;
    final shown = [
      for (final card in _cards)
        if (!isFiltered || card.needsCheck) card,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(texts.review)),
      body: SafeArea(
        child: Column(
          children: [
            if (toCheck > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Choices<bool>(
                  items: const [false, true],
                  labelOf: (onlyChecks) => onlyChecks
                      ? texts.toCheck('$toCheck')
                      : texts.allOf('${_cards.length}'),
                  selected: isFiltered,
                  onSelected: (value) =>
                      setState(() => _showsOnlyChecks = value),
                ),
              ),
            Expanded(
              child: _cards.isEmpty
                  ? Center(child: Text(texts.notesEmpty))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: shown.length,
                      itemBuilder: (context, index) {
                        final card = shown[index];
                        final date = card.draft.date ?? _today;
                        final isNewDate =
                            index == 0 ||
                            (shown[index - 1].draft.date ?? _today) != date;
                        return Centred(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (isNewDate)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    formatDate(context, date, now),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              _CardView(
                                card: card,
                                ledger: ledger,
                                onEdit: () => _edit(card),
                                onAccept: () =>
                                    setState(() => card.isChecked = true),
                                onCorrect: () => _correct(card),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Centred(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isSaving || _cards.isEmpty
                        ? null
                        : () => _save(ledger),
                    child: Text(texts.saveAll('${_cards.length}')),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView({
    required this.card,
    required this.ledger,
    required this.onEdit,
    required this.onAccept,
    required this.onCorrect,
  });

  final NoteCard card;
  final Ledger ledger;
  final VoidCallback onEdit;
  final VoidCallback onAccept;
  final VoidCallback onCorrect;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final look = context.look;
    final draft = card.draft;
    final currency = draft.currencyIn(ledger);
    Money? amount;
    try {
      amount = Money.parse(cleanNumber(draft.amountText), currency);
    } on FormatException {
      amount = null;
    }
    final title = switch (draft.kind) {
      DraftKind.transfer => texts.transfer,
      DraftKind.debt => switch (draft.debt) {
        DebtKind.given => texts.given,
        DebtKind.received => texts.received,
        DebtKind.forgivenByMe => texts.forgivenByMe,
        DebtKind.forgivenToMe => texts.forgivenToMe,
      },
      _ => ledger.categoryName(draft.categoryId) ?? texts.unsorted,
    };
    final wallet = draft.hasWallet
        ? ledger.walletsById[draft.walletId]?.name
        : null;
    final details = [
      if (draft.kind == DraftKind.refund) texts.refund,
      if (draft.note.isNotEmpty) draft.note,
      ?ledger.peopleById[draft.personId]?.name,
      ?wallet,
    ].join(' · ');
    final colour = switch (draft.kind) {
      DraftKind.income || DraftKind.refund => look.good,
      DraftKind.expense => look.bad,
      _ => look.text,
    };
    final spelling = card.line.spelling;
    final small = TextStyle(fontSize: 13, color: look.muted);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: look.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Look.corner),
          side: card.needsCheck
              ? const BorderSide(color: Look.gold, width: 1.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      amount == null
                          ? texts.noAmount
                          : formatMoney(context, amount),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: amount == null ? look.bad : colour,
                      ),
                    ),
                  ],
                ),
                if (details.isNotEmpty) Text(details, style: small),
                if (spelling != null && !card.isChecked)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: onCorrect,
                      child: Text(texts.didYouMean(spelling.meant)),
                    ),
                  ),
                if (card.needsCheck) ...[
                  Text('“${card.line.text}”', style: small),
                  for (final reason in _reasons(context)) Text('• $reason'),
                  Row(
                    spacing: 8,
                    children: [
                      if (!card.isIncomplete && amount != null)
                        Expanded(
                          child: FilledButton(
                            onPressed: onAccept,
                            child: Text(texts.isRight),
                          ),
                        ),
                      Expanded(
                        child: TextButton(
                          onPressed: onEdit,
                          child: Text(texts.edit),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Iterable<String> _reasons(BuildContext context) sync* {
    final texts = context.texts;
    final typical = card.line.typicalAmount;
    for (final doubt in card.line.doubts) {
      yield switch (doubt) {
        NoteDoubt.noAmount => texts.doubtNoAmount,
        NoteDoubt.severalNumbers => texts.doubtNumbers,
        NoteDoubt.unknownCurrency => texts.doubtCurrency,
        NoteDoubt.noWallet => texts.doubtWallet,
        NoteDoubt.movesMoney => texts.doubtMoves,
        NoteDoubt.maybeIncome => texts.doubtIncome,
        NoteDoubt.unusualAmount => texts.doubtUnusual(
          typical == null ? '' : formatMoney(context, typical),
        ),
        NoteDoubt.date => texts.doubtDate,
      };
    }
    if (card.isRepeated) yield texts.duplicateTitle;
    if (card.isIncomplete && card.line.doubts.isEmpty) {
      yield texts.doubtIncomplete;
    }
  }
}

enum _Edited { changed, removed }

/// Changes one card with the same form as any entry. Nothing is saved yet.
class _NotePage extends ConsumerWidget {
  const _NotePage(this.card);

  final NoteCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final line = card.line;
    final uses = line.categoryUses;
    final category = ref.watch(ledgerProvider)?.categoryName(line.categoryId);
    return Scaffold(
      appBar: AppBar(
        title: Text(texts.edit),
        actions: [
          IconButton(
            tooltip: texts.leaveOut,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => Navigator.pop(context, _Edited.removed),
          ),
        ],
      ),
      body: SafeArea(
        child: EntryEditor(
          draft: card.draft,
          saveLabel: texts.done,
          save: (_) async => const [],
          onSaved: (_) => Navigator.pop(context, _Edited.changed),
          above: [
            Panel(
              children: [
                Text('“${line.text}”', textAlign: TextAlign.center),
                if (uses != null && category != null)
                  Text(
                    texts.learnedWhy(category, '$uses'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: context.look.muted),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
