import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/plan.dart';
import '../../data/rates.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../entry/entry_draft.dart';
import '../schedule/schedules_page.dart';
import 'wishes_panel.dart';

/// Takes the place of the budget: what can be spent, and for how long.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key});

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  String _price = '';

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Center(child: CircularProgressIndicator());
    final texts = context.texts;
    final look = context.look;
    final today = CalendarDate.fromLocal(ref.read(clockProvider)());
    final money = freeToSpend(ledger, today);
    final everyday = everydaySpending(
      entries: ledger.entries,
      baseCurrency: ledger.base,
      today: today,
    );
    final headsUps = ref.watch(profileProvider).value?.headsUpOn ?? false
        ? findHeadsUps(
            entries: ledger.entries,
            categories: ledger.tree,
            baseCurrency: ledger.base,
            today: today,
          )
        : const <HeadsUp>[];

    final bills = [
      for (final item in ledger.waiting(until: today.addDays(365)))
        if (item.schedule.kind == EntryKind.expense) item,
    ];

    String lasts(Money amount) {
      final days = daysMoneyLasts(
        money: amount,
        everyday: everyday!,
        bills: bills,
        today: today,
      );
      return days == null ? texts.lastsYear : texts.lastsDays('$days');
    }

    Money? price;
    try {
      price = Money.parse(cleanNumber(_price), ledger.base);
    } on FormatException {
      price = null;
    }
    final left = price == null ? null : money.free - price;
    final help = TextStyle(color: look.muted, fontSize: 13);

    return PageBody(
      title: texts.plan,
      children: [
        Panel(
          children: [
            AmountLine(texts.inWallets, money.inWallets),
            if (!money.notYours.isZero)
              AmountLine(texts.notYours, -money.notYours, colour: look.bad),
            if (!money.billsLeft.isZero)
              AmountLine(texts.billsLeft, -money.billsLeft, colour: look.bad),
            const Divider(height: 20),
            AmountLine(
              texts.plan,
              money.free,
              isStrong: true,
              colour: money.free.isNegative ? look.bad : look.good,
            ),
            if (money.foreignBills.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(texts.foreignBills, style: help),
              for (final bill in money.foreignBills)
                AmountLine(bill.schedule.name, bill.expected),
            ],
            if (money.nextMonthReminder case (
              :final total,
              :final firstOn,
            )) ...[
              const SizedBox(height: 8),
              Text(
                texts.nextBills(
                  formatMoney(context, total),
                  formatFullDate(context, firstOn),
                ),
                style: help,
              ),
            ],
            const SizedBox(height: 12),
            TextButton.icon(
              icon: const Icon(Icons.event_repeat, size: 18),
              label: Text(texts.schedules),
              onPressed: () => openSchedules(context),
            ),
          ],
        ),
        ..._foreign(ledger),
        Panel(
          title: texts.lastsTitle,
          children: [
            if (everyday == null)
              Text(texts.lastsLater, textAlign: TextAlign.center, style: help)
            else ...[
              Text(
                lasts(money.reallyYours),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              AmountLine(
                texts.usualPerDay,
                Money(
                  (everyday.total.minor / everyday.days).round(),
                  ledger.base,
                ),
              ),
            ],
          ],
        ),
        Panel(
          title: texts.affordTitle,
          children: [
            NumberField(
              key: const Key('price'),
              label: texts.price,
              suffix: currencySymbol(context, ledger.base),
              onChanged: (text) => setState(() => _price = text),
            ),
            if (left != null && price!.isPositive) ...[
              const SizedBox(height: 10),
              AmountLine(
                texts.leftAfter,
                left,
                isStrong: true,
                colour: left.isNegative ? look.bad : look.good,
              ),
              if (everyday != null && !left.isNegative)
                Text(lasts(money.reallyYours - price), style: help),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => askForName(
                  context,
                  title: texts.wishName,
                  existing: const [],
                  create: (name) =>
                      ref.read(actionsProvider).wishes.add(name, price!),
                ),
                child: Text(texts.wishAdd),
              ),
            ],
          ],
        ),
        WishesPanel(free: money.free),
        if (headsUps.isNotEmpty)
          Panel(
            title: texts.headsUpTitle,
            children: [
              for (final each in headsUps)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.trending_up),
                  title: Text(ledger.categoryName(each.categoryId) ?? ''),
                  subtitle: Text(
                    texts.usually(
                      formatMoney(context, each.thisMonth),
                      formatMoney(context, each.usual),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  List<Widget> _foreign(Ledger ledger) {
    final held = <Currency, Money>{};
    for (final balance in ledger.balances.values) {
      final currency = balance.currency;
      if (currency == ledger.base) continue;
      held[currency] = (held[currency] ?? Money.zero(currency)) + balance;
    }
    held.removeWhere((_, money) => money.isZero);
    if (held.isEmpty) return const [];
    final latest = ref.watch(latestRatesProvider).value;
    final perUsd = {Currency.usd: Rate.one, ...?latest?.perUsd};
    return [
      Panel(
        title: context.texts.foreignMoney,
        children: [
          Text(
            context.texts.foreignHelp,
            style: TextStyle(color: context.look.muted, fontSize: 13),
          ),
          for (final money in held.values)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(child: Text(formatMoney(context, money))),
                  if ((perUsd[money.currency], perUsd[ledger.base]) case (
                    final from?,
                    final to?,
                  ))
                    Text(
                      '≈ ${formatMoney(context, Rate.between(from: from, to: to).convert(money, ledger.base))}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                ],
              ),
            ),
        ],
      ),
    ];
  }
}
