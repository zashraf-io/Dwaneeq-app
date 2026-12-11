import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/format.dart';
import '../entry/entry_tile.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _search = '';

  bool _matches(Ledger ledger, List<Entry> group) {
    final text = comparable(_search);
    return text.isEmpty ||
        group.any(
          (entry) => [
            entry.note,
            ledger.categoryName(entry.categoryId),
            ledger.peopleById[entry.personId]?.name,
            ledger.walletsById[entry.walletId]?.name,
            entry.amount.toDecimalString(),
          ].any((value) => value != null && comparable(value).contains(text)),
        );
  }

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Center(child: CircularProgressIndicator());
    final texts = context.texts;
    if (ledger.entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(texts.nothingYet, textAlign: TextAlign.center),
        ),
      );
    }

    final days = <CalendarDate, List<List<Entry>>>{};
    for (final group in groupsOf(ledger.entries)) {
      if (_matches(ledger, group)) {
        (days[group.first.occurredOn] ??= []).add(group);
      }
    }
    final dates = days.keys.toList()..sort((a, b) => b.compareTo(a));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            decoration: InputDecoration(
              hintText: texts.search,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (text) => setState(() => _search = text),
          ),
        ),
        Expanded(
          child: dates.isEmpty
              ? Center(child: Text(texts.noResults))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: dates.length,
                  itemBuilder: (context, index) =>
                      _day(ledger, dates[index], days[dates[index]]!),
                ),
        ),
      ],
    );
  }

  Widget _day(Ledger ledger, CalendarDate date, List<List<Entry>> groups) {
    final theme = Theme.of(context);
    final spent = groups
        .expand((group) => group)
        .fold(
          Money.zero(ledger.base),
          (sum, entry) => sum + spendingOf(entry, ledger.base),
        );
    final style = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  formatDate(context, date, ref.read(clockProvider)()),
                  style: style,
                ),
              ),
              if (!spent.isZero)
                Text(formatMoney(context, spent), style: style),
            ],
          ),
        ),
        for (final group in groups) EntryTile(group: group, ledger: ledger),
      ],
    );
  }
}
