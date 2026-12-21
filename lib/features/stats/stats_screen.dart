import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/report.dart';
import '../../ui/charts.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../person/person_page.dart';
import 'more_reports.dart';
import 'breakdown_panel.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  /// Both null is the current month.
  CalendarDate? _from;
  CalendarDate? _to;
  bool _income = false;
  bool _deep = false;

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Center(child: CircularProgressIndicator());
    final texts = context.texts;
    final today = CalendarDate.fromLocal(ref.read(clockProvider)());
    final all = Report(ledger);
    final months = Report.months(ledger, today);
    final from = _from ?? today.firstOfMonth;
    final to = _to ?? today.lastOfMonth;
    final report = Report(ledger, from: from, to: to);
    void show(CalendarDate from, CalendarDate to) => setState(() {
      _from = from;
      _to = to;
    });
    void choose(CalendarDate month) => show(month, month.lastOfMonth);

    final lastMonth = today.firstOfMonth.addMonths(-1);
    final thisYear = (
      CalendarDate(today.year, 1, 1),
      CalendarDate(today.year, 12, 31),
    );
    final isWholeMonth =
        from == from.firstOfMonth &&
        to == from.lastOfMonth &&
        months.any((each) => each.month == from);

    Widget dateButton(
      String label,
      CalendarDate date,
      Future<CalendarDate?> Function() pick,
      void Function(CalendarDate picked) set,
    ) => ChoiceButton(
      icon: Icons.calendar_month,
      label: '$label \u2066$date\u2069',
      isChosen: false,
      onTap: () async {
        final picked = await pick();
        if (picked != null) set(picked);
      },
    );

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
            MonthBars(
              months: months,
              chosen: isWholeMonth ? from : today.firstOfMonth.addMonths(1),
              onChosen: choose,
            ),
            Text(
              texts.barHelp,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: context.look.muted),
            ),
          ],
        ),
        Panel(
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ChoiceButton(
                  label: texts.thisMonth,
                  isChosen:
                      from == today.firstOfMonth && to == today.lastOfMonth,
                  onTap: () => show(today.firstOfMonth, today.lastOfMonth),
                ),
                ChoiceButton(
                  label: texts.lastMonth,
                  isChosen: from == lastMonth && to == lastMonth.lastOfMonth,
                  onTap: () => choose(lastMonth),
                ),
                ChoiceButton(
                  label: texts.thisYear,
                  isChosen: (from, to) == thisYear,
                  onTap: () => show(thisYear.$1, thisYear.$2),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                dateButton(
                  texts.dateFrom,
                  from,
                  () => pickDate(context, shown: from, last: to),
                  (picked) => show(picked, to),
                ),
                dateButton(
                  texts.dateTo,
                  to,
                  () => pickDate(
                    context,
                    shown: to,
                    first: from,
                    last: to > thisYear.$2 ? to : thisYear.$2,
                  ),
                  (picked) => show(from, picked),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              child: OptionMenu<CalendarDate?>(
                label: texts.month,
                items: [
                  if (!isWholeMonth) null,
                  for (final each in months.reversed) each.month,
                ],
                labelOf: (month) => month == null
                    ? texts.otherDates
                    : formatMonth(context, month),
                value: isWholeMonth ? from : null,
                onChanged: (month) {
                  if (month != null) choose(month);
                },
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
        BreakdownPanel(
          report: report,
          title: _income ? texts.rangeIncomeTitle : texts.rangeSpendingTitle,
          income: _income,
          deep: _deep,
          controls: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              spacing: 6,
              children: [
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ChoiceButton(
                      label: texts.spending,
                      isChosen: !_income,
                      onTap: () => setState(() => _income = false),
                    ),
                    ChoiceButton(
                      label: texts.income,
                      isChosen: _income,
                      onTap: () => setState(() => _income = true),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(texts.showSubcategories),
                  value: _deep,
                  onChanged: (on) => setState(() => _deep = on),
                ),
              ],
            ),
          ),
        ),
        if (!_income && !_deep) SubcategoriesPanel(report: report),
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
