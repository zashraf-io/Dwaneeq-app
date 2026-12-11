/// A currency and the number of digits after its decimal point.
final class Currency {
  const Currency._(this.code, this.decimals);

  static const egp = Currency._('EGP', 2);
  static const usd = Currency._('USD', 2);
  static const sar = Currency._('SAR', 2);
  static const aed = Currency._('AED', 2);
  static const eur = Currency._('EUR', 2);
  static const gbp = Currency._('GBP', 2);
  static const kwd = Currency._('KWD', 3);

  static const all = [egp, usd, sar, aed, eur, gbp, kwd];

  final String code;
  final int decimals;

  static Currency of(String code) => all.firstWhere(
    (c) => c.code == code,
    orElse: () => throw ArgumentError.value(code, 'code', 'Unknown currency'),
  );

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}

/// An exact amount, stored as a whole number of the smallest unit.
final class Money implements Comparable<Money> {
  const Money(this.minor, this.currency);

  const Money.zero(this.currency) : minor = 0;

  /// Reads text such as `12`, `12.5` or `-3.25`. Extra decimals are an error,
  /// never rounded away.
  factory Money.parse(String text, Currency currency) {
    final match = RegExp(r'^(-?)(\d+)(?:\.(\d+))?$').firstMatch(text.trim());
    final fraction = match?.group(3) ?? '';
    if (match == null || fraction.length > currency.decimals) {
      throw FormatException('Not a valid $currency amount', text);
    }
    final digits = match.group(2)! + fraction.padRight(currency.decimals, '0');
    final value = int.parse(digits);
    return Money(match.group(1) == '-' ? -value : value, currency);
  }

  final int minor;
  final Currency currency;

  bool get isZero => minor == 0;
  bool get isPositive => minor > 0;
  bool get isNegative => minor < 0;

  Money operator +(Money other) => Money(minor + _same(other), currency);
  Money operator -(Money other) => Money(minor - _same(other), currency);
  Money operator -() => Money(-minor, currency);

  bool operator <(Money other) => minor < _same(other);
  bool operator >(Money other) => minor > _same(other);

  Money abs() => Money(minor.abs(), currency);

  int _same(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Cannot combine $currency with ${other.currency}');
    }
    return other.minor;
  }

  @override
  int compareTo(Money other) => minor.compareTo(_same(other));

  /// The amount without its currency, for example `-12.50`.
  String toDecimalString() {
    final digits = minor.abs().toString().padLeft(currency.decimals + 1, '0');
    final point = digits.length - currency.decimals;
    final sign = minor < 0 ? '-' : '';
    return '$sign${digits.substring(0, point)}.${digits.substring(point)}';
  }

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => '${toDecimalString()} $currency';
}

/// An exact exchange rate: how much base currency one unit is worth.
final class Rate {
  Rate._(this._unscaled, this._scale);

  factory Rate.parse(String text) {
    final match = RegExp(r'^(\d+)(?:\.(\d+))?$').firstMatch(text.trim());
    if (match == null) throw FormatException('Not a valid rate', text);
    final fraction = (match.group(2) ?? '').replaceFirst(RegExp(r'0+$'), '');
    final unscaled = BigInt.parse(match.group(1)! + fraction);
    if (unscaled == BigInt.zero) {
      throw FormatException('A rate must be above zero', text);
    }
    return Rate._(unscaled, fraction.length);
  }

  /// How many [to] one [from] is worth, when both are given as units per one
  /// US dollar. Keeps ten decimals.
  factory Rate.between({required Rate from, required Rate to}) {
    const decimals = 10;
    final value =
        (to._unscaled * _pow10(from._scale + decimals)) ~/
        (from._unscaled * _pow10(to._scale));
    final digits = value.toString().padLeft(decimals + 1, '0');
    final point = digits.length - decimals;
    return Rate.parse(
      '${digits.substring(0, point)}.${digits.substring(point)}',
    );
  }

  static final one = Rate._(BigInt.one, 0);

  final BigInt _unscaled;
  final int _scale;

  /// The value of [amount] in [base], rounded to its smallest unit.
  Money convert(Money amount, Currency base) {
    final numerator =
        BigInt.from(amount.minor) * _unscaled * _pow10(base.decimals);
    final denominator = _pow10(_scale + amount.currency.decimals);
    return Money(_divideRounded(numerator, denominator), base);
  }

  @override
  bool operator ==(Object other) =>
      other is Rate && other._unscaled == _unscaled && other._scale == _scale;

  @override
  int get hashCode => Object.hash(_unscaled, _scale);

  /// Exact text, safe to store and read back.
  @override
  String toString() {
    if (_scale == 0) return '$_unscaled';
    final digits = _unscaled.toString().padLeft(_scale + 1, '0');
    final point = digits.length - _scale;
    return '${digits.substring(0, point)}.${digits.substring(point)}';
  }
}

/// `value * part / whole`, rounded half away from zero, without overflow.
int proportion(int value, int part, int whole) =>
    _divideRounded(BigInt.from(value) * BigInt.from(part), BigInt.from(whole));

BigInt _pow10(int exponent) => BigInt.from(10).pow(exponent);

int _divideRounded(BigInt numerator, BigInt denominator) {
  final two = BigInt.two;
  final size =
      (numerator.abs() * two + denominator.abs()) ~/ (denominator.abs() * two);
  final result = numerator.sign * denominator.sign < 0 ? -size : size;
  if (!result.isValidInt) throw RangeError('The amount is too large');
  return result.toInt();
}
