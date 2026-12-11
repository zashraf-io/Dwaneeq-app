import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_filter.dart';
import '../../data/report.dart';
import '../../data/section.dart';
import '../../ui/charts.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';

/// Where a period's spending went: a ring, and a list that names its parts.
/// Tapping a category shows its entries.
class SpendingPanel extends ConsumerWidget {
  const SpendingPanel({super.key, required this.report, required this.title});

  final Report report;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final look = context.look;
    final ledger = report.ledger;

    void open(HistoryFilter filter) =>
        ref.read(sectionProvider.notifier).openHistory(filter);
    Color colourOf(String? id) {
      final place = ledger.categoryPlaces[id];
      return place == null || place >= look.series.length
          ? look.otherSeries
          : look.series[place];
    }

    final rows = [
      for (final (id, amount) in report.categories)
        _Row(
          name: ledger.tree.resolve(id)?.name ?? texts.unsorted,
          amount: amount,
          colour: colourOf(id),
          onTap: () => open(
            HistoryFilter(
              categoryId: id ?? HistoryFilter.unsorted,
              from: report.from,
              to: report.to,
            ),
          ),
        ),
      if (!report.forgiven.isZero)
        _Row(
          name: texts.forgivenDebts,
          amount: report.forgiven,
          colour: look.otherSeries,
          onTap: () => open(
            HistoryFilter(
              kind: KindFilter.debt,
              from: report.from,
              to: report.to,
            ),
          ),
        ),
      if (!report.totals.unrecorded.isZero)
        _Row(
          name: texts.unrecorded,
          amount: report.totals.unrecorded,
          colour: look.otherSeries,
          onTap: () => open(
            HistoryFilter(
              kind: KindFilter.correction,
              from: report.from,
              to: report.to,
            ),
          ),
        ),
    ];
    if (rows.isEmpty) {
      return Panel(
        title: title,
        children: [
          Text(
            texts.noSpendingYet,
            textAlign: TextAlign.center,
            style: TextStyle(color: look.muted),
          ),
        ],
      );
    }

    // A category with more refunds than purchases has no part of the ring.
    final parts = rows.where((row) => row.amount.isPositive).toList();
    final whole = parts.fold(0, (sum, row) => sum + row.amount.minor);
    final slices = [
      for (final colour in [...look.series, look.otherSeries])
        if (parts
                .where((row) => row.colour == colour)
                .fold(0, (sum, row) => sum + row.amount.minor)
            case final size when size > 0)
          (colour: colour, size: size),
    ];
    return Panel(
      title: title,
      children: [
        if (slices.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Center(
              child: RingChart(
                slices: slices,
                label: texts.spending,
                total: report.totals.spending,
              ),
            ),
          ),
        for (final row in rows)
          InkWell(
            onTap: row.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                spacing: 10,
                children: [
                  Swatch(row.colour),
                  Expanded(
                    child: Text(row.name, style: const TextStyle(fontSize: 15)),
                  ),
                  Text(
                    formatMoney(context, row.amount),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(
                    width: 50,
                    child: Text(
                      row.amount.isPositive
                          ? '\u2066${(100 * row.amount.minor / whole).toStringAsFixed(1)}%\u2069'
                          : '',
                      textAlign: TextAlign.end,
                      style: TextStyle(fontSize: 13, color: look.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

final class _Row {
  const _Row({
    required this.name,
    required this.amount,
    required this.colour,
    required this.onTap,
  });

  final String name;
  final Money amount;
  final Color colour;
  final VoidCallback onTap;
}
