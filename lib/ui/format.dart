import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/texts.dart';

extension BuildContextTexts on BuildContext {
  Texts get texts => Texts.of(this);

  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
}

String currencySymbol(BuildContext context, Currency currency) =>
    switch (currency) {
      Currency.egp => context.isArabic ? 'ج' : 'EGP',
      Currency.usd => r'$',
      _ => currency.code,
    };

/// [money] with Western digits, such as `1,250.50 EGP`. [sign] is put before
/// it; a negative amount has its own.
String formatMoney(BuildContext context, Money money, {String sign = ''}) {
  final text = money.abs().toDecimalString();
  final point = text.indexOf('.');
  final whole = text
      .substring(0, point)
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
  final fraction = text.substring(point);
  final shown = fraction.contains(RegExp('[1-9]')) ? '$whole$fraction' : whole;
  final start = money.isNegative ? '-' : sign;
  // Isolated, so the sign stays on the left of the number in Arabic text.
  return '\u2066$start$shown\u2069 ${currencySymbol(context, money.currency)}';
}

String formatDate(BuildContext context, CalendarDate date, DateTime now) {
  final today = CalendarDate.fromLocal(now);
  if (date == today) return context.texts.today;
  if (date == today.addDays(-1)) return context.texts.yesterday;
  final language = Localizations.localeOf(context).languageCode;
  final format = date.year == today.year
      ? DateFormat('EEEE d MMMM', language)
      : DateFormat('d MMMM y', language);
  return westernDigits(
    format.format(DateTime(date.year, date.month, date.day)),
  );
}

/// Such as `March 2026`.
String formatMonth(BuildContext context, CalendarDate month) => westernDigits(
  DateFormat(
    'MMMM y',
    Localizations.localeOf(context).languageCode,
  ).format(DateTime(month.year, month.month)),
);

/// Such as `12 March 2026`.
String formatFullDate(BuildContext context, CalendarDate date) => westernDigits(
  DateFormat(
    'd MMMM y',
    Localizations.localeOf(context).languageCode,
  ).format(DateTime(date.year, date.month, date.day)),
);

/// [rate] with two decimals, or more if it is below one.
String formatRate(Rate rate) {
  final value = double.parse('$rate');
  return '\u2066${value.toStringAsFixed(value < 1 ? 4 : 2)}\u2069';
}

String currencyName(BuildContext context, Currency currency) {
  final texts = context.texts;
  return switch (currency) {
    Currency.egp => texts.currencyEgp,
    Currency.usd => texts.currencyUsd,
    Currency.sar => texts.currencySar,
    Currency.aed => texts.currencyAed,
    Currency.eur => texts.currencyEur,
    Currency.gbp => texts.currencyGbp,
    Currency.kwd => texts.currencyKwd,
    _ => currency.code,
  };
}
