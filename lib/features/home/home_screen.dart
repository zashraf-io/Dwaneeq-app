import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_filter.dart';
import '../../data/ledger.dart';
import '../../data/plan.dart';
import '../../data/report.dart';
import '../../data/section.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../entry/entry_tile.dart';
import '../person/person_page.dart';
import '../schedule/due_panel.dart';
import '../settings/about_panel.dart';
import '../stats/breakdown_panel.dart';
import '../wallet/wallet_dialogs.dart';
import '../wallet/wallet_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _recentCount = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Center(child: CircularProgressIndicator());
    final texts = context.texts;
    final today = CalendarDate.fromLocal(ref.read(clockProvider)());
    final month = Report.month(ledger, today);
    final money = freeToSpend(ledger, today);
    final section = ref.read(sectionProvider.notifier);
    final thisMonth = HistoryFilter(
      from: today.firstOfMonth,
      to: today.lastOfMonth,
    );
    final debts = [
      for (final person in ledger.people)
        for (final balance in ledger.debtsOf(person.id).values)
          if (!balance.isZero) (person, balance),
    ];
    final recent = groupsOf(ledger.entries).take(_recentCount).toList();

    return PageBody(
      title: texts.homeTitle,
      children: [
        const UpdateNotice(),
        DuePanel(ledger: ledger, most: 3),
        Panel(
          title: texts.monthBalance,
          children: [
            TileGrid(
              tiles: [
                AmountTile(
                  texts.income,
                  month.totals.income,
                  onTap: () => section.openHistory(
                    thisMonth.copyWith(kind: KindFilter.income),
                  ),
                ),
                AmountTile(
                  texts.spending,
                  month.totals.spending,
                  onTap: () => section.openHistory(
                    thisMonth.copyWith(kind: KindFilter.expense),
                  ),
                ),
                AmountTile(
                  texts.net,
                  month.net,
                  isColoured: true,
                  onTap: () => section.open(Section.stats),
                ),
                AmountTile(
                  texts.remaining,
                  money.free,
                  isColoured: true,
                  onTap: () => section.open(Section.plan),
                ),
              ],
            ),
          ],
        ),
        Panel(
          title: texts.wallets,
          children: [
            for (final wallet in ledger.activeWallets)
              _Line(
                icon: walletIcon(wallet.type),
                title: wallet.name,
                subtitle: wallet.isDefault ? texts.defaultWallet : null,
                amount: ledger.balances[wallet.id]!,
                onTap: () => showWalletSheet(context, ref, wallet),
              ),
            const SizedBox(height: 8),
            TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: Text(texts.addWallet),
              onPressed: () => showWalletDialog(
                context,
                base: ledger.base,
                today: today,
                save: ref.read(actionsProvider).wallets.add,
              ),
            ),
          ],
        ),
        if (debts.isNotEmpty)
          Panel(
            title: texts.debts,
            children: [
              for (final (person, balance) in debts)
                _Line(
                  icon: Icons.person_outline,
                  title: person.name,
                  subtitle: balance.isPositive ? texts.owesYou : texts.youOwe,
                  amount: balance.abs(),
                  colour: balance.isPositive
                      ? context.look.good
                      : context.look.bad,
                  onTap: () => openPerson(context, person.id),
                ),
            ],
          ),
        BreakdownPanel(report: month, title: texts.monthCategories),
        Panel(
          title: texts.recent,
          children: [
            if (recent.isEmpty)
              Text(texts.nothingYet, textAlign: TextAlign.center)
            else ...[
              EntryRows(groups: recent, ledger: ledger, showsDate: true),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => section.openHistory(const HistoryFilter()),
                child: Text(texts.viewAll),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.icon,
    required this.title,
    required this.amount,
    required this.onTap,
    this.subtitle,
    this.colour,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Money amount;
  final Color? colour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: Text(
      formatMoney(context, amount),
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: colour ?? context.look.text,
      ),
    ),
    onTap: onTap,
  );
}
