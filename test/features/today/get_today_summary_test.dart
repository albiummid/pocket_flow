import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/today/domain/get_today_summary.dart';
import 'package:pocket_flow/features/transactions/domain/flow_totals.dart';

Money _tk(int taka) => Money(taka * 100, Currency.bdt);

void main() {
  test(
    'computes spendable balance, flow totals and safe-to-spend from clock',
    () {
      // 25 Nov -> 1 Dec is 6 days.
      final useCase = GetTodaySummary(
        clock: FixedClock(DateTime(2026, 11, 25)),
      );
      final balances = [
        AccountWithBalance(
          const Account(id: 'bank', name: 'Bank', type: AccountType.bank),
          _tk(10000),
        ),
        AccountWithBalance(
          const Account(id: 'cash', name: 'Cash', type: AccountType.cash),
          _tk(1400),
        ),
        AccountWithBalance(
          const Account(
            id: 'archived',
            name: 'Old',
            type: AccountType.wallet,
            archived: true,
          ),
          _tk(5000),
        ),
        AccountWithBalance(
          const Account(
            id: 'excluded',
            name: 'Excluded',
            type: AccountType.wallet,
            excludeFromTotals: true,
          ),
          _tk(5000),
        ),
        AccountWithBalance(
          const Account(id: 'card', name: 'Card', type: AccountType.creditCard),
          _tk(-2000),
        ),
        AccountWithBalance(
          const Account(id: 'savings', name: 'DPS', type: AccountType.savings),
          _tk(20000),
        ),
      ];

      final summary = useCase(
        balances: balances,
        range: FlowTotals(income: _tk(5000), expense: _tk(600)),
        spentToday: _tk(600),
        isToday: true,
        base: Currency.bdt,
      );

      expect(summary.balance, _tk(11400));
      expect(summary.reserved, _tk(0));
      expect(summary.free, _tk(11400));
      expect(summary.income, _tk(5000));
      expect(summary.expenses, _tk(600));
      expect(summary.cashflow, _tk(4400));
      expect(summary.isToday, isTrue);
      // Start of day = 11,400 + 600 = 12,000 over 6 days = 2,000/day;
      // remaining = 2,000 - 600 = 1,400.
      expect(summary.safe.dailyBudget, _tk(2000));
      expect(summary.safe.remaining, _tk(1400));
    },
  );

  test('preserves range totals and isToday flag for multi-day ranges', () {
    final useCase = GetTodaySummary(clock: FixedClock(DateTime(2026, 11, 25)));
    final summary = useCase(
      balances: [
        AccountWithBalance(
          const Account(id: 'cash', name: 'Cash', type: AccountType.cash),
          _tk(5000),
        ),
      ],
      range: FlowTotals(income: _tk(8000), expense: _tk(3500)),
      spentToday: _tk(500),
      isToday: false,
      base: Currency.bdt,
    );

    expect(summary.isToday, isFalse);
    expect(summary.income, _tk(8000));
    expect(summary.expenses, _tk(3500));
    expect(summary.cashflow, _tk(4500));
  });
}
