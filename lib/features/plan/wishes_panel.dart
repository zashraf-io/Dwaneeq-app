import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/repeats.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../../ui/problems.dart';
import '../entry/entry_tile.dart';

/// What the user wants to buy, and whether the free money is enough for it.
class WishesPanel extends ConsumerWidget {
  const WishesPanel({super.key, required this.free});

  final Money free;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishes = (ref.watch(wishesProvider).value ?? const <Wish>[])
        .where((wish) => !wish.isDone)
        .toList();
    if (wishes.isEmpty) return const SizedBox.shrink();
    return Panel(
      title: context.texts.wishes,
      children: [
        for (final wish in wishes)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(wish.name),
            subtitle: wish.price.currency == free.currency
                ? Text(
                    wish.price > free
                        ? context.texts.wishShort(
                            formatMoney(context, wish.price - free),
                          )
                        : context.texts.wishLeft(
                            formatMoney(context, free - wish.price),
                          ),
                    style: TextStyle(color: context.look.muted),
                  )
                : null,
            trailing: Text(
              formatMoney(context, wish.price),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            onTap: () => _open(context, ref, wish),
          ),
      ],
    );
  }

  void _open(BuildContext context, WidgetRef ref, Wish wish) {
    final texts = context.texts;
    final messenger = ScaffoldMessenger.of(context);
    final wishes = ref.read(actionsProvider).wishes;
    showChoicesSheet(
      context,
      title: wish.name,
      choices: [
        (
          icon: Icons.check,
          label: texts.wishDone,
          onTap: () async {
            await wishes.setDone(wish.id, isDone: true);
            showUndo(
              messenger,
              message: texts.saved,
              undoLabel: texts.undo,
              undo: () => wishes.setDone(wish.id, isDone: false),
            );
          },
        ),
        (
          icon: Icons.delete_outline,
          label: texts.delete,
          onTap: () async {
            await wishes.delete(wish.id);
            showUndo(
              messenger,
              message: texts.deleted,
              undoLabel: texts.undo,
              undo: () => wishes.restore(wish.id),
            );
          },
        ),
      ],
    );
  }
}
