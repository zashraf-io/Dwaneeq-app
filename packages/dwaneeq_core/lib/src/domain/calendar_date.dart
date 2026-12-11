/// A calendar day with no time and no time zone.
final class CalendarDate implements Comparable<CalendarDate> {
  CalendarDate(int year, int month, int day)
    : _utc = DateTime.utc(year, month, day) {
    if (_utc.year != year || _utc.month != month || _utc.day != day) {
      throw ArgumentError('No such date: $year-$month-$day');
    }
  }

  CalendarDate._(this._utc);

  /// The day shown on the user's own calendar at [time].
  factory CalendarDate.fromLocal(DateTime time) {
    final local = time.toLocal();
    return CalendarDate(local.year, local.month, local.day);
  }

  /// Reads `2026-03-09`.
  factory CalendarDate.parse(String text) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
    if (match == null) throw FormatException('Not a valid date', text);
    try {
      return CalendarDate(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
      );
    } on ArgumentError {
      throw FormatException('No such date', text);
    }
  }

  // UTC has no daylight saving, so adding days is always exact.
  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  CalendarDate get firstOfMonth => CalendarDate(year, month, 1);
  CalendarDate get lastOfMonth =>
      CalendarDate._(DateTime.utc(year, month + 1, 0));

  CalendarDate addDays(int days) =>
      CalendarDate._(DateTime.utc(year, month, day + days));

  /// Moves by whole months. A day that does not exist becomes the last day.
  CalendarDate addMonths(int months) {
    final first = DateTime.utc(year, month + months);
    final last = DateTime.utc(first.year, first.month + 1, 0).day;
    return CalendarDate(first.year, first.month, day < last ? day : last);
  }

  /// Days from [other] to this date. Negative if this date is earlier.
  int daysSince(CalendarDate other) => _utc.difference(other._utc).inDays;

  bool isSameMonth(CalendarDate other) =>
      year == other.year && month == other.month;

  bool operator <(CalendarDate other) => compareTo(other) < 0;
  bool operator <=(CalendarDate other) => compareTo(other) <= 0;
  bool operator >(CalendarDate other) => compareTo(other) > 0;
  bool operator >=(CalendarDate other) => compareTo(other) >= 0;

  @override
  int compareTo(CalendarDate other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is CalendarDate && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}
