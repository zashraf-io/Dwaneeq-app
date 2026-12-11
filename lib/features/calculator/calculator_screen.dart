import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ledger.dart';
import '../../data/rates.dart';
import '../../ui/fields.dart';
import '../../ui/format.dart';
import '../../ui/look.dart';
import '../../ui/panels.dart';
import '../entry/entry_draft.dart';

/// Converts between currencies at the latest saved rates.
class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  Currency _from = Currency.usd;
  Currency _to = Currency.egp;
  String _text = '1';
  bool _isUpdating = false;

  Future<void> _update() async {
    setState(() => _isUpdating = true);
    final texts = context.texts;
    final messenger = ScaffoldMessenger.of(context);
    final isFresh = await ref.read(rateKeeperProvider).refresh();
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(isFresh ? texts.ratesFresh : texts.ratesOld)),
      );
    if (mounted) setState(() => _isUpdating = false);
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final look = context.look;
    final latest = ref.watch(latestRatesProvider).value;
    final base = ref.watch(profileProvider).value?.baseCurrency ?? Currency.egp;
    final perUsd = {Currency.usd: Rate.one, ...?latest?.perUsd};
    Rate? rate(Currency from, Currency to) => switch ((
      perUsd[from],
      perUsd[to],
    )) {
      (final a?, final b?) when latest != null => Rate.between(from: a, to: b),
      _ => null,
    };

    Money? result;
    try {
      result = rate(
        _from,
        _to,
      )?.convert(Money.parse(cleanNumber(_text), _from), _to);
    } on FormatException {
      result = null;
    }
    final today = CalendarDate.fromLocal(ref.read(clockProvider)());
    // Today's rates appear some hours after midnight.
    final isFresh = latest != null && today.daysSince(latest.date) <= 1;
    Widget menu(Currency value, ValueChanged<Currency> choose) =>
        OptionMenu<Currency>(
          items: Currency.all,
          labelOf: (currency) => currencyName(context, currency),
          value: value,
          onChanged: (currency) => setState(() => choose(currency)),
        );

    return PageBody(
      title: texts.calculator,
      children: [
        Panel(
          children: [
            Row(
              spacing: 8,
              children: [
                Expanded(child: menu(_from, (currency) => _from = currency)),
                IconButton(
                  tooltip: texts.swap,
                  style: IconButton.styleFrom(backgroundColor: look.button),
                  icon: const Icon(Icons.swap_horiz),
                  onPressed: () => setState(() {
                    final from = _from;
                    _from = _to;
                    _to = from;
                  }),
                ),
                Expanded(child: menu(_to, (currency) => _to = currency)),
              ],
            ),
            const SizedBox(height: 14),
            NumberField(
              key: const Key('calculatorAmount'),
              label: currencyName(context, _from),
              initialValue: _text,
              isLarge: true,
              onChanged: (text) => setState(() => _text = text),
            ),
            const SizedBox(height: 14),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                result == null ? '—' : formatMoney(context, result),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        Panel(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                Icon(
                  isFresh ? Icons.check_circle : Icons.error_outline,
                  size: 18,
                  color: isFresh ? look.good : look.bad,
                ),
                Flexible(
                  child: Text(
                    latest == null
                        ? texts.ratesNone
                        : '${texts.ratesDate} \u2066${latest.date}\u2069',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _isUpdating ? null : _update,
              child: Text(_isUpdating ? texts.rateLoading : texts.update),
            ),
          ],
        ),
        if (latest != null)
          Panel(
            children: [
              for (final currency in Currency.all)
                if (currency != base)
                  if (rate(currency, base) case final value?)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(currencyName(context, currency)),
                          ),
                          Icon(
                            Icons.arrow_forward,
                            size: 18,
                            color: look.muted,
                          ),
                          Expanded(
                            child: Text(
                              '${formatRate(value)} '
                              '${currencySymbol(context, base)}',
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ],
          ),
      ],
    );
  }
}
