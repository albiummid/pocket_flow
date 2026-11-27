import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/loans/domain/loan.dart';
import 'package:pocket_flow/features/loans/domain/loans_summary.dart';

Money tk(int taka) => Money(taka * 100, Currency.bdt);

void main() {
  final created = DateTime(2026, 11, 20);

  group('Loan entity', () {
    test('computes remainingMinor, isSettled and Money getters', () {
      final loan = Loan(
        id: 'l1',
        personName: 'Karim',
        direction: LoanDirection.lent,
        principalMinor: 2000000,
        paidMinor: 500000,
        dueDate: DateTime(2026, 12, 1),
        createdAt: created,
      );
      expect(loan.remainingMinor, 1500000);
      expect(loan.isSettled, isFalse);
      expect(loan.principal, tk(20000));
      expect(loan.paid, tk(5000));
      expect(loan.remaining, tk(15000));

      final overpaid = loan.copyWith(paidMinor: 2500000);
      expect(overpaid.remainingMinor, 0);
      expect(overpaid.isSettled, isTrue);
      expect(overpaid.remaining, tk(0));
    });
  });

  group('computeLoansSummary', () {
    test('aggregates active lent and borrowed loans in base currency', () {
      final loans = [
        Loan(
          id: 'l1',
          personName: 'Karim',
          direction: LoanDirection.lent,
          principalMinor: 2000000,
          paidMinor: 500000,
          createdAt: created,
        ),
        Loan(
          id: 'l2',
          personName: 'Sumon',
          direction: LoanDirection.lent,
          principalMinor: 1200000,
          createdAt: created,
        ),
        Loan(
          id: 'l3',
          personName: 'Rafiq',
          direction: LoanDirection.borrowed,
          principalMinor: 2000000,
          paidMinor: 750000,
          createdAt: created,
        ),
        // Settled loan should not affect counts or totals.
        Loan(
          id: 'l4',
          personName: 'Nadia',
          direction: LoanDirection.lent,
          principalMinor: 500000,
          paidMinor: 500000,
          createdAt: created,
        ),
        // Other currency should be skipped.
        Loan(
          id: 'l5',
          personName: 'Sam',
          direction: LoanDirection.lent,
          principalMinor: 10000,
          currencyCode: 'USD',
          createdAt: created,
        ),
      ];

      final summary = computeLoansSummary(loans, Currency.bdt);
      expect(summary.lentRemaining, tk(27000));
      expect(summary.borrowedRemaining, tk(12500));
      expect(summary.net, tk(14500));
      expect(summary.lentCount, 2);
      expect(summary.borrowedCount, 1);
    });

    test('returns negative net when borrowed exceeds lent', () {
      final summary = computeLoansSummary([
        Loan(
          id: 'l1',
          personName: 'Karim',
          direction: LoanDirection.lent,
          principalMinor: 500000,
          createdAt: created,
        ),
        Loan(
          id: 'l2',
          personName: 'Rafiq',
          direction: LoanDirection.borrowed,
          principalMinor: 1500000,
          createdAt: created,
        ),
      ], Currency.bdt);

      expect(summary.net, tk(-10000));
      expect(summary.net.isNegative, isTrue);
    });
  });
}
