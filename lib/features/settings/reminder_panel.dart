import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/reminders.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';

/// Turns the evening reminder on, and sets its time.
class ReminderPanel extends ConsumerWidget {
  const ReminderPanel({super.key, required this.profile});

  final Profile profile;

  static const _firstTime = '22:00';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    if (notifications == null) return const SizedBox.shrink();
    final texts = context.texts;
    final time = profile.reminderTime;

    Future<void> save(String? time) => ref
        .read(actionsProvider)
        .profile
        .edit(
          language: profile.language,
          reminderTime: time,
          headsUpOn: profile.headsUpOn,
        );

    Future<void> turnOn() async {
      final messenger = ScaffoldMessenger.of(context);
      if (await notifications.ask()) return save(_firstTime);
      messenger.showSnackBar(SnackBar(content: Text(texts.reminderNotAllowed)));
    }

    Future<void> choose(String time) async {
      final [hour, minute] = time.split(':').map(int.parse).toList();
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: hour, minute: minute),
      );
      if (picked == null) return;
      String two(int number) => '$number'.padLeft(2, '0');
      await save('${two(picked.hour)}:${two(picked.minute)}');
    }

    return Panel(
      title: texts.reminder,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(texts.reminderOn),
          subtitle: Text(
            texts.reminderHelp,
            style: TextStyle(fontSize: 13, color: context.look.muted),
          ),
          value: time != null,
          onChanged: (isOn) => isOn ? turnOn() : save(null),
        ),
        if (time != null)
          Center(
            child: ChoiceButton(
              icon: Icons.schedule,
              label: TimeOfDay(
                hour: int.parse(time.substring(0, 2)),
                minute: int.parse(time.substring(3)),
              ).format(context),
              isChosen: false,
              onTap: () => choose(time),
            ),
          ),
      ],
    );
  }
}
