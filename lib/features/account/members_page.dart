import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/account.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import 'sign_in.dart';

/// Whether the signed-in user owns the server. False without a connection.
final isOwnerProvider = FutureProvider.autoDispose<bool>((ref) async {
  final functions = ref.watch(accountKeeperProvider)?.functions;
  try {
    return functions != null && (await functions.account()).isOwner;
  } on ServerException {
    return false;
  }
});

final _membersProvider = FutureProvider.autoDispose<List<Member>>(
  (ref) => ref.watch(accountKeeperProvider)!.functions!.members(),
  // The user decides when to try again.
  retry: (_, _) => null,
);

/// Who may use the server. Needs a connection.
class MembersPage extends ConsumerStatefulWidget {
  const MembersPage({super.key});

  @override
  ConsumerState<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends ConsumerState<MembersPage> {
  bool _isSaving = false;

  Future<void> _set(String email, {required bool isActive}) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ref
          .read(accountKeeperProvider)!
          .functions!
          .setMember(email, isActive: isActive);
      ref.invalidate(_membersProvider);
    } on ServerException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(serverProblemText(context, error))),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _invite() async {
    final email = await showDialog<String>(
      context: context,
      builder: (_) => const _EmailDialog(),
    );
    if (email != null) await _set(email, isActive: true);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final members = ref.watch(_membersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(texts.members)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Centred(
              child: Panel(
                children: [
                  Text(
                    texts.membersHelp,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.look.muted),
                  ),
                  const SizedBox(height: 8),
                  ...switch (members) {
                    AsyncValue(hasValue: true, :final value) => [
                      for (final member in value!) _member(member),
                    ],
                    AsyncValue(error: final ServerException error) => [
                      Text(
                        serverProblemText(context, error),
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: () => ref.invalidate(_membersProvider),
                        child: Text(texts.update),
                      ),
                    ],
                    _ => const [Center(child: CircularProgressIndicator())],
                  },
                ],
              ),
            ),
            Centred(
              child: SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  icon: const Icon(Icons.person_add_outlined, size: 18),
                  label: Text(texts.memberAdd),
                  onPressed: _isSaving ? null : _invite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _member(Member member) {
    final texts = context.texts;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(member.email, textDirection: TextDirection.ltr),
      subtitle: Text(
        member.isOwner
            ? texts.memberOwner
            : !member.active
            ? texts.memberStopped
            : member.hasJoined
            ? texts.memberJoined
            : texts.memberInvited,
      ),
      value: member.active,
      onChanged: member.isOwner || _isSaving
          ? null
          : (isActive) => _set(member.email, isActive: isActive),
    );
  }
}

class _EmailDialog extends StatefulWidget {
  const _EmailDialog();

  @override
  State<_EmailDialog> createState() => _EmailDialogState();
}

class _EmailDialogState extends State<_EmailDialog> {
  var _email = '';
  bool _isWrong = false;

  void _finish() {
    final email = _email.trim().toLowerCase();
    if (RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      Navigator.pop(context, email);
    } else {
      setState(() => _isWrong = true);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.texts.memberAdd),
    content: TextField(
      autofocus: true,
      keyboardType: TextInputType.emailAddress,
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        labelText: context.texts.memberEmail,
        errorText: _isWrong ? context.texts.memberEmailWrong : null,
      ),
      onChanged: (text) => _email = text,
      onSubmitted: (_) => _finish(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.texts.cancel),
      ),
      FilledButton(onPressed: _finish, child: Text(context.texts.memberAdd)),
    ],
  );
}
