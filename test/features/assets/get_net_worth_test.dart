import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/assets/domain/get_net_worth.dart';

Money _tk(int taka) => Money(taka * 100, Currency.bdt);

void main() {
  const useCase = GetNetWorth();

  test('computes money and total net worth across all asset buckets', () {
    final result = useCase(
      spendable: _tk(248350),
      cardDues: _tk(8400),
      savings: _tk(120000),
      goldValue: _tk(50000),
      loansLent: _tk(10000),
      loansBorrowed: _tk(20900),
    );

    expect(result.money, _tk(239950));
    expect(result.total, _tk(239950 + 120000 + 50000 + 10000 - 20900));
  });

  test('returns negative net worth when liabilities exceed assets', () {
    final result = useCase(
      spendable: _tk(1000),
      cardDues: _tk(3000),
      savings: _tk(0),
      goldValue: _tk(0),
      loansLent: _tk(0),
      loansBorrowed: _tk(5000),
    );

    expect(result.money, _tk(-2000));
    expect(result.total, _tk(-7000));
    expect(result.total.isNegative, isTrue);
  });
}
