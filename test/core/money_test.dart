import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';

void main() {
  const bdt = Currency.bdt;

  group('parse', () {
    test('whole, fractional and negative amounts', () {
      expect(Money.parse('1240', bdt).minor, 124000);
      expect(Money.parse('1240.5', bdt).minor, 124050);
      expect(Money.parse('-8400.00', bdt).minor, -840000);
      expect(Money.parse('+3', bdt).minor, 300);
    });

    test('refuses more decimals than the currency has instead of rounding', () {
      expect(() => Money.parse('1.234', bdt), throwsFormatException);
    });

    test('refuses text that is not an amount', () {
      expect(() => Money.parse('12a', bdt), throwsFormatException);
      expect(() => Money.parse('', bdt), throwsFormatException);
    });
  });

  group('arithmetic', () {
    test('adds, subtracts, negates and multiplies by a quantity', () {
      expect(
        const Money(100, bdt) + const Money(250, bdt),
        const Money(350, bdt),
      );
      expect(
        const Money(100, bdt) - const Money(250, bdt),
        const Money(-150, bdt),
      );
      expect(-const Money(100, bdt), const Money(-100, bdt));
      expect(const Money(1200, bdt) * 13, const Money(15600, bdt));
    });

    test('mixing currencies throws', () {
      expect(
        () => const Money(1, bdt) + const Money(1, Currency.usd),
        throwsA(isA<CurrencyMismatch>()),
      );
      expect(
        () => const Money(1, bdt).compareTo(const Money(1, Currency.usd)),
        throwsA(isA<CurrencyMismatch>()),
      );
    });

    test('sum of nothing is zero in the given currency', () {
      expect(Money.sum(const [], bdt), const Money.zero(bdt));
    });

    test('max clamps', () {
      expect(
        const Money(-5, bdt).max(const Money.zero(bdt)),
        const Money.zero(bdt),
      );
      expect(
        const Money(7, bdt).max(const Money.zero(bdt)),
        const Money(7, bdt),
      );
    });
  });

  group('convert', () {
    test('USD to BDT at 122.50', () {
      const rate = ExchangeRate(from: Currency.usd, to: bdt, micros: 122500000);
      expect(
        const Money(10000, Currency.usd).convert(rate),
        const Money(1225000, bdt),
      );
    });

    test('BDT to USD at 0.0082', () {
      const rate = ExchangeRate(from: bdt, to: Currency.usd, micros: 8200);
      expect(
        const Money(1225000, bdt).convert(rate),
        const Money(10045, Currency.usd),
      );
    });

    test('rounds half away from zero', () {
      const half = ExchangeRate(from: bdt, to: bdt, micros: 500000);
      expect(const Money(1, bdt).convert(half), const Money(1, bdt));
      expect(const Money(-1, bdt).convert(half), const Money(-1, bdt));
    });

    test('rate for another currency is refused', () {
      const rate = ExchangeRate(from: Currency.usd, to: bdt, micros: 1000000);
      expect(
        () => const Money(1, bdt).convert(rate),
        throwsA(isA<CurrencyMismatch>()),
      );
    });
  });

  test('toString is readable in logs', () {
    expect(const Money(124050, bdt).toString(), 'BDT 1240.50');
    expect(const Money(-5, bdt).toString(), 'BDT -0.05');
  });
}
