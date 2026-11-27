/// A currency and how many minor-unit digits it has (BDT: paisa, 2 digits).
final class Currency {
  const Currency(this.code, this.symbol, {this.minorDigits = 2});

  final String code;
  final String symbol;
  final int minorDigits;

  /// Minor units in one major unit: 100 for BDT.
  int get factor {
    var f = 1;
    for (var i = 0; i < minorDigits; i++) {
      f *= 10;
    }
    return f;
  }

  static const bdt = Currency('BDT', '৳');
  static const usd = Currency('USD', r'$');
  static const inr = Currency('INR', '₹');
  static const sar = Currency('SAR', 'SAR');
  static const aed = Currency('AED', 'AED');
  static const gbp = Currency('GBP', '£');
  static const eur = Currency('EUR', '€');

  static const all = <Currency>[bdt, usd, inr, sar, aed, gbp, eur];

  static Currency byCode(String code) {
    for (final c in all) {
      if (c.code == code) return c;
    }
    throw ArgumentError.value(code, 'code', 'Unknown currency');
  }

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}

class CurrencyMismatch implements Exception {
  const CurrencyMismatch(this.a, this.b);

  final Currency a;
  final Currency b;

  @override
  String toString() => 'CurrencyMismatch: ${a.code} vs ${b.code}';
}

/// An amount of money as an integer count of minor units. Never a double.
final class Money implements Comparable<Money> {
  const Money(this.minor, this.currency);

  const Money.zero(this.currency) : minor = 0;

  /// Parses a plain decimal such as `1240`, `1240.5` or `-8400.00`.
  /// More fractional digits than the currency has is a [FormatException]:
  /// silently rounding money is how ledgers drift.
  factory Money.parse(String text, Currency currency) {
    final s = text.trim();
    final m = RegExp(r'^([+-]?)(\d+)(?:\.(\d+))?$').firstMatch(s);
    if (m == null) throw FormatException('Not an amount', text);
    final frac = m.group(3) ?? '';
    if (frac.length > currency.minorDigits) {
      throw FormatException('Too many decimal places', text);
    }
    final padded = frac.padRight(currency.minorDigits, '0');
    final minor = int.parse(m.group(2)! + padded);
    return Money(m.group(1) == '-' ? -minor : minor, currency);
  }

  final int minor;
  final Currency currency;

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;
  bool get isPositive => minor > 0;

  Money operator +(Money other) {
    _requireSame(other);
    return Money(minor + other.minor, currency);
  }

  Money operator -(Money other) {
    _requireSame(other);
    return Money(minor - other.minor, currency);
  }

  Money operator -() => Money(-minor, currency);

  /// Multiply by a whole number (quantity).
  Money operator *(int quantity) => Money(minor * quantity, currency);

  Money abs() => isNegative ? Money(-minor, currency) : this;

  Money max(Money other) => this >= other ? this : other;

  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;
  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;

  /// Sum of [items]; an empty sum is zero in [currency].
  static Money sum(Iterable<Money> items, Currency currency) {
    var total = Money.zero(currency);
    for (final m in items) {
      total += m;
    }
    return total;
  }

  /// Converts with an explicit [rate]; rounds half away from zero.
  Money convert(ExchangeRate rate) {
    if (rate.from != currency) throw CurrencyMismatch(currency, rate.from);
    final num =
        BigInt.from(minor) *
        BigInt.from(rate.micros) *
        BigInt.from(10).pow(rate.to.minorDigits);
    final den =
        BigInt.from(1000000) * BigInt.from(10).pow(currency.minorDigits);
    return Money(_divRound(num, den).toInt(), rate.to);
  }

  void _requireSame(Money other) {
    if (other.currency != currency) {
      throw CurrencyMismatch(currency, other.currency);
    }
  }

  @override
  int compareTo(Money other) {
    _requireSame(other);
    return minor.compareTo(other.minor);
  }

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() {
    final sign = minor < 0 ? '-' : '';
    final abs = minor.abs();
    final whole = abs ~/ currency.factor;
    final frac = (abs % currency.factor).toString().padLeft(
      currency.minorDigits,
      '0',
    );
    return currency.minorDigits == 0
        ? '${currency.code} $sign$whole'
        : '${currency.code} $sign$whole.$frac';
  }
}

/// 1 [from] = micros / 1,000,000 [to]. Integers only, so rates are exact.
final class ExchangeRate {
  const ExchangeRate({
    required this.from,
    required this.to,
    required this.micros,
  });

  final Currency from;
  final Currency to;
  final int micros;
}

BigInt _divRound(BigInt n, BigInt d) {
  final neg = n.isNegative != d.isNegative;
  final a = n.abs();
  final b = d.abs();
  final q = (a * BigInt.two + b) ~/ (b * BigInt.two); // round half up on |n/d|
  return neg ? -q : q;
}
