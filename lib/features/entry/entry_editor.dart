import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/rates.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../../ui/problems.dart';
import 'entry_draft.dart';
import 'entry_fields.dart';
import 'rate_field.dart';

/// The entry form, with its save button kept above the keyboard.
class EntryEditor extends ConsumerStatefulWidget {
  const EntryEditor({
    super.key,
    required this.draft,
    required this.onSaved,
    this.editedId,
    this.title,
    this.onClear,
    this.save,
    this.saveLabel,
    this.above = const [],
    this.below = const [],
  });

  final EntryDraft draft;
  final ValueChanged<List<Entry>> onSaved;

  /// An entry of the group that is changed, or null for a new one.
  final String? editedId;

  /// Null if the page has its own.
  final String? title;

  /// Empties the form.
  final VoidCallback? onClear;

  /// What to do with the entries, if it is not simply saving them.
  final Future<List<Entry>> Function(List<EntryInput> inputs)? save;
  final String? saveLabel;

  /// Shown before the form.
  final List<Widget> above;

  /// Shown after the form.
  final List<Widget> below;

  @override
  ConsumerState<EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends ConsumerState<EntryEditor> {
  DraftProblem? _problem;
  bool _isSaving = false;

  /// Makes a new amount field when the amount is filled in by a button.
  int _filledAmounts = 0;

  EntryDraft get _draft => widget.draft;

  CalendarDate get _today => CalendarDate.fromLocal(ref.read(clockProvider)());

  RateQuestion _rateQuestion(Ledger ledger) => (
    currency: _draft.currencyIn(ledger),
    base: ledger.base,
    date: _draft.date ?? _today,
  );

  void _change(VoidCallback change) => setState(() {
    change();
    _problem = null;
  });

  Future<void> _save(Ledger ledger) async {
    if (_isSaving) return;
    final texts = context.texts;
    final messenger = ScaffoldMessenger.of(context);
    final List<EntryInput> inputs;
    try {
      inputs = _draft.build(ledger, today: _today, feeNote: texts.feeNote);
    } on DraftIncomplete catch (incomplete) {
      setState(() => _problem = incomplete.problem);
      return;
    }

    setState(() => _isSaving = true);
    try {
      if (_draft.needsRate(ledger) &&
          _draft.rateText.trim().isEmpty &&
          _draft.rateKept(ledger, _today) == null &&
          await rateWithoutTyping(ref, _rateQuestion(ledger)) == null) {
        if (mounted) setState(() => _problem = DraftProblem.rate);
        return;
      }
      final editedId = widget.editedId;
      final entries = ref.read(actionsProvider).entries;
      final List<Entry> saved;
      if (widget.save case final save?) {
        saved = await save(inputs);
      } else if (editedId != null) {
        saved = await entries.edit(editedId, inputs);
      } else {
        if (ledger.hasLike(inputs.first) && !await _confirmRepeat()) return;
        saved = await entries.add(inputs);
      }
      if (mounted) widget.onSaved(saved);
    } on EntriesRefused catch (refused) {
      final problems = refused.problems.expand((list) => list);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            problems.contains(EntryProblem.dateInFuture)
                ? texts.problemFuture
                : texts.problemOther,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<bool> _confirmRepeat() => askToConfirm(
    context,
    title: context.texts.duplicateTitle,
    text: context.texts.duplicateText,
    confirm: context.texts.addAgain,
  );

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Center(child: CircularProgressIndicator());
    final fill = _fillOf(_draft.kind);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              if (widget.title != null) PageTitle(widget.title!),
              for (final widget in widget.above) Centred(child: widget),
              Centred(
                child: Panel(
                  children: [
                    for (final (index, field) in _fields(ledger).indexed)
                      Padding(
                        padding: EdgeInsets.only(top: index == 0 ? 0 : 18),
                        child: field,
                      ),
                  ],
                ),
              ),
              for (final widget in widget.below) Centred(child: widget),
            ],
          ),
        ),
        Centred(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    style: fill == null
                        ? null
                        : FilledButton.styleFrom(
                            backgroundColor: fill,
                            foregroundColor: Colors.white,
                          ),
                    onPressed: _isSaving ? null : () => _save(ledger),
                    child: Text(widget.saveLabel ?? context.texts.save),
                  ),
                ),
                if (widget.onClear != null)
                  Expanded(
                    child: TextButton(
                      onPressed: widget.onClear,
                      child: Text(context.texts.clear),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Color? _fillOf(DraftKind kind) => switch (kind) {
    DraftKind.expense => Look.expenseFill,
    DraftKind.income => Look.incomeFill,
    _ => null,
  };

  List<Widget> _fields(Ledger ledger) {
    final texts = context.texts;
    final draft = _draft;
    final currency = draft.currencyIn(ledger);
    final symbol = currencySymbol(context, currency);
    final isTransfer = draft.kind == DraftKind.transfer;
    final isDebt = draft.kind == DraftKind.debt;
    String? errorIf(DraftProblem problem, String text) =>
        _problem == problem ? text : null;

    return [
      if (!draft.isPlanned) _kindField(),
      KeyedSubtree(
        key: ValueKey(_filledAmounts),
        child: NumberField(
          key: const Key('amount'),
          label: texts.amount,
          initialValue: draft.amountText,
          suffix: symbol,
          isLarge: true,
          error:
              errorIf(DraftProblem.amount, texts.problemAmount) ??
              (_problem == DraftProblem.forgive &&
                      !draft.canForgive(ledger).isZero
                  ? texts.problemForgiveMore(
                      formatMoney(context, draft.canForgive(ledger)),
                    )
                  : null),
          onChanged: (text) => _change(() => draft.amountText = text),
        ),
      ),
      if (draft.kind == DraftKind.refund) Text(texts.refundHelp),
      if (isDebt) ..._personFields(ledger, symbol),
      if (isDebt)
        Labelled(
          label: switch (draft.debt) {
            DebtKind.given => texts.givenHelp,
            DebtKind.received => texts.receivedHelp,
            DebtKind.forgivenByMe => texts.forgivenByMeHelp,
            DebtKind.forgivenToMe => texts.forgivenToMeHelp,
          },
          child: Choices<DebtKind>(
            items: DebtKind.values,
            labelOf: (debt) => switch (debt) {
              DebtKind.given => texts.given,
              DebtKind.received => texts.received,
              DebtKind.forgivenByMe => texts.forgivenByMe,
              DebtKind.forgivenToMe => texts.forgivenToMe,
            },
            selected: draft.debt,
            onSelected: (debt) => _change(() => draft.debt = debt),
          ),
        ),
      if (isDebt && draft.personId != null) _debtPreview(ledger),
      if (draft.categoryType case final type?)
        CategoryField(
          ledger: ledger,
          type: type,
          chosenId: draft.categoryId,
          onChanged: (id) => _change(() => draft.categoryId = id),
        ),
      if (draft.hasWallet)
        WalletField(
          ledger: ledger,
          label: isTransfer ? texts.fromWallet : texts.wallet,
          error: errorIf(DraftProblem.wallet, texts.problemWallet),
          chosenId: draft.walletId,
          onChanged: (id) => _change(() => draft.walletId = id),
        ),
      if (isDebt && !draft.hasWallet) _currencyField(ledger),
      if (isTransfer) ...[
        WalletField(
          ledger: ledger,
          label: texts.toWallet,
          error: errorIf(DraftProblem.toWallet, texts.problemToWallet),
          chosenId: draft.toWalletId,
          except: draft.walletId,
          onChanged: (id) => _change(() => draft.toWalletId = id),
        ),
        if (draft.needsArrivedAmount(ledger))
          NumberField(
            key: const Key('arrived'),
            label: texts.arrivedAmount,
            initialValue: draft.toAmountText,
            suffix: currencySymbol(
              context,
              ledger.walletsById[draft.toWalletId]!.currency,
            ),
            error: errorIf(DraftProblem.arrivedAmount, texts.problemArrived),
            onChanged: (text) => _change(() => draft.toAmountText = text),
          ),
        if (!draft.isPlanned)
          NumberField(
            key: const Key('fee'),
            label: texts.fee,
            initialValue: draft.feeText,
            suffix: symbol,
            error: errorIf(DraftProblem.fee, texts.problemAmount),
            onChanged: (text) => _change(() => draft.feeText = text),
          ),
      ],
      if (draft.needsRate(ledger))
        RateField(
          // Another currency or day has another rate.
          key: ValueKey(currency),
          question: _rateQuestion(ledger),
          text: draft.rateText,
          kept: draft.rateKept(ledger, _today),
          error: errorIf(DraftProblem.rate, texts.problemRate),
          onChanged: (text) => _change(() => draft.rateText = text),
        ),
      if (!isTransfer && !isDebt) ..._personFields(ledger, symbol),
      PastDateField(
        date: draft.date,
        onChanged: (date) => _change(() => draft.date = date),
      ),
      TextFormField(
        key: const Key('note'),
        initialValue: draft.note,
        decoration: InputDecoration(labelText: texts.note),
        textCapitalization: TextCapitalization.sentences,
        onChanged: (text) => draft.note = text,
      ),
    ];
  }

  Widget _kindField() {
    final texts = context.texts;
    final draft = _draft;
    return Choices<DraftKind>(
      items: [
        for (final kind in DraftKind.values)
          // Old history has no wallet to move money from.
          if (!draft.isReportOnly ||
              (kind != DraftKind.transfer && kind != DraftKind.debt))
            kind,
      ],
      labelOf: (kind) => switch (kind) {
        DraftKind.expense => texts.expense,
        DraftKind.income => texts.income,
        DraftKind.transfer => texts.transfer,
        DraftKind.debt => texts.debt,
        DraftKind.refund => texts.refund,
      },
      fillOf: _fillOf,
      selected: draft.kind,
      onSelected: (kind) => _change(() {
        final before = draft.categoryType;
        draft.kind = kind;
        if (draft.categoryType != before) draft.categoryId = null;
      }),
    );
  }

  /// What is between the two people now, and what this entry makes of it.
  Widget _debtPreview(Ledger ledger) {
    final texts = context.texts;
    final look = context.look;
    final draft = _draft;
    final name = ledger.peopleById[draft.personId]?.name ?? '';
    final before = draft.debtBefore(ledger);
    final after = draft.debtAfter(ledger);
    final most = draft.canForgive(ledger);
    final hasNothingToForgive = draft.isForgiving && most.isZero;
    String words(Money balance) => balance.isZero
        ? texts.settled
        : balance.isPositive
        ? texts.theyOwe(formatMoney(context, balance))
        : texts.youOweAmount(formatMoney(context, balance.abs()));
    Widget line(String label, Money balance) => Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: look.muted)),
        ),
        Flexible(
          flex: 2,
          child: Text(
            words(balance),
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: look.tile,
        borderRadius: BorderRadius.circular(Look.corner),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          line(texts.balanceNow, before),
          if (hasNothingToForgive)
            Text(
              draft.debt == DebtKind.forgivenByMe
                  ? texts.problemForgiveNone(name)
                  : texts.problemForgivenNone(name),
              style: TextStyle(color: look.bad),
            )
          else ...[
            if (after != null &&
                after != before &&
                // Forgiving never turns a debt around.
                (!draft.isForgiving ||
                    after.isZero ||
                    after.isNegative == before.isNegative))
              line(texts.balanceAfter, after),
            if (draft.isForgiving)
              TextButton(
                onPressed: () => _change(() {
                  draft.amountText = EntryDraft.textOf(most);
                  _filledAmounts++;
                }),
                child: Text(texts.allOfIt(formatMoney(context, most))),
              ),
          ],
        ],
      ),
    );
  }

  Widget _currencyField(Ledger ledger) {
    final currencies = {
      ledger.base,
      for (final wallet in ledger.wallets) wallet.currency,
      ?_draft.currency,
    };
    if (currencies.length == 1) return const SizedBox.shrink();
    return Labelled(
      label: context.texts.currency,
      child: Choices<Currency>(
        items: currencies,
        labelOf: (currency) => currencySymbol(context, currency),
        selected: _draft.currency ?? ledger.base,
        onSelected: (currency) => _change(() => _draft.currency = currency),
      ),
    );
  }

  List<Widget> _personFields(Ledger ledger, String symbol) {
    final texts = context.texts;
    final draft = _draft;
    return [
      PersonField(
        ledger: ledger,
        label: draft.kind == DraftKind.debt ? texts.person : texts.addPerson,
        error: _problem == DraftProblem.person ? texts.problemPerson : null,
        chosenId: draft.personId,
        onChanged: (id) => _change(() => draft.personId = id),
      ),
      if (draft.asksIfReturning) ...[
        Labelled(
          label: texts.willItReturn,
          child: Choices<Returning>(
            items: Returning.values,
            labelOf: (returning) => switch (returning) {
              Returning.none => texts.returnsNone,
              Returning.all => texts.returnsAll,
              Returning.part => texts.returnsPart,
            },
            selected: draft.returning,
            onSelected: (value) => _change(() => draft.returning = value),
          ),
        ),
        if (draft.returning == Returning.part)
          NumberField(
            key: const Key('myPart'),
            label: texts.myPart,
            initialValue: draft.myPartText,
            suffix: symbol,
            error: _problem == DraftProblem.myPart ? texts.problemPart : null,
            onChanged: (text) => _change(() => draft.myPartText = text),
          ),
      ],
    ];
  }
}
