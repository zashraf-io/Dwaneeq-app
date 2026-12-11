import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';

import '../../data/ledger.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import 'due_panel.dart';

/// The waiting payments of a month, on their days.
class CalendarPanel extends StatefulWidget {
  const CalendarPanel({super.key, required this.ledger, required this.today});

  final Ledger ledger;
  final CalendarDate today;

  @override
  State<CalendarPanel> createState() => _CalendarPanelState();
}

class _CalendarPanelState extends State<CalendarPanel> {
  static const _monthsAhead = 12;

  int _month = 0;
  late CalendarDate _day = widget.today;

  void _go(int month) => setState(() {
    _month = month;
    _day = month == 0
        ? widget.today
        : widget.today.firstOfMonth.addMonths(month);
  });

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final look = context.look;
    final first = widget.today.firstOfMonth.addMonths(_month);
    final byDay = <CalendarDate, List<PendingItem>>{};
    for (final item in widget.ledger.waiting(until: first.lastOfMonth)) {
      (byDay[item.payOn] ??= []).add(item);
    }
    final local = MaterialLocalizations.of(context);
    // Sunday is 0, as in the list of day names.
    final firstWeekday = DateTime(first.year, first.month).weekday % 7;
    final empty = (firstWeekday - local.firstDayOfWeekIndex) % 7;
    final cells = [
      for (var i = 0; i < 7; i++)
        Center(
          child: Text(
            local.narrowWeekdays[(local.firstDayOfWeekIndex + i) % 7],
            style: TextStyle(fontSize: 13, color: look.muted),
          ),
        ),
      for (var i = 0; i < empty; i++) const SizedBox.shrink(),
      for (var day = first; day <= first.lastOfMonth; day = day.addDays(1))
        _Day(
          day: day,
          hasItems: byDay.containsKey(day),
          isToday: day == widget.today,
          isChosen: day == _day,
          onTap: () => setState(() => _day = day),
        ),
    ];
    final chosen = byDay[_day] ?? const <PendingItem>[];

    return Panel(
      title: texts.calendar,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: local.previousMonthTooltip,
              icon: const Icon(Icons.chevron_left),
              onPressed: _month == 0 ? null : () => _go(_month - 1),
            ),
            Expanded(
              child: Text(
                formatMonth(context, first),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: local.nextMonthTooltip,
              icon: const Icon(Icons.chevron_right),
              onPressed: _month == _monthsAhead ? null : () => _go(_month + 1),
            ),
          ],
        ),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.15,
          children: cells,
        ),
        const Divider(height: 20),
        if (chosen.isEmpty)
          Text(
            texts.calendarNothing,
            textAlign: TextAlign.center,
            style: TextStyle(color: look.muted),
          ),
        for (final item in chosen)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(child: Text(item.schedule.name)),
                PlannedAmount(item),
              ],
            ),
          ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.hasItems,
    required this.isToday,
    required this.isChosen,
    required this.onTap,
  });

  final CalendarDate day;
  final bool hasItems;
  final bool isToday;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final colour = isChosen ? look.onChosen : look.text;
    return Semantics(
      button: true,
      selected: isChosen,
      label: formatFullDate(context, day),
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: isChosen
              ? look.chosen
              : hasItems
              ? look.button
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: isToday ? BorderSide(color: look.text) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${day.day}', style: TextStyle(color: colour)),
                Icon(
                  Icons.circle,
                  size: 6,
                  color: hasItems ? colour : Colors.transparent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
