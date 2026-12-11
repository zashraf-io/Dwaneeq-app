import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/rates.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import 'entry_draft.dart';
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
      final isNew = widget.editedId == null;
      if (isNew && _isRepeated(ledger, inputs) && !await _confirmRepeat()) {
        return;
      }
      final entries = ref.read(actionsProvider).entries;
      final saved = isNew
          ? await entries.add(inputs)
          : await entries.edit(widget.editedId!, inputs);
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

  bool _isRepeated(Ledger ledger, List<EntryInput> inputs) {
    final first = inputs.first;
    return ledger.entries.reversed.any(
      (entry) =>
          entry.occurredOn == first.occurredOn &&
          entry.kind == first.kind &&
          entry.amount == first.amount &&
          (ledger.tree.resolve(entry.categoryId)?.id == first.categoryId ||
              (first.note.isNotEmpty && entry.note == first.note.trim())),
    );
  }

  Future<bool> _confirmRepeat() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.texts.duplicateTitle),
          content: Text(context.texts.duplicateText),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.texts.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.texts.addAgain),
            ),
          ],
        ),
      ) ??
      false;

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
                    child: Text(context.texts.save),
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
      Choices<DraftKind>(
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
      ),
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
      if (draft.categoryType case final type?) ..._categoryFields(ledger, type),
      if (draft.hasWallet)
        Labelled(
          label: isTransfer ? texts.fromWallet : texts.wallet,
          error: errorIf(DraftProblem.wallet, texts.problemWallet),
          child: _walletChoices(
            ledger,
            draft.walletId,
            (id) => draft.walletId = id,
          ),
        ),
      if (isDebt && !draft.hasWallet) _currencyField(ledger),
      if (isTransfer) ...[
        Labelled(
          label: texts.toWallet,
          error: errorIf(DraftProblem.toWallet, texts.problemToWallet),
          child: _walletChoices(
            ledger,
            draft.toWalletId,
            (id) => draft.toWalletId = id,
            except: draft.walletId,
          ),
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
      _dateField(),
      TextFormField(
        key: const Key('note'),
        initialValue: draft.note,
        decoration: InputDecoration(labelText: texts.note),
        textCapitalization: TextCapitalization.sentences,
        onChanged: (text) => draft.note = text,
      ),
    ];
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

  List<Widget> _categoryFields(Ledger ledger, CategoryType type) {
    final texts = context.texts;
    final chosen = ledger.tree.resolve(_draft.categoryId);
    final topId = chosen?.parentId ?? chosen?.id;
    final top = ledger.categoriesFor(type);
    final chosenTop = ledger.tree.resolve(topId);
    final below = topId == null
        ? const <Category>[]
        : ledger.categoriesFor(type, parentId: topId);

    Future<void> create(List<Category> existing, {String? parentId}) async {
      final id = await askForName(
        context,
        title: parentId == null ? texts.newCategory : texts.newSubcategory,
        existing: [
          for (final category in existing)
            (id: category.id, name: category.name),
        ],
        create: (name) => ref
            .read(actionsProvider)
            .categories
            .add(name, type, parentId: parentId),
      );
      if (id != null && mounted) _change(() => _draft.categoryId = id);
    }

    return [
      Labelled(
        label: texts.category,
        child: Choices<String>(
          items: [
            for (final category in top) category.id,
            // An archived one stays visible on the entry that has it.
            if (chosenTop != null && !top.any((c) => c.id == chosenTop.id))
              chosenTop.id,
          ],
          labelOf: (id) => ledger.tree.resolve(id)!.name,
          selected: topId,
          onSelected: (id) => _change(() => _draft.categoryId = id),
          onCleared: () => _change(() => _draft.categoryId = null),
          onNew: () => create(top),
        ),
      ),
      if (topId != null)
        Labelled(
          label: texts.subcategory,
          child: Choices<String>(
            items: [
              for (final category in below) category.id,
              if (chosen != null &&
                  chosen.id != topId &&
                  !below.any((c) => c.id == chosen.id))
                chosen.id,
            ],
            labelOf: (id) => ledger.tree.resolve(id)!.name,
            selected: chosen?.id,
            onSelected: (id) => _change(() => _draft.categoryId = id),
            onCleared: () => _change(() => _draft.categoryId = topId),
            onNew: () => create(below, parentId: topId),
          ),
        ),
    ];
  }

  Widget _walletChoices(
    Ledger ledger,
    String? selected,
    ValueChanged<String> choose, {
    String? except,
  }) => Choices<String>(
    items: [
      for (final wallet in ledger.wallets)
        if (wallet.id != except &&
            (!wallet.isArchived || wallet.id == selected))
          wallet.id,
    ],
    labelOf: (id) => ledger.walletsById[id]!.name,
    selected: selected,
    onSelected: (id) => _change(() => choose(id)),
  );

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
    final people = ledger.activePeople;
    final chosen = ledger.peopleById[draft.personId];
    return [
      Labelled(
        label: draft.kind == DraftKind.debt ? texts.person : texts.addPerson,
        error: _problem == DraftProblem.person ? texts.problemPerson : null,
        child: Choices<String>(
          items: [
            for (final person in people) person.id,
            if (chosen != null && chosen.isArchived) chosen.id,
          ],
          labelOf: (id) => ledger.peopleById[id]?.name ?? '',
          selected: draft.personId,
          onSelected: (id) => _change(() => draft.personId = id),
          onCleared: () => _change(() => draft.personId = null),
          onNew: () async {
            final id = await askForName(
              context,
              title: texts.newPerson,
              existing: [
                for (final person in people) (id: person.id, name: person.name),
              ],
              create: ref.read(actionsProvider).people.add,
            );
            if (id != null && mounted) _change(() => draft.personId = id);
          },
        ),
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

  Widget _dateField() {
    final texts = context.texts;
    final now = ref.read(clockProvider)();
    final today = CalendarDate.fromLocal(now);
    final yesterday = today.addDays(-1);
    final date = _draft.date ?? today;
    final isOther = date != today && date != yesterday;
    return Labelled(
      label: texts.date,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ChoiceButton(
            label: texts.today,
            isChosen: date == today,
            onTap: () => _change(() => _draft.date = null),
          ),
          ChoiceButton(
            label: texts.yesterday,
            isChosen: date == yesterday,
            onTap: () => _change(() => _draft.date = yesterday),
          ),
          ChoiceButton(
            icon: Icons.calendar_month,
            label: isOther ? formatDate(context, date, now) : texts.otherDay,
            isChosen: isOther,
            onTap: () async {
              final picked = await pickDate(context, shown: date, last: today);
              if (picked != null && mounted) {
                _change(() => _draft.date = picked);
              }
            },
          ),
        ],
      ),
    );
  }
}
