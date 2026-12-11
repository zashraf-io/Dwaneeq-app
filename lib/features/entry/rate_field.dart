import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/rates.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';

/// Shows the rate that is used by itself. Typing another one is optional.
class RateField extends ConsumerStatefulWidget {
  const RateField({
    super.key,
    required this.question,
    required this.text,
    required this.onChanged,
    this.kept,
    this.error,
  });

  final RateQuestion question;

  /// What the user typed. Empty uses the rate of the day.
  final String text;
  final ValueChanged<String> onChanged;

  /// The rate that was saved with the entry and stays.
  final Rate? kept;
  final String? error;

  @override
  ConsumerState<RateField> createState() => _RateFieldState();
}

class _RateFieldState extends ConsumerState<RateField> {
  late bool _isTyping = widget.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final look = context.look;
    final question = widget.question;
    final answer = ref.watch(rateForProvider(question)).value;
    final found = answer?.found;
    final rate = widget.kept ?? found?.rate;
    final from = currencySymbol(context, question.currency);
    final to = currencySymbol(context, question.base);
    final isLoading = answer == null || !answer.isFinal;
    // Without any rate there is nothing to use by itself.
    final mustType = rate == null && !isLoading;

    if (_isTyping || mustType) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          NumberField(
            key: const Key('rate'),
            label: texts.rate(from, to),
            initialValue: widget.text,
            error: widget.error,
            onChanged: widget.onChanged,
          ),
          if (rate != null)
            TextButton(
              onPressed: () {
                setState(() => _isTyping = false);
                widget.onChanged('');
              },
              child: Text('${texts.dayRate} (${formatRate(rate)})'),
            ),
        ],
      );
    }
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: look.tile,
        borderRadius: BorderRadius.circular(Look.corner),
      ),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rate == null
                      ? texts.rateLoading
                      : texts.thisRate(from, formatRate(rate), to),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (rate != null)
                  Text(
                    widget.kept != null
                        ? texts.rateSaved
                        : isLoading
                        ? texts.rateLoading
                        : found!.source == RateSource.market
                        ? texts.rateOfDay(formatFullDate(context, found.date))
                        : texts.rateEstimate(
                            formatFullDate(context, found.date),
                          ),
                    style: TextStyle(fontSize: 13, color: look.muted),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _isTyping = true),
            child: Text(texts.otherRate),
          ),
        ],
      ),
    );
  }
}

/// The rate to save when none was typed: a saved one at once, and otherwise
/// the day's own. Null if there is none, and the user must type it.
Future<Rate?> rateWithoutTyping(WidgetRef ref, RateQuestion question) async {
  final rates = ref.read(actionsProvider).rates;
  Future<Rate?> saved() async => (await rates.suggest(
    question.currency,
    question.date,
    base: question.base,
  ))?.rate;
  final known = await saved();
  if (known != null) return known;
  await ref.read(rateKeeperProvider).ensure(question.date);
  return saved();
}
