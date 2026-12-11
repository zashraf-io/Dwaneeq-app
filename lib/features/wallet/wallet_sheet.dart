import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/history_filter.dart';
import '../../data/ledger.dart';
import '../../data/section.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/problems.dart';
import 'wallet_dialogs.dart';

/// Everything that can be done with one wallet.
void showWalletSheet(BuildContext context, WidgetRef ref, Wallet wallet) {
  final texts = context.texts;
  final id = wallet.id;
  final wallets = ref.read(actionsProvider).wallets;
  final section = ref.read(sectionProvider.notifier);
  showChoicesSheet(
    context,
    title: wallet.name,
    choices: [
      (
        icon: Icons.receipt_long_outlined,
        label: texts.personEntries,
        onTap: () {
          Navigator.popUntil(context, (route) => route.isFirst);
          section.openHistory(HistoryFilter(walletId: id));
        },
      ),
      (
        icon: Icons.balance,
        label: texts.correctBalance,
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => CorrectBalanceDialog(wallet: wallet),
        ),
      ),
      (
        icon: Icons.edit_outlined,
        label: texts.rename,
        onTap: () => askToRename(
          context,
          name: wallet.name,
          rename: (name) => wallets.edit(
            id,
            WalletInput(
              name: name,
              type: wallet.type,
              opening: wallet.opening,
              openingDate: wallet.openingDate,
              openingRate: wallet.openingRate,
            ),
          ),
        ),
      ),
      if (!wallet.isDefault) ...[
        if (!wallet.isArchived)
          (
            icon: Icons.star_outline,
            label: texts.makeDefault,
            onTap: () => tryAction(context, () => wallets.makeDefault(id)),
          ),
        (
          icon: wallet.isArchived
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          label: wallet.isArchived ? texts.unarchive : texts.archive,
          onTap: () => tryAction(
            context,
            () =>
                wallet.isArchived ? wallets.unarchive(id) : wallets.archive(id),
          ),
        ),
        (
          icon: Icons.delete_outline,
          label: texts.delete,
          onTap: () => tryAction(context, () => wallets.delete(id)),
        ),
      ],
    ],
  );
}
