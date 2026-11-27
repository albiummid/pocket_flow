import 'package:pocket_flow/core/money.dart';

final class SafeToSpend {
  const SafeToSpend({
    required this.dailyBudget,
    required this.spentToday,
    required this.remaining,
  });

  final Money dailyBudget;
  final Money spentToday;

  /// What can still be spent today (never below zero).
  final Money remaining;

  /// Fraction of today's budget already spent, 0 to 1. For the progress bar.
  double get progress {
    if (dailyBudget.minor <= 0) return spentToday.isPositive ? 1 : 0;
    final p = spentToday.minor / dailyBudget.minor;
    return p < 0 ? 0 : (p > 1 ? 1 : p);
  }
}

/// Rule (confirmed, see docs/decisions.md):
///
///   dailyBudget = (free + spentToday - billsBeforeNextIncome)
///                 / daysUntilNextIncome
///   remaining   = max(0, dailyBudget - spentToday)
///
/// [free] is spendable money minus reserved money, read from CURRENT balances,
/// which already have today's spending taken out. Adding [spentToday] back
/// gives the money available at the start of the day, so today's spending is
/// counted once (against the budget) and not twice.
SafeToSpend computeSafeToSpend({
  required Money free,
  required Money billsBeforeNextIncome,
  required int daysUntilNextIncome,
  required Money spentToday,
}) {
  final days = daysUntilNextIncome < 1 ? 1 : daysUntilNextIncome;
  final pool = (free + spentToday - billsBeforeNextIncome).max(
    Money.zero(free.currency),
  );
  final daily = Money(pool.minor ~/ days, free.currency);
  final remaining = (daily - spentToday).max(Money.zero(free.currency));
  return SafeToSpend(
    dailyBudget: daily,
    spentToday: spentToday,
    remaining: remaining,
  );
}
