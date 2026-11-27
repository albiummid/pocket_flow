import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';

void main() {
  group('groupDigits', () {
    test('lakh grouping', () {
      expect(groupDigits('248350', NumberStyle.lakh), '2,48,350');
      expect(groupDigits('1240', NumberStyle.lakh), '1,240');
      expect(groupDigits('12345678', NumberStyle.lakh), '1,23,45,678');
      expect(groupDigits('999', NumberStyle.lakh), '999');
      expect(groupDigits('0', NumberStyle.lakh), '0');
    });

    test('international grouping', () {
      expect(groupDigits('248350', NumberStyle.international), '248,350');
      expect(groupDigits('12345678', NumberStyle.international), '12,345,678');
    });
  });

  group('AmountFormat', () {
    const bdt = Currency.bdt;

    test('matches the design: symbol, space, lakh grouping', () {
      expect(
        const AmountFormat().format(const Money(24835000, bdt)),
        '৳ 2,48,350',
      );
    });

    test('negative uses a real minus sign before the symbol', () {
      expect(
        const AmountFormat().format(const Money(-840000, bdt)),
        '\u2212৳ 8,400',
      );
    });

    test('paisa shown only when needed, or always on request', () {
      expect(const AmountFormat().format(const Money(124000, bdt)), '৳ 1,240');
      expect(
        const AmountFormat().format(const Money(124050, bdt)),
        '৳ 1,240.50',
      );
      expect(
        const AmountFormat(minor: MinorDisplay.always)
            .format(const Money(124000, bdt)),
        '৳ 1,240.00',
      );
    });

    test('Bangla digits and international grouping', () {
      expect(
        const AmountFormat(bangla: true).format(const Money(24835000, bdt)),
        '৳ ২,৪৮,৩৫০',
      );
      expect(
        const AmountFormat(style: NumberStyle.international)
            .format(const Money(24835000, bdt)),
        '৳ 248,350',
      );
    });

    test('symbol can be left out', () {
      expect(
        const AmountFormat(symbol: false).format(const Money(124000, bdt)),
        '1,240',
      );
    });
  });

  test('Bangla digits round trip', () {
    expect(toBanglaDigits('1240.50'), '১২৪০.৫০');
    expect(fromBanglaDigits('১২৪০.৫০'), '1240.50');
    expect(fromBanglaDigits('bazar ১২'), 'bazar 12');
  });
}
