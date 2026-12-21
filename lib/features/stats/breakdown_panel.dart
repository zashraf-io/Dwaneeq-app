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

/// Where a period's spending or income went: a ring, and a list that names
/// its parts. Tapping a category shows its entries. With [deep], each
/// category is split into its subcategories, in shades of its own colour.
class BreakdownPanel extends ConsumerWidget {
  const BreakdownPanel({
    super.key,
    required this.report,
    required this.title,
    this.income = false,
    this.deep = false,
    this.controls,
  });

  final Report report;
  final String title;
  final bool income;
  final bool deep;

  /// Shown under the title, whatever the period has.
  final Widget? controls;

  /// [count] shades of [base], the darkest first. One part keeps the colour.
  static List<Color> shades(Color base, int count) {
    if (count < 2) return [base];
    final hsl = HSLColor.fromColor(base);
    final low = (hsl.lightness - 0.16).clamp(0.2, 0.6);
    final high = (hsl.lightness + 0.26).clamp(low + 0.2, 0.86);
    return [
      for (var i = 0; i < count; i++)
        hsl.withLightness(low + (high - low) * i / (count - 1)).toColor(),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final look = context.look;
    final ledger = report.ledger;
    final places = income ? ledger.incomePlaces : ledger.categoryPlaces;
    final kind = income ? KindFilter.income : null;

    void open(HistoryFilter filter) =>
        ref.read(sectionProvider.notifier).openHistory(filter);
    HistoryFilter filterFor(String? id) => HistoryFilter(
      kind: kind ?? KindFilter.all,
      categoryId: id ?? HistoryFilter.unsorted,
      from: report.from,
      to: report.to,
    );
    Color colourOf(String? id) {
      final place = places[id];
      return place == null || place >= look.series.length
          ? look.otherSeries
          : look.series[place];
    }

    final shares = report.shares(income: income);
    final extra = <_Row>[
      if (income && !report.forgivenToMe.isZero)
        _Row(
          name: texts.forgivenToMe,
          amount: report.forgivenToMe,
          colour: look.otherSeries,
          onTap: () => open(
            HistoryFilter(
              kind: KindFilter.debt,
              from: report.from,
              to: report.to,
            ),
          ),
        ),
      if (!income && !report.forgiven.isZero)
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
      if (!income && !report.totals.unrecorded.isZero)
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
    final rows = [
      for (final share in shares)
        _Row(
          name: ledger.tree.resolve(share.id)?.name ?? texts.unsorted,
          amount: share.amount,
          colour: colourOf(share.id),
          onTap: () => open(filterFor(share.id)),
          // Only a category that has a subcategory is split.
          parts: deep && share.parts.any((part) => part.$1 != share.id)
              ? [
                  for (final (id, amount) in share.parts)
                    _Row(
                      name: id == share.id
                          ? texts.noSubcategory
                          : ledger.tree.resolve(id)?.name ?? '',
                      amount: amount,
                      colour: look.otherSeries,
                      onTap: () => open(filterFor(id)),
                    ),
                ]
              : const [],
        ),
      ...extra,
    ];
    if (rows.isEmpty) {
      return Panel(
        title: title,
        children: [
          ?controls,
          Text(
            income ? texts.noIncomeYet : texts.noSpendingYet,
            textAlign: TextAlign.center,
            style: TextStyle(color: look.muted),
          ),
        ],
      );
    }

    // A category with more refunds than purchases has no part of the ring.
    final parts = rows.where((row) => row.amount.isPositive).toList();
    final whole = parts.fold(0, (sum, row) => sum + row.amount.minor);

    // The shades of each split category, the largest part darkest.
    final shaded = <_Row, List<Color>>{
      for (final row in rows)
        if (row.parts.isNotEmpty)
          row: shades(
            row.colour,
            row.parts.where((part) => part.amount.isPositive).length,
          ),
    };
    List<Slice> slicesOf(Iterable<_Row> group) {
      final out = <Slice>[];
      for (final row in group) {
        if (shaded[row] case final colours?) {
          var next = 0;
          for (final part in row.parts) {
            if (part.amount.isPositive) {
              out.add((colour: colours[next++], size: part.amount.minor));
            }
          }
        } else {
          out.add((colour: row.colour, size: row.amount.minor));
        }
      }
      return out;
    }

    // The ring follows the order of the colours, so a category keeps its
    // place whatever the dates are. What has no colour of its own is last.
    final slices = [
      for (final colour in look.series)
        ...slicesOf(parts.where((row) => row.colour == colour)),
      if (deep)
        ...slicesOf(parts.where((row) => row.colour == look.otherSeries))
      else ...[
        if (parts
                .where((row) => row.colour == look.otherSeries)
                .fold(0, (sum, row) => sum + row.amount.minor)
            case final size when size > 0)
          (colour: look.otherSeries, size: size),
      ],
    ];

    Widget line(_Row row, {Color? colour, bool isPart = false}) => InkWell(
      onTap: row.onTap,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: isPart ? 22 : 0,
          top: isPart ? 6 : 9,
          bottom: isPart ? 6 : 9,
        ),
        child: Row(
          spacing: 10,
          children: [
            Swatch(colour ?? row.colour),
            Expanded(
              child: Text(
                row.name,
                style: TextStyle(
                  fontSize: isPart ? 14 : 15,
                  fontWeight: isPart ? null : FontWeight.w600,
                ),
              ),
            ),
            Text(
              formatMoney(context, row.amount),
              style: TextStyle(
                fontSize: isPart ? 14 : 15,
                fontWeight: isPart ? null : FontWeight.w600,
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
    );

    return Panel(
      title: title,
      children: [
        ?controls,
        if (slices.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Center(
              child: RingChart(
                slices: slices,
                label: income ? texts.income : texts.spending,
                total: income ? report.totals.income : report.totals.spending,
              ),
            ),
          ),
        for (final row in rows) ...[
          line(row),
          if (shaded[row] case final colours?) ...[
            for (final (index, part) in [
              for (final part in row.parts)
                if (part.amount.isPositive) part,
              for (final part in row.parts)
                if (!part.amount.isPositive) part,
            ].indexed)
              line(
                part,
                isPart: true,
                colour: index < colours.length ? colours[index] : row.colour,
              ),
          ],
        ],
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
    this.parts = const [],
  });

  final String name;
  final Money amount;
  final Color colour;
  final VoidCallback onTap;
  final List<_Row> parts;
}
