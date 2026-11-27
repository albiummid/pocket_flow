import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/loans/domain/loan.dart';

final class LoansSummary {
  const LoansSummary({
    required this.lentRemaining,
    required this.borrowedRemaining,
    required this.net,
    required this.lentCount,
    required this.borrowedCount,
  });

  final Money lentRemaining;
  final Money borrowedRemaining;
  final Money net;
  final int lentCount;
  final int borrowedCount;
}

/// Summarises active loans in [base]. Loans in other currencies are skipped
/// until multi-currency conversion is added.
LoansSummary computeLoansSummary(List<Loan> loans, Currency base) {
  var lentMinor = 0;
  var borrowedMinor = 0;
  var lentCount = 0;
  var borrowedCount = 0;

  for (final loan in loans) {
    if (loan.currency != base || loan.isSettled) continue;
    switch (loan.direction) {
      case LoanDirection.lent:
        lentMinor += loan.remainingMinor;
        lentCount++;
      case LoanDirection.borrowed:
        borrowedMinor += loan.remainingMinor;
        borrowedCount++;
    }
  }

  final lent = Money(lentMinor, base);
  final borrowed = Money(borrowedMinor, base);
  return LoansSummary(
    lentRemaining: lent,
    borrowedRemaining: borrowed,
    net: lent - borrowed,
    lentCount: lentCount,
    borrowedCount: borrowedCount,
  );
}
