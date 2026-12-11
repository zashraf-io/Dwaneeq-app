import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/rates.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../entry/entry_draft.dart';
import '../entry/rate_field.dart';

/// Asks for a wallet. [save] can refuse it, and the dialog then stays open.
Future<void> showWalletDialog(
  BuildContext context, {
  required Currency base,
  required CalendarDate today,
  required Future<void> Function(WalletInput wallet) save,
  WalletInput? initial,
}) => showDialog<void>(
  context: context,
  builder: (context) =>
      _WalletDialog(base: base, today: today, save: save, initial: initial),
);

class _WalletDialog extends ConsumerStatefulWidget {
  const _WalletDialog({
    required this.base,
    required this.today,
    required this.save,
    required this.initial,
  });

  final Currency base;
  final CalendarDate today;
  final Future<void> Function(WalletInput wallet) save;
  final WalletInput? initial;

  @override
  ConsumerState<_WalletDialog> createState() => _WalletDialogState();
}

class _WalletDialogState extends ConsumerState<_WalletDialog> {
  late String _name = widget.initial?.name ?? '';
  late WalletType _type = widget.initial?.type ?? WalletType.card;
  late Currency _currency = widget.initial?.opening.currency ?? widget.base;
  late String _opening = switch (widget.initial?.opening) {
    final opening? when !opening.isZero => EntryDraft.textOf(opening),
    _ => '',
  };
  late String _rate = widget.initial?.openingRate?.toString() ?? '';
  String? _nameError;
  String? _openingError;
  String? _rateError;

  RateQuestion get _rateQuestion =>
      (currency: _currency, base: widget.base, date: widget.today);

  Future<void> _save() async {
    final texts = context.texts;
    setState(() => _nameError = _openingError = _rateError = null);
    final Money opening;
    try {
      opening = _opening.trim().isEmpty
          ? Money.zero(_currency)
          : Money.parse(cleanNumber(_opening), _currency);
    } on FormatException {
      setState(() => _openingError = texts.problemNumber);
      return;
    }
    Rate? rate;
    if (_currency != widget.base && !opening.isZero) {
      try {
        rate = _rate.trim().isEmpty
            ? await rateWithoutTyping(ref, _rateQuestion)
            : Rate.parse(cleanNumber(_rate));
      } on FormatException {
        rate = null;
      }
      if (!mounted) return;
      if (rate == null) {
        setState(() => _rateError = texts.problemRate);
        return;
      }
    }
    try {
      await widget.save(
        WalletInput(
          name: _name,
          type: _type,
          opening: opening,
          openingDate: widget.today,
          openingRate: rate,
        ),
      );
      if (mounted) Navigator.pop(context);
    } on ActionRefused catch (refused) {
      if (!mounted) return;
      setState(
        () => _nameError = switch (refused.problem) {
          ActionProblem.nameEmpty => texts.problemName,
          ActionProblem.nameTaken => texts.problemNameTaken,
          _ => texts.problemOther,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return AlertDialog(
      title: Text(texts.wallet),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          TextFormField(
            key: const Key('walletName'),
            initialValue: _name,
            decoration: InputDecoration(
              labelText: texts.walletName,
              errorText: _nameError,
            ),
            onChanged: (text) => _name = text,
          ),
          Labelled(
            label: texts.walletType,
            child: Choices<WalletType>(
              items: WalletType.values,
              labelOf: (type) => walletTypeName(context, type),
              selected: _type,
              onSelected: (type) => setState(() => _type = type),
            ),
          ),
          DropdownButtonFormField<Currency>(
            isExpanded: true,
            initialValue: _currency,
            decoration: InputDecoration(labelText: texts.currency),
            items: [
              for (final currency in Currency.all)
                DropdownMenuItem(
                  value: currency,
                  child: Text(currencyName(context, currency)),
                ),
            ],
            onChanged: (currency) => setState(() {
              _currency = currency!;
              _rate = '';
            }),
          ),
          NumberField(
            key: const Key('walletOpening'),
            label: texts.openingBalance,
            initialValue: _opening,
            suffix: currencySymbol(context, _currency),
            error: _openingError,
            allowsMinus: true,
            onChanged: (text) => setState(() => _opening = text),
          ),
          if (_currency != widget.base && _opening.isNotEmpty)
            RateField(
              key: ValueKey(_currency),
              question: _rateQuestion,
              text: _rate,
              error: _rateError,
              onChanged: (text) => _rate = text,
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(texts.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(texts.save)),
      ],
    );
  }
}

String walletTypeName(BuildContext context, WalletType type) => switch (type) {
  WalletType.cash => context.texts.typeCash,
  WalletType.card => context.texts.typeCard,
  WalletType.bank => context.texts.typeBank,
  WalletType.online => context.texts.typeOnline,
};

IconData walletIcon(WalletType type) => switch (type) {
  WalletType.cash => Icons.payments_outlined,
  WalletType.card => Icons.credit_card,
  WalletType.bank => Icons.account_balance_outlined,
  WalletType.online => Icons.public,
};

/// Asks what is really in [wallet] and records the difference.
class CorrectBalanceDialog extends ConsumerStatefulWidget {
  const CorrectBalanceDialog({super.key, required this.wallet});

  final Wallet wallet;

  @override
  ConsumerState<CorrectBalanceDialog> createState() =>
      _CorrectBalanceDialogState();
}

class _CorrectBalanceDialogState extends ConsumerState<CorrectBalanceDialog> {
  String _text = '';
  String? _error;

  Money? get _real {
    try {
      return Money.parse(cleanNumber(_text), widget.wallet.currency);
    } on FormatException {
      return null;
    }
  }

  Future<void> _save() async {
    final texts = context.texts;
    final real = _real;
    if (real == null) {
      setState(() => _error = texts.problemNumber);
      return;
    }
    try {
      await ref
          .read(actionsProvider)
          .entries
          .correctBalance(widget.wallet.id, real);
      if (mounted) Navigator.pop(context);
    } on EntriesRefused {
      if (mounted) setState(() => _error = texts.problemOther);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final calculated = ref.watch(ledgerProvider)?.balances[widget.wallet.id];
    final real = _real;
    final correction = real == null || calculated == null
        ? null
        : balanceCorrection(calculated: calculated, real: real);
    final amount = correction == null
        ? ''
        : formatMoney(context, correction.amount);
    return AlertDialog(
      title: Text(texts.correctBalance),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (calculated != null)
            Text('${widget.wallet.name}: ${formatMoney(context, calculated)}'),
          NumberField(
            key: const Key('realBalance'),
            label: texts.realBalance,
            suffix: currencySymbol(context, widget.wallet.currency),
            error: _error,
            autofocus: true,
            allowsMinus: true,
            onChanged: (text) => setState(() {
              _text = text;
              _error = null;
            }),
          ),
          if (correction != null)
            Text(
              correction.kind == EntryKind.adjustDown
                  ? texts.willRecordDown(amount)
                  : texts.willRecordUp(amount),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(texts.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(texts.save)),
      ],
    );
  }
}
