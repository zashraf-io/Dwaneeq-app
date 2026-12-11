import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../entry/entry_draft.dart';
import '../entry/entry_editor.dart';
import '../entry/entry_tile.dart';

void openPerson(BuildContext context, String id) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => PersonPage(id: id)),
);

/// What is between the user and one person, and how to settle it.
class PersonPage extends ConsumerWidget {
  const PersonPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Scaffold();
    final texts = context.texts;
    final name = ledger.peopleById[id]?.name ?? '';
    final balances = [
      for (final balance in ledger.debtsOf(id).values)
        if (!balance.isZero) balance,
    ];
    final groups = [
      for (final group in groupsOf(ledger.entries))
        if (group.any((entry) => entry.personId == id)) group,
    ];
    final spent =
        spendingByPerson(ledger.entries, ledger.base)[id] ??
        Money.zero(ledger.base);

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            for (final child in [
              if (balances.isEmpty)
                Panel(
                  children: [Text(texts.settled, textAlign: TextAlign.center)],
                ),
              for (final balance in balances)
                _BalancePanel(
                  balance: balance,
                  settle: (kind) => _settle(context, ledger, kind, balance),
                ),
              if (!spent.isZero)
                Panel(children: [AmountLine(texts.spentOnPeople, spent)]),
              if (groups.isNotEmpty)
                Panel(
                  title: texts.personEntries,
                  children: [
                    EntryRows(groups: groups, ledger: ledger, showsDate: true),
                  ],
                ),
            ])
              Centred(child: child),
          ],
        ),
      ),
    );
  }

  /// Opens the entry form, already filled in with the whole balance.
  void _settle(
    BuildContext context,
    Ledger ledger,
    DebtKind kind,
    Money balance,
  ) {
    final amount = balance.abs();
    final wallets = ledger.activeWallets.where(
      (wallet) => wallet.currency == amount.currency,
    );
    final wallet =
        wallets.where((wallet) => wallet.isDefault).firstOrNull ??
        wallets.firstOrNull;
    final draft = EntryDraft(kind: DraftKind.debt, walletId: wallet?.id)
      ..debt = kind
      ..personId = id
      ..currency = amount.currency
      ..amountText = EntryDraft.textOf(amount);
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(ledger.peopleById[id]?.name ?? '')),
          body: SafeArea(
            child: EntryEditor(
              draft: draft,
              onSaved: (_) => Navigator.pop(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _BalancePanel extends StatelessWidget {
  const _BalancePanel({required this.balance, required this.settle});

  final Money balance;
  final ValueChanged<DebtKind> settle;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final owesUser = balance.isPositive;
    return Panel(
      title: owesUser ? texts.owesYou : texts.youOwe,
      children: [
        Text(
          formatMoney(context, balance.abs()),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            color: owesUser ? context.look.good : context.look.bad,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () =>
                    settle(owesUser ? DebtKind.received : DebtKind.given),
                child: Text(owesUser ? texts.paidBack : texts.iPaidBack),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: () => settle(
                  owesUser ? DebtKind.forgivenByMe : DebtKind.forgivenToMe,
                ),
                child: Text(owesUser ? texts.forgive : texts.forgivenToMe),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
