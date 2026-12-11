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
import '../entry/entry_fields.dart';

/// [like] is an entry that the new schedule should repeat.
void openScheduleForm(
  BuildContext context, {
  Schedule? schedule,
  Entry? like,
}) => Navigator.push(
  context,
  MaterialPageRoute<void>(
    builder: (_) => ScheduleForm(schedule: schedule, like: like),
  ),
);

/// Adds a repeated payment or income, or changes one.
class ScheduleForm extends ConsumerStatefulWidget {
  const ScheduleForm({super.key, this.schedule, this.like});

  final Schedule? schedule;
  final Entry? like;

  @override
  ConsumerState<ScheduleForm> createState() => _ScheduleFormState();
}

class _ScheduleFormState extends ConsumerState<ScheduleForm> {
  late final Schedule? _old = widget.schedule;
  late String _name = _old?.name ?? widget.like?.note ?? '';
  late EntryKind _kind = _old?.kind ?? widget.like?.kind ?? EntryKind.expense;
  late String _amount = switch (_old?.amount ?? widget.like?.amount) {
    null => '',
    final amount => EntryDraft.textOf(amount),
  };
  late AmountMode _mode = _old?.amountMode ?? AmountMode.average;
  late String _every = '${_old?.every ?? 1}';
  late RepeatUnit _unit = _old?.unit ?? RepeatUnit.month;
  late CalendarDate _start = _old?.startOn ?? _firstStart;
  late CalendarDate? _end = _old?.endOn;
  late String? _walletId =
      _old?.walletId ??
      widget.like?.walletId ??
      ref
          .read(ledgerProvider)
          ?.wallets
          .where((wallet) => wallet.isDefault)
          .firstOrNull
          ?.id;
  late String? _toWalletId = _old?.toWalletId;
  late String? _categoryId = _old?.categoryId ?? widget.like?.categoryId;
  late String? _personId = _old?.personId ?? widget.like?.personId;
  late bool _isAutomatic = _old?.autoSave ?? false;
  bool _wasTried = false;
  bool _isSaving = false;

  CalendarDate get _today => CalendarDate.fromLocal(ref.read(clockProvider)());

  /// The next time that [ScheduleForm.like] would come.
  CalendarDate get _firstStart {
    final like = widget.like;
    if (like == null) return _today;
    for (var months = 1; ; months++) {
      final next = like.occurredOn.addMonths(months);
      if (next >= _today) return next;
    }
  }

  bool get _isTransfer => _kind == EntryKind.transfer;

  int? get _everyCount {
    final count = int.tryParse(_every);
    return count == null || count < 1 || count > 999 ? null : count;
  }

  Money? _money(Ledger ledger) {
    try {
      final money = Money.parse(
        cleanNumber(_amount),
        ledger.walletsById[_walletId]?.currency ?? ledger.base,
      );
      return money.isPositive ? money : null;
    } on FormatException {
      return null;
    }
  }

  /// The second amount of a conversion is known only when it happens.
  bool _canBeAutomatic(Ledger ledger) =>
      _mode == AmountMode.fixed &&
      (!_isTransfer ||
          ledger.walletsById[_toWalletId]?.currency ==
              ledger.walletsById[_walletId]?.currency);

  /// How many dates would wait at once, because the start is in the past.
  int get _missed {
    final every = _everyCount;
    if (every == null || _old != null || !(_start < _today)) return 0;
    return Schedule(
      id: '',
      name: '',
      kind: _kind,
      amount: Money.zero(Currency.egp),
      startOn: _start,
      every: every,
      unit: _unit,
      endOn: _end,
    ).dueDates(until: _today.addDays(-1)).length;
  }

  Future<void> _save(Ledger ledger) async {
    final amount = _money(ledger);
    final every = _everyCount;
    final walletId = _walletId;
    if (_name.trim().isEmpty ||
        amount == null ||
        every == null ||
        walletId == null ||
        (_isTransfer && (_toWalletId == null || _toWalletId == walletId))) {
      setState(() => _wasTried = true);
      return;
    }
    if (_isSaving) return;
    _isSaving = true;
    final navigator = Navigator.of(context);
    final actions = ref.read(actionsProvider).schedules;
    final input = ScheduleInput(
      name: _name,
      kind: _kind,
      amount: amount,
      startOn: _start,
      unit: _unit,
      every: every,
      endOn: _end,
      amountMode: _mode,
      walletId: walletId,
      toWalletId: _isTransfer ? _toWalletId : null,
      categoryId: _isTransfer ? null : _categoryId,
      personId: _isTransfer ? null : _personId,
      autoSave: _isAutomatic && _canBeAutomatic(ledger),
    );
    await tryAction(context, () async {
      if (_old == null) {
        await actions.add(input);
      } else {
        await actions.edit(_old.id, input);
      }
      navigator.pop();
    });
    _isSaving = false;
  }

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Scaffold();
    final texts = context.texts;
    final currency = ledger.walletsById[_walletId]?.currency ?? ledger.base;
    final missed = _missed;
    String? errorIf(bool isWrong, String text) =>
        _wasTried && isWrong ? text : null;
    final help = TextStyle(fontSize: 13, color: context.look.muted);

    final fields = <Widget>[
      TextFormField(
        key: const Key('scheduleName'),
        initialValue: _name,
        decoration: InputDecoration(
          labelText: texts.name,
          errorText: errorIf(_name.trim().isEmpty, texts.problemName),
        ),
        onChanged: (text) => setState(() => _name = text),
      ),
      Choices<EntryKind>(
        items: const [EntryKind.expense, EntryKind.income, EntryKind.transfer],
        labelOf: (kind) => switch (kind) {
          EntryKind.income => texts.income,
          EntryKind.transfer => texts.transfer,
          _ => texts.expense,
        },
        fillOf: (kind) => switch (kind) {
          EntryKind.expense => Look.expenseFill,
          EntryKind.income => Look.incomeFill,
          _ => null,
        },
        selected: _kind,
        onSelected: (kind) => setState(() {
          _kind = kind;
          _categoryId = null;
        }),
      ),
      NumberField(
        key: const Key('scheduleAmount'),
        label: texts.amount,
        initialValue: _amount,
        suffix: currencySymbol(context, currency),
        isLarge: true,
        error: errorIf(_money(ledger) == null, texts.problemAmount),
        onChanged: (text) => setState(() => _amount = text),
      ),
      Labelled(
        label: switch (_mode) {
          AmountMode.fixed => texts.amountFixedHelp,
          AmountMode.last => texts.amountLastHelp,
          AmountMode.average => texts.amountAverageHelp,
        },
        child: Choices<AmountMode>(
          items: const [AmountMode.fixed, AmountMode.average, AmountMode.last],
          labelOf: (mode) => switch (mode) {
            AmountMode.fixed => texts.amountFixed,
            AmountMode.last => texts.amountLast,
            AmountMode.average => texts.amountAverage,
          },
          selected: _mode,
          onSelected: (mode) => setState(() => _mode = mode),
        ),
      ),
      Labelled(
        label: texts.repeats,
        error: errorIf(_everyCount == null, texts.problemEvery),
        child: Row(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 84,
              child: NumberField(
                key: const Key('every'),
                label: texts.every,
                initialValue: _every,
                onChanged: (text) => setState(() => _every = text),
              ),
            ),
            Expanded(
              child: Choices<RepeatUnit>(
                items: RepeatUnit.values,
                labelOf: (unit) => switch (unit) {
                  RepeatUnit.day => texts.unitDay,
                  RepeatUnit.week => texts.unitWeek,
                  RepeatUnit.month => texts.unitMonth,
                },
                selected: _unit,
                onSelected: (unit) => setState(() => _unit = unit),
              ),
            ),
          ],
        ),
      ),
      Labelled(
        label: texts.firstTime,
        child: ChoiceButton(
          icon: Icons.calendar_month,
          label: formatFullDate(context, _start),
          isChosen: false,
          onTap: () async {
            final picked = await pickDate(
              context,
              shown: _start,
              last: _today.addMonths(60),
            );
            if (picked == null || !mounted) return;
            setState(() {
              _start = picked;
              if (_end != null && _end! < picked) _end = null;
            });
          },
        ),
      ),
      if (missed > 0) Text(texts.missedDates('$missed'), style: help),
      Labelled(
        label: texts.lastTime,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceButton(
              label: texts.noEnd,
              isChosen: _end == null,
              onTap: () => setState(() => _end = null),
            ),
            ChoiceButton(
              icon: Icons.calendar_month,
              label: _end == null
                  ? texts.otherDay
                  : formatFullDate(context, _end!),
              isChosen: _end != null,
              onTap: () async {
                final picked = await pickDate(
                  context,
                  shown: _end ?? _start,
                  first: _start,
                  last: _start.addMonths(240),
                );
                if (picked != null && mounted) setState(() => _end = picked);
              },
            ),
          ],
        ),
      ),
      if (!_isTransfer)
        CategoryField(
          ledger: ledger,
          type: _kind.categoryType!,
          chosenId: _categoryId,
          onChanged: (id) => setState(() => _categoryId = id),
        ),
      WalletField(
        ledger: ledger,
        label: _isTransfer ? texts.fromWallet : texts.wallet,
        chosenId: _walletId,
        error: errorIf(_walletId == null, texts.problemWallet),
        onChanged: (id) => setState(() => _walletId = id),
      ),
      if (_isTransfer)
        WalletField(
          ledger: ledger,
          label: texts.toWallet,
          chosenId: _toWalletId,
          except: _walletId,
          error: errorIf(
            _toWalletId == null || _toWalletId == _walletId,
            texts.problemToWallet,
          ),
          onChanged: (id) => setState(() => _toWalletId = id),
        )
      else
        PersonField(
          ledger: ledger,
          label: texts.addPerson,
          chosenId: _personId,
          onChanged: (id) => setState(() => _personId = id),
        ),
      if (_canBeAutomatic(ledger))
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(texts.saveAutomatically),
          subtitle: Text(texts.saveAutomaticallyHelp, style: help),
          value: _isAutomatic,
          onChanged: (value) => setState(() => _isAutomatic = value),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_old == null ? texts.newSchedule : texts.edit),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Centred(
                    child: Panel(
                      children: [
                        for (final (index, field) in fields.indexed)
                          Padding(
                            padding: EdgeInsets.only(top: index == 0 ? 0 : 18),
                            child: field,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Centred(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => _save(ledger),
                    child: Text(texts.save),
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
