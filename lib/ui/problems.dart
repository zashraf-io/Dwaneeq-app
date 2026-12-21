import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';

import 'format.dart';

String problemText(BuildContext context, ActionProblem problem) {
  final texts = context.texts;
  return switch (problem) {
    ActionProblem.nameEmpty => texts.problemName,
    ActionProblem.nameTaken => texts.problemNameTaken,
    ActionProblem.inUse => texts.problemInUse,
    ActionProblem.isDefaultWallet => texts.problemDefaultWallet,
    ActionProblem.mergeNotAllowed => texts.problemMerge,
    ActionProblem.builtInCategory => texts.problemBuiltIn,
    ActionProblem.baseCurrencyFixed => texts.problemCurrencyFixed,
    ActionProblem.openingRateMissing => texts.problemCurrencyWallet,
    ActionProblem.scheduleStartTooEarly => texts.problemScheduleStart,
    ActionProblem.scheduleWrong => texts.problemSchedule,
    _ => texts.problemOther,
  };
}

/// Does [action], and tells the user if it was refused.
Future<void> tryAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
  } on ActionRefused catch (refused) {
    if (!context.mounted) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(problemText(context, refused.problem))),
      );
  }
}

Future<bool> askToConfirm(
  BuildContext context, {
  required String title,
  required String text,
  required String confirm,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.texts.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirm),
          ),
        ],
      ),
    ) ??
    false;

typedef SheetChoice = ({IconData icon, String label, VoidCallback onTap});

/// What can be done with one thing, in a sheet from the bottom.
Future<void> showChoicesSheet(
  BuildContext context, {
  required String title,
  required List<SheetChoice> choices,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (sheet) => SafeArea(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final choice in choices)
            ListTile(
              leading: Icon(choice.icon),
              title: Text(choice.label),
              onTap: () {
                Navigator.pop(sheet);
                choice.onTap();
              },
            ),
        ],
      ),
    ),
  ),
);
