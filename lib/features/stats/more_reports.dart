import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';

import '../../data/ledger.dart';
import '../../data/report.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';

TextStyle _heading(BuildContext context) =>
    TextStyle(fontWeight: FontWeight.w700, color: context.look.text);

/// The parts of the categories that have subcategories.
class SubcategoriesPanel extends StatelessWidget {
  const SubcategoriesPanel({super.key, required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final tree = report.ledger.tree;
    final groups = report.subcategories;
    if (groups.isEmpty) return const SizedBox.shrink();
    return Panel(
      title: texts.subcategories,
      children: [
        for (final (index, (parentId, parts)) in groups.indexed) ...[
          if (index > 0) const Divider(height: 20),
          Text(tree.resolve(parentId)?.name ?? '', style: _heading(context)),
          for (final (id, amount) in parts)
            AmountLine(
              id == parentId
                  ? texts.noSubcategory
                  : tree.resolve(id)?.name ?? '',
              amount,
            ),
        ],
      ],
    );
  }
}

class ForeignIncomePanel extends StatelessWidget {
  const ForeignIncomePanel({super.key, required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    final income = report.foreignIncome;
    if (income.isEmpty) return const SizedBox.shrink();
    return Panel(
      title: context.texts.foreignIncome,
      children: [
        for (final (received, base) in income)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(child: Text(formatMoney(context, received))),
                Text(
                  formatMoney(context, base),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// What changing foreign money cost, for each wallet it was sent to.
class ConversionsPanel extends StatelessWidget {
  const ConversionsPanel({super.key, required this.ledger});

  final Ledger ledger;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final all = summariseConversions(ledger.entries, ledger.base);
    if (all.isEmpty) return const SizedBox.shrink();
    // Only shown, never calculated with.
    String rate(Money arrived, Money sent) => formatRate(
      Rate.parse(
        (double.parse(arrived.toDecimalString()) /
                double.parse(sent.toDecimalString()))
            .toStringAsFixed(6),
      ),
    );
    return Panel(
      title: texts.conversions,
      children: [
        Text(
          texts.conversionsHelp,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: context.look.muted),
        ),
        for (final each in all) ...[
          const SizedBox(height: 12),
          Text(
            '${each.from.code} ${context.isArabic ? '←' : '→'} '
            '${ledger.walletsById[each.toWalletId]?.name ?? ''}',
            style: _heading(context),
          ),
          _Line(texts.conversionRate, rate(each.arrived, each.sent)),
          if (each.atMarket case final atMarket?) ...[
            _Line(texts.conversionMarket, rate(atMarket, each.sent)),
            if (each.arrived < atMarket)
              AmountLine(
                texts.conversionLost,
                atMarket - each.arrived,
                colour: context.look.bad,
              )
            else if (atMarket < each.arrived)
              AmountLine(
                texts.conversionWon,
                each.arrived - atMarket,
                colour: context.look.good,
              ),
          ],
        ],
      ],
    );
  }
}

/// The price of one repeated item, each time it changed.
class PricesPanel extends StatefulWidget {
  const PricesPanel({super.key, required this.ledger});

  final Ledger ledger;

  @override
  State<PricesPanel> createState() => _PricesPanelState();
}

class _PricesPanelState extends State<PricesPanel> {
  static const _mostItems = 40;
  static const _mostPrices = 12;

  String? _name;

  @override
  Widget build(BuildContext context) {
    final items = priceHistory(
      widget.ledger.entries,
    ).where((item) => item.prices.length > 1).take(_mostItems).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    final shown = items.firstWhere(
      (item) => item.name == _name,
      orElse: () => items.first,
    );
    final prices = shown.prices.reversed.take(_mostPrices).toList();
    return Panel(
      title: context.texts.prices,
      children: [
        Align(
          child: OptionMenu<String>(
            label: context.texts.pricesItem,
            items: [for (final item in items) item.name],
            labelOf: (name) => name,
            value: shown.name,
            onChanged: (name) => setState(() => _name = name),
          ),
        ),
        const SizedBox(height: 10),
        for (final (index, each) in prices.indexed)
          AmountLine(
            formatFullDate(context, each.date),
            each.price,
            colour: index + 1 == prices.length
                ? null
                : prices[index + 1].price < each.price
                ? context.look.bad
                : context.look.good,
          ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
