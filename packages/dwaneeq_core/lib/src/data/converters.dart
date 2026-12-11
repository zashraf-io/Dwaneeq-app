import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/calendar_date.dart';
import '../domain/money.dart';

/// Stores an enum as `snake_case` text, the same as on the server.
final class EnumText<T extends Enum> extends TypeConverter<T, String> {
  const EnumText(this.values);

  final List<T> values;

  static String textOf(Enum value) => value.name.replaceAllMapped(
    RegExp('[A-Z]'),
    (match) => '_${match[0]!.toLowerCase()}',
  );

  @override
  T fromSql(String fromDb) => values.firstWhere(
    (value) => textOf(value) == fromDb,
    orElse: () => throw FormatException('Unknown $T', fromDb),
  );

  @override
  String toSql(T value) => textOf(value);
}

final class DateText extends TypeConverter<CalendarDate, String> {
  const DateText();

  @override
  CalendarDate fromSql(String fromDb) => CalendarDate.parse(fromDb);

  @override
  String toSql(CalendarDate value) => value.toString();
}

/// Stores a moment in UTC with all six digits, so text order is time order.
final class TimeText extends TypeConverter<DateTime, String> {
  const TimeText();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb).toUtc();

  @override
  String toSql(DateTime value) {
    final utc = value.toUtc();
    final seconds = utc.toIso8601String().split('.').first;
    final fraction = utc.millisecond * 1000 + utc.microsecond;
    return '$seconds.${fraction.toString().padLeft(6, '0')}Z';
  }
}

final class CurrencyText extends TypeConverter<Currency, String> {
  const CurrencyText();

  @override
  Currency fromSql(String fromDb) => Currency.of(fromDb);

  @override
  String toSql(Currency value) => value.code;
}

final class RateText extends TypeConverter<Rate, String> {
  const RateText();

  @override
  Rate fromSql(String fromDb) => Rate.parse(fromDb);

  @override
  String toSql(Rate value) => value.toString();
}

final class NamesText extends TypeConverter<List<String>, String> {
  const NamesText();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}
