import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../ui/format.dart';
import '../../ui/panels.dart';

/// The day that entries get after midnight, until 4 o'clock.
final nightAnswerProvider = NotifierProvider<NightAnswer, NightDay?>(
  NightAnswer.new,
);

typedef NightDay = ({CalendarDate night, CalendarDate day});

class NightAnswer extends Notifier<NightDay?> {
  @override
  NightDay? build() => null;

  void choose(NightDay answer) => state = answer;
}

/// Yesterday if the user said so tonight. Null otherwise, which means today.
CalendarDate? nightDay(WidgetRef ref) {
  final now = ref.read(clockProvider)();
  final today = CalendarDate.fromLocal(now);
  final answer = ref.read(nightAnswerProvider);
  return now.hour < 4 && answer?.night == today && answer!.day != today
      ? answer.day
      : null;
}

/// Asked once in a night, because the day has changed but not for the user.
class NightQuestion extends ConsumerWidget {
  const NightQuestion({super.key, required this.onAnswer});

  final ValueChanged<CalendarDate> onAnswer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.read(clockProvider)();
    final today = CalendarDate.fromLocal(now);
    final isAnswered = ref.watch(nightAnswerProvider)?.night == today;
    if (now.hour >= 4 || isAnswered) return const SizedBox.shrink();
    final texts = context.texts;
    void answer(CalendarDate day) {
      ref.read(nightAnswerProvider.notifier).choose((night: today, day: day));
      onAnswer(day);
    }

    return Panel(
      title: texts.nightTitle,
      children: [
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => answer(today.addDays(-1)),
                child: Text(texts.yesterday),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: () => answer(today),
                child: Text(texts.today),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
