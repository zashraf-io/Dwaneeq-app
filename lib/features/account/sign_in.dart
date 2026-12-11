import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/account.dart';
import '../../data/google_sign_in.dart';
import '../../ui/format.dart';
import '../../ui/problems.dart';

String serverProblemText(
  BuildContext context,
  ServerException error, {
  bool triesAgain = false,
}) {
  final texts = context.texts;
  return switch (error.problem) {
    ServerProblem.unreachable =>
      triesAgain ? texts.problemOffline : texts.problemOfflineNow,
    ServerProblem.signedOut => texts.problemSignedOut,
    ServerProblem.notInvited => texts.problemNotInvited,
    ServerProblem.appTooOld => texts.problemTooOld,
    ServerProblem.broken => texts.problemServer(error.details),
  };
}

/// Signs in, and asks what to do if the account and the device both have data.
Future<void> signInWithGoogle(BuildContext context, WidgetRef ref) async {
  final keeper = ref.read(accountKeeperProvider)!;
  final way = ref.read(googleSignInWayProvider);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final texts = context.texts;
  void tell(String text) => messenger
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text)));

  final wait = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _WaitDialog(
      isInBrowser: way is BrowserSignIn,
      onCancel: () => way.cancel(),
    ),
  );
  navigator.push(wait);
  try {
    final plan = await keeper.plan(await way.signIn());
    var combine = false;
    if (plan.mustAsk) {
      if (!context.mounted) return;
      final answer = await _askToCombine(context, plan);
      if (answer == null) return;
      combine = answer;
    }
    // The whole app starts again here, without the dialog.
    await keeper.signIn(plan, combine: combine);
  } on SignInStopped catch (stopped) {
    tell(texts.signInStopped(stopped.details).trim());
  } on OtherAccount {
    tell(texts.signInOther);
  } on ServerException catch (error) {
    if (context.mounted) {
      // Here the new sign-in itself was refused, not an old one.
      tell(
        error.problem == ServerProblem.signedOut
            ? texts.signInStopped(error.details)
            : serverProblemText(context, error),
      );
    }
  } finally {
    if (navigator.mounted && wait.isActive) navigator.removeRoute(wait);
  }
}

/// Whether to add this device's data. Null to stop.
Future<bool?> _askToCombine(BuildContext context, SignInPlan plan) =>
    showDialog<bool>(
      context: context,
      builder: (context) {
        final texts = context.texts;
        return AlertDialog(
          scrollable: true,
          title: Text(texts.combineTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text(
                plan.canCombine ? texts.combineText : texts.combineNotPossible,
              ),
              const SizedBox(height: 4),
              if (plan.canCombine)
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(texts.combineAdd, textAlign: TextAlign.center),
                ),
              TextButton(
                onPressed: () async {
                  final isSure = await askToConfirm(
                    context,
                    title: texts.combineDrop,
                    text: texts.startOverText,
                    confirm: texts.deleteForEver,
                  );
                  if (isSure && context.mounted) Navigator.pop(context, false);
                },
                child: Text(texts.combineDrop, textAlign: TextAlign.center),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(texts.cancel),
              ),
            ],
          ),
        );
      },
    );

class _WaitDialog extends StatelessWidget {
  const _WaitDialog({required this.isInBrowser, required this.onCancel});

  final bool isInBrowser;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: AlertDialog(
      content: Row(
        spacing: 16,
        children: [
          const CircularProgressIndicator(),
          Expanded(
            child: Text(
              isInBrowser
                  ? context.texts.signInBrowser
                  : context.texts.signingIn,
            ),
          ),
        ],
      ),
      actions: [
        if (isInBrowser)
          TextButton(onPressed: onCancel, child: Text(context.texts.cancel)),
      ],
    ),
  );
}
