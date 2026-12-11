import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/panels.dart';

/// The buttons of the top categories, and under them those of the chosen one.
class CategoryField extends ConsumerWidget {
  const CategoryField({
    super.key,
    required this.ledger,
    required this.type,
    required this.chosenId,
    required this.onChanged,
  });

  final Ledger ledger;
  final CategoryType type;
  final String? chosenId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final chosen = ledger.tree.resolve(chosenId);
    final topId = chosen?.parentId ?? chosen?.id;
    final top = ledger.categoriesFor(type);
    final chosenTop = ledger.tree.resolve(topId);
    final below = topId == null
        ? const <Category>[]
        : ledger.categoriesFor(type, parentId: topId);

    Future<void> create(List<Category> existing, {String? parentId}) async {
      final id = await askForName(
        context,
        title: parentId == null ? texts.newCategory : texts.newSubcategory,
        existing: [
          for (final category in existing)
            (id: category.id, name: category.name),
        ],
        create: (name) => ref
            .read(actionsProvider)
            .categories
            .add(name, type, parentId: parentId),
      );
      if (id != null && context.mounted) onChanged(id);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        Labelled(
          label: texts.category,
          child: Choices<String>(
            items: [
              for (final category in top) category.id,
              // An archived one stays visible on the entry that has it.
              if (chosenTop != null && !top.any((c) => c.id == chosenTop.id))
                chosenTop.id,
            ],
            labelOf: (id) => ledger.tree.resolve(id)!.name,
            selected: topId,
            onSelected: onChanged,
            onCleared: () => onChanged(null),
            onNew: () => create(top),
          ),
        ),
        if (topId != null)
          Labelled(
            label: texts.subcategory,
            child: Choices<String>(
              items: [
                for (final category in below) category.id,
                if (chosen != null &&
                    chosen.id != topId &&
                    !below.any((c) => c.id == chosen.id))
                  chosen.id,
              ],
              labelOf: (id) => ledger.tree.resolve(id)!.name,
              selected: chosen?.id,
              onSelected: onChanged,
              onCleared: () => onChanged(topId),
              onNew: () => create(below, parentId: topId),
            ),
          ),
      ],
    );
  }
}

class WalletField extends StatelessWidget {
  const WalletField({
    super.key,
    required this.ledger,
    required this.label,
    required this.chosenId,
    required this.onChanged,
    this.except,
    this.error,
  });

  final Ledger ledger;
  final String label;
  final String? chosenId;
  final ValueChanged<String> onChanged;

  /// The other wallet of a transfer.
  final String? except;
  final String? error;

  @override
  Widget build(BuildContext context) => Labelled(
    label: label,
    error: error,
    child: Choices<String>(
      items: [
        for (final wallet in ledger.wallets)
          if (wallet.id != except &&
              (!wallet.isArchived || wallet.id == chosenId))
            wallet.id,
      ],
      labelOf: (id) => ledger.walletsById[id]!.name,
      selected: chosenId,
      onSelected: onChanged,
    ),
  );
}

class PersonField extends ConsumerWidget {
  const PersonField({
    super.key,
    required this.ledger,
    required this.label,
    required this.chosenId,
    required this.onChanged,
    this.error,
  });

  final Ledger ledger;
  final String label;
  final String? chosenId;
  final ValueChanged<String?> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ledger.activePeople;
    final chosen = ledger.peopleById[chosenId];
    return Labelled(
      label: label,
      error: error,
      child: Choices<String>(
        items: [
          for (final person in people) person.id,
          if (chosen != null && chosen.isArchived) chosen.id,
        ],
        labelOf: (id) => ledger.peopleById[id]?.name ?? '',
        selected: chosenId,
        onSelected: onChanged,
        onCleared: () => onChanged(null),
        onNew: () async {
          final id = await askForName(
            context,
            title: context.texts.newPerson,
            existing: [
              for (final person in people) (id: person.id, name: person.name),
            ],
            create: ref.read(actionsProvider).people.add,
          );
          if (id != null && context.mounted) onChanged(id);
        },
      ),
    );
  }
}

/// Today, yesterday or another day that has already come.
class PastDateField extends ConsumerWidget {
  const PastDateField({super.key, required this.date, required this.onChanged});

  /// Null means today, also if it is saved after midnight.
  final CalendarDate? date;
  final ValueChanged<CalendarDate?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final now = ref.read(clockProvider)();
    final today = CalendarDate.fromLocal(now);
    final yesterday = today.addDays(-1);
    final shown = date ?? today;
    final isOther = shown != today && shown != yesterday;
    return Labelled(
      label: texts.date,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ChoiceButton(
            label: texts.today,
            isChosen: shown == today,
            onTap: () => onChanged(null),
          ),
          ChoiceButton(
            label: texts.yesterday,
            isChosen: shown == yesterday,
            onTap: () => onChanged(yesterday),
          ),
          ChoiceButton(
            icon: Icons.calendar_month,
            label: isOther ? formatDate(context, shown, now) : texts.otherDay,
            isChosen: isOther,
            onTap: () async {
              final picked = await pickDate(context, shown: shown, last: today);
              if (picked != null && context.mounted) onChanged(picked);
            },
          ),
        ],
      ),
    );
  }
}
