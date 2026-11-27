import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/assets/domain/net_worth.dart';

Money tk(int taka) => Money(taka * 100, Currency.bdt);

void main() {
  test(
    'money is spendable minus card dues; net worth adds everything else',
    () {
      final w = computeNetWorth(
        spendable: tk(248350),
        cardDues: tk(8400),
        savings: tk(120000),
        goldValue: tk(50000),
        loansLent: tk(10000),
        loansBorrowed: tk(20900),
      );
      expect(w.money, tk(239950));
      expect(w.total, tk(239950 + 120000 + 50000 + 10000 - 20900));
    },
  );

  test('owing more than you own gives a negative net worth', () {
    final w = computeNetWorth(
      spendable: tk(1000),
      cardDues: tk(0),
      savings: tk(0),
      goldValue: tk(0),
      loansLent: tk(0),
      loansBorrowed: tk(5000),
    );
    expect(w.total.isNegative, isTrue);
  });
}
