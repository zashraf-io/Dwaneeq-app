import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../../ui/problems.dart';
import '../person/person_page.dart';
import '../wallet/wallet_dialogs.dart';
import '../wallet/wallet_sheet.dart';

class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  CategoryType _type = CategoryType.expense;

  CategoryActions get _actions => ref.read(actionsProvider).categories;

  void _add({String? parentId}) => askForName(
    context,
    title: parentId == null
        ? context.texts.newCategory
        : context.texts.newSubcategory,
    existing: const [],
    create: (name) => _actions.add(name, _type, parentId: parentId),
  );

  void _open(Category category) {
    final texts = context.texts;
    final id = category.id;
    showChoicesSheet(
      context,
      title: category.name,
      choices: [
        (
          icon: Icons.edit_outlined,
          label: texts.rename,
          onTap: () => askToRename(
            context,
            name: category.name,
            rename: (name) =>
                _actions.edit(id, name: name, parentId: category.parentId),
          ),
        ),
        if (category.parentId == null && !category.isArchived)
          (
            icon: Icons.add,
            label: texts.newSubcategory,
            onTap: () => _add(parentId: id),
          ),
        (
          icon: Icons.merge,
          label: texts.mergeInto,
          onTap: () => _merge(category),
        ),
        _hideOrShow(
          context,
          isHidden: category.isArchived,
          hide: () => _actions.archive(id),
          show: () => _actions.unarchive(id),
        ),
        (
          icon: Icons.delete_outline,
          label: texts.delete,
          onTap: () => tryAction(context, () => _actions.delete(id)),
        ),
      ],
    );
  }

  Future<void> _merge(Category from) async {
    final ledger = ref.read(ledgerProvider)!;
    final into = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${context.texts.mergeInto}: ${from.name}'),
        scrollable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(context.texts.mergeHelp),
            Choices<Category>(
              items: ledger.categories.where(
                (category) =>
                    category.id != from.id &&
                    !category.isBuiltIn &&
                    category.type == from.type &&
                    category.mergedIntoId == null &&
                    category.parentId != from.id,
              ),
              labelOf: (category) => ledger.categoryName(category.id)!,
              selected: null,
              onSelected: (category) => Navigator.pop(context, category.id),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.texts.cancel),
          ),
        ],
      ),
    );
    if (into == null || !mounted) return;
    await tryAction(context, () => _actions.merge(from.id, into));
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final all = [
      for (final category
          in ref.watch(ledgerProvider)?.categories ?? const <Category>[])
        if (category.mergedIntoId == null &&
            !category.isBuiltIn &&
            category.type == _type)
          category,
    ];
    return _ListPage(
      title: texts.categories,
      addLabel: texts.newCategory,
      onAdd: _add,
      above: Choices<CategoryType>(
        items: CategoryType.values,
        labelOf: (type) =>
            type == CategoryType.expense ? texts.expense : texts.income,
        selected: _type,
        onSelected: (type) => setState(() => _type = type),
      ),
      items: [
        for (final top in all.where((each) => each.parentId == null)) ...[
          _Item(
            name: top.name,
            isHidden: top.isArchived,
            onTap: () => _open(top),
          ),
          for (final child in all.where((each) => each.parentId == top.id))
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 28),
              child: _Item(
                name: child.name,
                isHidden: child.isArchived,
                onTap: () => _open(child),
              ),
            ),
        ],
      ],
    );
  }
}

class PeoplePage extends ConsumerWidget {
  const PeoplePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = context.texts;
    final actions = ref.read(actionsProvider).people;
    void open(Person person) {
      final id = person.id;
      showChoicesSheet(
        context,
        title: person.name,
        choices: [
          (
            icon: Icons.receipt_long_outlined,
            label: texts.personEntries,
            onTap: () => openPerson(context, id),
          ),
          (
            icon: Icons.edit_outlined,
            label: texts.rename,
            onTap: () => askToRename(
              context,
              name: person.name,
              rename: (name) =>
                  actions.edit(id, name: name, aliases: person.aliases),
            ),
          ),
          _hideOrShow(
            context,
            isHidden: person.isArchived,
            hide: () => actions.archive(id),
            show: () => actions.unarchive(id),
          ),
          (
            icon: Icons.delete_outline,
            label: texts.delete,
            onTap: () => tryAction(context, () => actions.delete(id)),
          ),
        ],
      );
    }

    return _ListPage(
      title: texts.people,
      addLabel: texts.newPerson,
      onAdd: () => askForName(
        context,
        title: texts.newPerson,
        existing: const [],
        create: actions.add,
      ),
      items: [
        for (final person
            in ref.watch(ledgerProvider)?.people ?? const <Person>[])
          _Item(
            name: person.name,
            isHidden: person.isArchived,
            onTap: () => open(person),
          ),
      ],
    );
  }
}

/// All wallets, including hidden ones.
class WalletsPage extends ConsumerWidget {
  const WalletsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledger = ref.watch(ledgerProvider);
    if (ledger == null) return const Scaffold();
    return _ListPage(
      title: context.texts.wallets,
      addLabel: context.texts.addWallet,
      onAdd: () => showWalletDialog(
        context,
        base: ledger.base,
        today: CalendarDate.fromLocal(ref.read(clockProvider)()),
        save: ref.read(actionsProvider).wallets.add,
      ),
      items: [
        for (final wallet in ledger.wallets)
          _Item(
            name: wallet.name,
            isHidden: wallet.isArchived,
            onTap: () => showWalletSheet(context, ref, wallet),
          ),
      ],
    );
  }
}

SheetChoice _hideOrShow(
  BuildContext context, {
  required bool isHidden,
  required Future<void> Function() hide,
  required Future<void> Function() show,
}) => (
  icon: isHidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
  label: isHidden ? context.texts.unarchive : context.texts.archive,
  onTap: () => tryAction(context, isHidden ? show : hide),
);

class _ListPage extends StatelessWidget {
  const _ListPage({
    required this.title,
    required this.addLabel,
    required this.onAdd,
    required this.items,
    this.above,
  });

  final String title;
  final String addLabel;
  final VoidCallback onAdd;
  final Widget? above;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (above != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Center(child: above),
            ),
          if (items.isNotEmpty) Centred(child: Panel(children: items)),
          Centred(
            child: SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: Text(addLabel),
                onPressed: onAdd,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item({
    required this.name,
    required this.isHidden,
    required this.onTap,
  });

  final String name;
  final bool isHidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    title: Text(
      name,
      style: TextStyle(
        fontSize: 15,
        color: isHidden ? context.look.muted : context.look.text,
      ),
    ),
    subtitle: isHidden ? Text(context.texts.archived) : null,
    trailing: const Icon(Icons.more_horiz),
    onTap: onTap,
  );
}
