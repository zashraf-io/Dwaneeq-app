import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/account.dart';
import '../../data/ledger.dart';
import '../../data/sync.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../../ui/problems.dart';
import 'members_page.dart';
import 'sign_in.dart';

/// Signing in and out, and how sync is going.
class AccountPanel extends ConsumerWidget {
  const AccountPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keeper = ref.watch(accountKeeperProvider);
    if (keeper == null) return const SizedBox.shrink();
    final texts = context.texts;
    final account = keeper.account;
    final muted = TextStyle(fontSize: 13, color: context.look.muted);

    if (account == null) {
      return Panel(
        title: texts.account,
        children: [
          Text(texts.accountHelp, textAlign: TextAlign.center, style: muted),
          const SizedBox(height: 12),
          SignInButton(label: texts.signIn),
          const SizedBox(height: 8),
          _Link(
            Icons.privacy_tip_outlined,
            texts.privacy,
            () => _showPrivacy(context),
          ),
          _Link(Icons.delete_outline, texts.startOver, () async {
            if (await askToConfirm(
              context,
              title: texts.startOver,
              text: texts.startOverText,
              confirm: texts.deleteForEver,
            )) {
              await keeper.startOver();
            }
          }),
        ],
      );
    }

    final status = ref.watch(syncStatusProvider).value;
    final work = ref.watch(syncProvider);
    final sync = ref.read(syncProvider.notifier);
    final isSignedOut =
        keeper.engine == null ||
        work.problem?.problem == ServerProblem.signedOut;
    final lastSync = status?.lastSyncAt;
    final refused = status?.refused ?? const [];
    final problem = isSignedOut
        ? texts.problemSignedOut
        : switch (work.problem) {
            null => null,
            final error => serverProblemText(context, error, triesAgain: true),
          };

    return Panel(
      title: texts.account,
      children: [
        Text(
          account.email,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        _Line(
          texts.lastSync,
          work.isRunning
              ? texts.syncRunning
              : lastSync == null
              ? texts.syncNever
              : _timeText(context, lastSync, ref.read(clockProvider)()),
        ),
        if ((status?.waiting ?? 0) > 0)
          _Line(texts.syncWaiting, '${status!.waiting}'),
        if (problem != null) _Warning(problem),
        if (refused.isNotEmpty) ...[
          _Warning(texts.syncRefused('${refused.length}')),
          Text(
            refused.first.reason,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: muted,
          ),
          const SizedBox(height: 6),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: TextButton(
                  onPressed: work.isRunning ? null : sync.retryRefused,
                  child: Text(texts.syncRetry),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: work.isRunning
                      ? null
                      : () async {
                          if (await askToConfirm(
                            context,
                            title: texts.syncDrop,
                            text: texts.syncDropText,
                            confirm: texts.syncDrop,
                          )) {
                            await sync.dropRefused();
                          }
                        },
                  child: Text(texts.syncDrop),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        isSignedOut
            ? SignInButton(label: texts.signInAgain)
            : FilledButton(
                onPressed: work.isRunning ? null : sync.run,
                child: Text(texts.syncNow),
              ),
        const SizedBox(height: 8),
        if (ref.watch(isOwnerProvider).value ?? false)
          _Link(
            Icons.group_outlined,
            texts.members,
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const MembersPage()),
            ),
          ),
        _Link(
          Icons.privacy_tip_outlined,
          texts.privacy,
          () => _showPrivacy(context),
        ),
        _Link(
          Icons.logout,
          texts.signOut,
          () => _signOut(context, keeper, status),
        ),
        if (!isSignedOut)
          _Link(
            Icons.delete_outline,
            texts.deleteAccount,
            () => _deleteAccount(context, keeper),
          ),
      ],
    );
  }

  Future<void> _signOut(
    BuildContext context,
    AccountKeeper keeper,
    SyncStatus? status,
  ) async {
    final texts = context.texts;
    final waiting = (status?.waiting ?? 0) + (status?.refused.length ?? 0);
    if (await askToConfirm(
      context,
      title: texts.signOut,
      text: waiting > 0 ? texts.signOutWaiting('$waiting') : texts.signOutText,
      confirm: waiting > 0 ? texts.signOutAnyway : texts.signOut,
    )) {
      await keeper.signOut();
    }
  }

  Future<void> _deleteAccount(
    BuildContext context,
    AccountKeeper keeper,
  ) async {
    final texts = context.texts;
    if (!await askToConfirm(
      context,
      title: texts.deleteAccount,
      text: texts.deleteAccountText,
      confirm: texts.deleteForEver,
    )) {
      return;
    }
    try {
      await keeper.deleteAccount();
    } on ServerException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(serverProblemText(context, error))),
      );
    }
  }
}

class SignInButton extends ConsumerWidget {
  const SignInButton({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FilledButton.icon(
    icon: const Icon(Icons.login, size: 18),
    label: Text(label),
    onPressed: () => signInWithGoogle(context, ref),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      spacing: 12,
      children: [
        Text(label, style: TextStyle(color: context.look.muted)),
        Expanded(child: Text(value, textAlign: TextAlign.end)),
      ],
    ),
  );
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      spacing: 10,
      children: [
        const Icon(Icons.warning_amber_rounded, size: 20),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _Link extends StatelessWidget {
  const _Link(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon),
    title: Text(label, style: const TextStyle(fontSize: 15)),
    onTap: onTap,
  );
}

void _showPrivacy(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    scrollable: true,
    title: Text(context.texts.privacy),
    content: Text(context.texts.privacyText),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MaterialLocalizations.of(context).closeButtonLabel),
      ),
    ],
  ),
);

String _timeText(BuildContext context, DateTime time, DateTime now) {
  final local = time.toLocal();
  final day = formatDate(context, CalendarDate.fromLocal(local), now);
  return '$day · ${TimeOfDay.fromDateTime(local).format(context)}';
}
