import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/today/domain/safe_to_spend.dart';

Money tk(int taka) => Money(taka * 100, Currency.bdt);

void main() {
  test('daily budget is what is left after bills, spread over the days until income', () {
    final s = computeSafeToSpend(
      // 88,700 now + 1,300 already spent today = 90,000 at the start of the day.
      free: tk(88700),
      billsBeforeNextIncome: tk(15000),
      daysUntilNextIncome: 15,
      spentToday: tk(1300),
    );
    expect(s.dailyBudget, tk(5000));
    expect(s.remaining, tk(3700));
    expect(s.progress, closeTo(0.26, 0.0001));
  });

  test('overspending today leaves nothing, never a negative number', () {
    final s = computeSafeToSpend(
      free: tk(25000),
      billsBeforeNextIncome: tk(0),
      daysUntilNextIncome: 10,
      spentToday: tk(5000),
    );
    expect(s.dailyBudget, tk(3000));
    expect(s.remaining, tk(0));
    expect(s.progress, 1);
  });

  test('bills bigger than free money mean a zero budget', () {
    final s = computeSafeToSpend(
      free: tk(1000),
      billsBeforeNextIncome: tk(5000),
      daysUntilNextIncome: 5,
      spentToday: tk(0),
    );
    expect(s.dailyBudget, tk(0));
    expect(s.remaining, tk(0));
    expect(s.progress, 0);
  });

  test('zero or negative days are treated as one day', () {
    final s = computeSafeToSpend(
      free: tk(1000),
      billsBeforeNextIncome: tk(0),
      daysUntilNextIncome: 0,
      spentToday: tk(0),
    );
    expect(s.dailyBudget, tk(1000));
  });

  test('today spending is counted once, not twice', () {
    // Start of day: 10,000 free, 10 days to go => 1,000 a day.
    // After spending 400 the balance is 9,600.
    final s = computeSafeToSpend(
      free: tk(9600),
      billsBeforeNextIncome: tk(0),
      daysUntilNextIncome: 10,
      spentToday: tk(400),
    );
    expect(s.dailyBudget, tk(1000));
    expect(s.remaining, tk(600));
  });
}
