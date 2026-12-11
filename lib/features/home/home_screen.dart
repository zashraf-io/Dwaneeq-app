import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/format.dart';
import '../wallet/wallet_dialogs.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Center(child: CircularProgressIndicator());
    final texts = context.texts;
    final theme = Theme.of(context);
    final today = CalendarDate.fromLocal(ref.read(clockProvider)());
    final money = calculateFreeToSpend(
      walletBalances: ledger.balances,
      personBalances: ledger.debts,
      schedules: const [],
      events: const [],
      entries: ledger.entries,
      baseCurrency: ledger.base,
      today: today,
    );
    final month = totalsFor(
      ledger.entries,
      const [],
      ledger.base,
      from: today.firstOfMonth,
      to: today,
    );
    final debts = [
      for (final person in ledger.people)
        for (final balance
            in (ledger.debts[person.id] ?? const <Currency, Money>{}).values)
          if (!balance.isZero) (person, balance),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card.filled(
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    money.notYours.isZero ? texts.inWallets : texts.reallyYours,
                  ),
                  Text(
                    formatMoney(context, money.reallyYours),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!money.notYours.isZero) ...[
                    const SizedBox(height: 12),
                    _Line(texts.inWallets, money.inWallets),
                    _Line(texts.notYours, -money.notYours),
                  ],
                ],
              ),
            ),
          ),
        ),
        _Title(texts.thisMonth),
        _Line(texts.spending, month.spending),
        _Line(texts.income, month.income),
        _Title(texts.wallets),
        for (final wallet in ledger.activeWallets)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(walletIcon(wallet.type)),
            title: Text(wallet.name),
            subtitle: wallet.isDefault ? Text(texts.defaultWallet) : null,
            trailing: Text(
              formatMoney(context, ledger.balances[wallet.id]!),
              style: theme.textTheme.titleMedium,
            ),
            onTap: () => _showWallet(context, ref, wallet),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(texts.addWallet),
            onPressed: () => showWalletDialog(
              context,
              base: ledger.base,
              today: today,
              save: ref.read(actionsProvider).wallets.add,
            ),
          ),
        ),
        if (debts.isNotEmpty) _Title(texts.debts),
        for (final (person, balance) in debts)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: Text(person.name),
            subtitle: Text(balance.isPositive ? texts.owesYou : texts.youOwe),
            trailing: Text(
              formatMoney(context, balance.abs()),
              style: theme.textTheme.titleMedium,
            ),
          ),
      ],
    );
  }

  void _showWallet(BuildContext context, WidgetRef ref, Wallet wallet) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.balance),
              title: Text(context.texts.correctBalance),
              onTap: () {
                Navigator.pop(sheet);
                showDialog<void>(
                  context: context,
                  builder: (_) => CorrectBalanceDialog(wallet: wallet),
                );
              },
            ),
            if (!wallet.isDefault)
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: Text(context.texts.makeDefault),
                onTap: () {
                  Navigator.pop(sheet);
                  ref.read(actionsProvider).wallets.makeDefault(wallet.id);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.amount);

  final String label;
  final Money amount;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(formatMoney(context, amount)),
      ],
    ),
  );
}
