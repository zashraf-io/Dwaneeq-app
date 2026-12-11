import 'dart:math';

import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';

import 'format.dart';
import 'look.dart';

typedef Slice = ({Color colour, int size});

/// Parts of a whole. The list beside it names them, so it has no labels.
class RingChart extends StatelessWidget {
  const RingChart({
    super.key,
    required this.slices,
    required this.label,
    required this.total,
  });

  final List<Slice> slices;
  final String label;
  final Money total;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 190,
    child: CustomPaint(
      painter: _RingPainter(slices, context.look.panel),
      child: Padding(
        padding: const EdgeInsets.all(42),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(label, style: TextStyle(color: context.look.muted)),
              Text(
                formatMoney(context, total),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.slices, this.gap);

  final List<Slice> slices;
  final Color gap;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 30.0;
    final whole = slices.fold(0, (sum, slice) => sum + slice.size);
    final centre = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final ring = Rect.fromCircle(center: centre, radius: radius - width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    var start = -pi / 2;
    final edges = <double>[];
    for (final slice in slices) {
      final sweep = 2 * pi * slice.size / whole;
      canvas.drawArc(ring, start, sweep, false, paint..color = slice.colour);
      edges.add(start);
      start += sweep;
    }
    if (slices.length < 2) return;
    final line = Paint()
      ..color = gap
      ..strokeWidth = 2;
    for (final angle in edges) {
      final direction = Offset(cos(angle), sin(angle));
      canvas.drawLine(
        centre + direction * (radius - width - 1),
        centre + direction * (radius + 1),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.slices != slices || old.gap != gap;
}

typedef MonthAmounts = ({CalendarDate month, Money income, Money spending});

/// Income and spending of each month, oldest first. Tapping a month chooses
/// it, and the screen shows its exact amounts.
class MonthBars extends StatelessWidget {
  const MonthBars({
    super.key,
    required this.months,
    required this.chosen,
    required this.onChosen,
  });

  final List<MonthAmounts> months;
  final CalendarDate chosen;
  final ValueChanged<CalendarDate> onChosen;

  static const _plot = 180.0;
  static const _names = 40.0;

  /// Above the highest bar.
  static const _top = 8.0;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final most = months
        .expand((month) => [month.income.minor, month.spending.minor])
        .fold(0, max);
    final step = _stepFor(
      most / pow(10, months.first.income.currency.decimals),
    );
    final steps = max(
      1,
      (most / pow(10, months.first.income.currency.decimals) / step).ceil(),
    );
    final scale =
        _plot / (step * steps * pow(10, months.first.income.currency.decimals));
    final small = TextStyle(fontSize: 12, color: look.muted);
    return Column(
      children: [
        Wrap(
          spacing: 20,
          alignment: WrapAlignment.center,
          children: [
            _Key(look.incomeBar, context.texts.income),
            _Key(look.expenseBar, context.texts.spending),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: _top + _plot + _names,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 44,
                height: _top + _plot + 8,
                child: Stack(
                  children: [
                    for (var i = 0; i <= steps; i++)
                      PositionedDirectional(
                        end: 6,
                        top: _top + _plot - _plot * i / steps - 8,
                        child: Text(_short(step * i), style: small),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    for (var i = 0; i <= steps; i++)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: _top + _plot - _plot * i / steps,
                        child: Container(height: 1, color: look.line),
                      ),
                    LayoutBuilder(
                      builder: (context, box) {
                        final width = max(58.0, box.maxWidth / months.length);
                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          // Starts at the latest month.
                          reverse: true,
                          itemExtent: width,
                          itemCount: months.length,
                          itemBuilder: (context, index) => _month(
                            context,
                            months[months.length - 1 - index],
                            scale,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _month(BuildContext context, MonthAmounts month, double scale) {
    final look = context.look;
    final isChosen = month.month == chosen;
    Widget bar(Money amount, Color colour) => Container(
      width: 16,
      height: max(amount.minor * scale, amount.isPositive ? 2 : 0),
      decoration: BoxDecoration(
        color: colour,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
    return Semantics(
      button: true,
      selected: isChosen,
      label:
          '${formatMonth(context, month.month)}, '
          '${context.texts.income} ${formatMoney(context, month.income)}, '
          '${context.texts.spending} ${formatMoney(context, month.spending)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onChosen(month.month),
        child: Column(
          children: [
            Container(
              height: _top + _plot,
              alignment: Alignment.bottomCenter,
              color: isChosen ? look.text.withValues(alpha: 0.08) : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 2,
                children: [
                  bar(month.income, look.incomeBar),
                  bar(month.spending, look.expenseBar),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${month.month}'.substring(0, 7),
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: 12,
                color: isChosen ? look.text : look.muted,
                fontWeight: isChosen ? FontWeight.w700 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A round distance between lines that gives at most five of them.
  static double _stepFor(double most) {
    if (most <= 0) return 100;
    final rough = most / 4;
    final power = pow(10, (log(rough) / ln10).floor()).toDouble();
    return [1, 2, 2.5, 5, 10].firstWhere((n) => n * power >= rough) * power;
  }

  static String _short(double value) {
    String plain(double n) =>
        n == n.roundToDouble() ? n.toStringAsFixed(0) : '$n';
    if (value >= 1000000) return '${plain(value / 1000000)}M';
    return value >= 10000 ? '${plain(value / 1000)}K' : plain(value);
  }
}

class _Key extends StatelessWidget {
  const _Key(this.colour, this.text);

  final Color colour;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [Swatch(colour), Text(text)],
  );
}

class Swatch extends StatelessWidget {
  const Swatch(this.colour, {super.key});

  final Color colour;

  @override
  Widget build(BuildContext context) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      color: colour,
      borderRadius: BorderRadius.circular(3),
    ),
  );
}
