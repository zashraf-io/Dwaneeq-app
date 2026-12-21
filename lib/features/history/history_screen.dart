import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_filter.dart';
import '../../data/ledger.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../entry/entry_tile.dart';
import 'change_sheet.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _search = TextEditingController();

  /// The first entry id of each selected group.
  final _selected = <String>{};

  @override
  void initState() {
    super.initState();
    _search.text = ref.read(historyFilterProvider).search;
    // Other screens open History with their own filter.
    ref.listenManual(historyFilterProvider, (_, filter) {
      if (_search.text != filter.search) _search.text = filter.search;
      _selected.clear();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _show(HistoryFilter filter) =>
      ref.read(historyFilterProvider.notifier).show(filter);

  void _select(List<Entry> group) => setState(() {
    final id = group.first.id;
    if (!_selected.remove(id)) _selected.add(id);
  });

  Future<void> _deleteSelected() async {
    final texts = context.texts;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(actionsProvider);
    final ids = [..._selected];
    Future<void> forAll(Future<void> Function(String id) change) =>
        actions.together(() async {
          for (final id in ids) {
            await change(id);
          }
        });
    await forAll(actions.entries.delete);
    if (mounted) setState(_selected.clear);
    showUndo(
      messenger,
      message: texts.deleted,
      undoLabel: texts.undo,
      undo: () => forAll(actions.entries.restore),
    );
  }

  Future<void> _changeSelected(Ledger ledger) async {
    final texts = context.texts;
    final messenger = ScaffoldMessenger.of(context);
    final entries = ref.read(actionsProvider).entries;
    final ids = {..._selected};
    final income = ledger.entries.where(
      (entry) => ids.contains(entry.id) && entry.kind == EntryKind.income,
    );
    final change = await askForBulkChange(
      context,
      type: income.length == ids.length
          ? CategoryType.income
          : CategoryType.expense,
    );
    if (change == null) return;
    try {
      final before = await entries.reassign(
        ids,
        categoryId: change.categoryId,
        personId: change.personId,
        walletId: change.walletId,
      );
      if (mounted) setState(_selected.clear);
      showUndo(
        messenger,
        message: texts.changedCount('${before.length}'),
        undoLabel: texts.undo,
        undo: () => entries.replaceAll(before),
      );
    } on EntriesRefused {
      messenger.showSnackBar(SnackBar(content: Text(texts.problemOther)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Center(child: CircularProgressIndicator());
    final texts = context.texts;
    final filter = ref.watch(historyFilterProvider);

    final days = <CalendarDate, List<List<Entry>>>{};
    var count = 0;
    for (final group in groupsOf(ledger.entries)) {
      if (!filter.matches(ledger, group)) continue;
      (days[group.first.occurredOn] ??= []).add(group);
      count++;
    }
    final dates = days.keys.toList()..sort((a, b) => b.compareTo(a));
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Centred(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PageTitle(texts.history),
                        Panel(children: [_filters(ledger, filter)]),
                        Text(
                          ledger.entries.isEmpty
                              ? texts.nothingYet
                              : count == 0
                              ? texts.noResults
                              : '${texts.entryCount('$count')} · '
                                    '${texts.selectHelp}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: context.look.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                sliver: SliverList.builder(
                  itemCount: dates.length,
                  itemBuilder: (context, index) => Centred(
                    child: _day(ledger, dates[index], days[dates[index]]!),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_selected.isNotEmpty)
          Container(
            color: context.look.panel,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Column(
              spacing: 8,
              children: [
                Text(texts.selectedCount('${_selected.length}')),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => _changeSelected(ledger),
                        child: Text(texts.changeSelected),
                      ),
                    ),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Look.expenseFill,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _deleteSelected,
                        child: Text(texts.deleteSelected),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(_selected.clear),
                      child: Text(texts.cancel),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _filters(Ledger ledger, HistoryFilter filter) {
    final texts = context.texts;
    final types = filter.kind.categoryTypes;
    final categories = [
      for (final type in CategoryType.values)
        if (types.contains(type))
          ...ledger.categoriesFor(type, withBuiltIn: true),
    ];
    // A subcategory is chosen in its own menu, under its top-level category.
    final chosen = filter.categoryId == HistoryFilter.unsorted
        ? null
        : ledger.tree.resolve(filter.categoryId);
    final top = ledger.tree.topLevel(chosen?.id);
    final subcategories = top == null
        ? const <Category>[]
        : ledger.categoriesFor(top.type, parentId: top.id);
    // A hidden category that another screen asked for.
    final isListed =
        top == null || categories.any((category) => category.id == top.id);
    final currencies = {for (final w in ledger.wallets) w.currency};
    String orAll(String? name) => name ?? texts.filterAll;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        TextField(
          key: const Key('search'),
          controller: _search,
          decoration: InputDecoration(
            hintText: texts.search,
            prefixIcon: const Icon(Icons.search),
            isDense: true,
          ),
          onChanged: (text) => _show(filter.copyWith(search: text)),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OptionMenu<KindFilter>(
              label: texts.filterKind,
              items: KindFilter.values,
              labelOf: (kind) => switch (kind) {
                KindFilter.all => texts.filterAll,
                KindFilter.expense => texts.expense,
                KindFilter.income => texts.income,
                KindFilter.transfer => texts.transfer,
                KindFilter.debt => texts.debt,
                KindFilter.refund => texts.refund,
                KindFilter.correction => texts.correction,
              },
              value: filter.kind,
              onChanged: (kind) => _show(filter.withKind(kind, ledger)),
            ),
            if (types.isNotEmpty)
              OptionMenu<String?>(
                label: texts.category,
                items: [
                  null,
                  for (final category in categories) category.id,
                  HistoryFilter.unsorted,
                  if (!isListed) top.id,
                ],
                labelOf: (id) => id == HistoryFilter.unsorted
                    ? texts.unsorted
                    : orAll(ledger.categoryName(id)),
                value: filter.categoryId == HistoryFilter.unsorted
                    ? HistoryFilter.unsorted
                    : top?.id,
                onChanged: (id) => _show(filter.copyWith(categoryId: () => id)),
              ),
            if (subcategories.isNotEmpty)
              OptionMenu<String?>(
                label: texts.subcategory,
                items: [
                  null,
                  for (final category in subcategories) category.id,
                ],
                labelOf: (id) => id == null
                    ? texts.filterAll
                    : ledger.tree.resolve(id)!.name,
                value: chosen?.parentId == null ? null : chosen!.id,
                onChanged: (id) =>
                    _show(filter.copyWith(categoryId: () => id ?? top!.id)),
              ),
            OptionMenu<String?>(
              label: texts.wallet,
              items: [null, for (final wallet in ledger.wallets) wallet.id],
              labelOf: (id) => orAll(ledger.walletsById[id]?.name),
              value: filter.walletId,
              onChanged: (id) => _show(filter.copyWith(walletId: () => id)),
            ),
            if (currencies.length > 1)
              OptionMenu<Currency?>(
                label: texts.currency,
                items: [null, ...currencies],
                labelOf: (currency) => orAll(currency?.code),
                value: filter.currency,
                onChanged: (currency) =>
                    _show(filter.copyWith(currency: () => currency)),
              ),
            _dateButton(
              texts.dateFrom,
              filter.from,
              (date) => filter.copyWith(from: () => date),
            ),
            _dateButton(
              texts.dateTo,
              filter.to,
              (date) => filter.copyWith(to: () => date),
            ),
            if (!filter.isEmpty)
              ChoiceButton(
                icon: Icons.close,
                label: texts.clearFilters,
                isChosen: false,
                onTap: () => _show(const HistoryFilter()),
              ),
          ],
        ),
      ],
    );
  }

  Widget _dateButton(
    String label,
    CalendarDate? date,
    HistoryFilter Function(CalendarDate date) withDate,
  ) => ChoiceButton(
    icon: Icons.calendar_month,
    label: date == null ? label : '$label \u2066$date\u2069',
    isChosen: date != null,
    onTap: () async {
      final today = CalendarDate.fromLocal(ref.read(clockProvider)());
      final last = today.lastOfMonth;
      final picked = await pickDate(
        context,
        shown: date == null || date > last ? today : date,
        last: last,
      );
      if (picked != null) _show(withDate(picked));
    },
  );

  Widget _day(Ledger ledger, CalendarDate date, List<List<Entry>> groups) {
    final spent = groups
        .expand((group) => group)
        .fold(
          Money.zero(ledger.base),
          (sum, entry) => sum + spendingOf(entry, ledger.base),
        );
    final style = TextStyle(
      color: context.look.muted,
      fontWeight: FontWeight.w600,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        spacing: 6,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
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
          EntryRows(
            groups: groups,
            ledger: ledger,
            selected: _selected,
            onSelect: _select,
          ),
        ],
      ),
    );
  }
}
