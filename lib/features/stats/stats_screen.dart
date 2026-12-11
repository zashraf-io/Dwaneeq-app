import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/report.dart';
import '../../ui/charts.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../person/person_page.dart';
import 'more_reports.dart';
import 'spending_panel.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  /// Null is the current month.
  CalendarDate? _month;

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Center(child: CircularProgressIndicator());
    final texts = context.texts;
    final today = CalendarDate.fromLocal(ref.read(clockProvider)());
    final all = Report(ledger);
    final months = Report.months(ledger, today);
    final month = _month ?? today.firstOfMonth;
    final report = Report.month(ledger, month);
    void choose(CalendarDate month) => setState(() => _month = month);

    return PageBody(
      title: texts.statsTitle,
      children: [
        Panel(
          children: [
            TileGrid(
              perRow: 3,
              tiles: [
                AmountTile(texts.totalIncome, all.totals.income),
                AmountTile(texts.totalSpending, all.totals.spending),
                AmountTile(texts.net, all.net, isColoured: true),
              ],
            ),
          ],
        ),
        Panel(
          title: texts.barTitle,
          children: [
            MonthBars(months: months, chosen: month, onChosen: choose),
            Text(
              texts.barHelp,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: context.look.muted),
            ),
          ],
        ),
        Panel(
          children: [
            Align(
              child: OptionMenu<CalendarDate>(
                label: texts.month,
                items: [for (final each in months.reversed) each.month],
                labelOf: (month) => formatMonth(context, month),
                value: month,
                onChanged: choose,
              ),
            ),
            const SizedBox(height: 12),
            TileGrid(
              perRow: 3,
              tiles: [
                AmountTile(texts.income, report.totals.income),
                AmountTile(texts.spending, report.totals.spending),
                AmountTile(texts.net, report.net, isColoured: true),
              ],
            ),
            if (!report.totals.exchangeGain.isZero)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: AmountLine(
                  texts.exchangeGain,
                  report.totals.exchangeGain,
                  colour: report.totals.exchangeGain.isNegative
                      ? context.look.bad
                      : context.look.good,
                ),
              ),
          ],
        ),
        SpendingPanel(report: report, title: texts.monthCategories),
        SubcategoriesPanel(report: report),
        ForeignIncomePanel(report: report),
        if (report.people.isNotEmpty)
          Panel(
            title: texts.spentOnPeople,
            children: [
              for (final (id, amount) in report.people)
                InkWell(
                  onTap: () => openPerson(context, id),
                  child: AmountLine(ledger.peopleById[id]?.name ?? '', amount),
                ),
            ],
          ),
        ConversionsPanel(ledger: ledger),
        PricesPanel(ledger: ledger),
      ],
    );
  }
}
