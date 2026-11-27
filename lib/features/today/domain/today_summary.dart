import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/today/domain/safe_to_spend.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

final class TodaySummary {
  const TodaySummary({
    required this.balance,
    required this.reserved,
    required this.free,
    required this.income,
    required this.expenses,
    required this.safe,
    required this.isToday,
  });

  final Money balance;
  final Money reserved;
  final Money free;

  /// Income and expenses over the selected range.
  final Money income;
  final Money expenses;
  final SafeToSpend safe;

  /// True when the range is exactly today: the hero shows safe-to-spend.
  /// Otherwise it shows total balance.
  final bool isToday;

  /// Income minus expenses over the range.
  Money get cashflow => income - expenses;
}

/// Everything the Today hero and the two cards show.
///
/// Placeholders until their features exist: nothing is reserved yet, there
/// are no planned bills, and next income is assumed on the 1st of next month.
TodaySummary buildTodaySummary({
  required List<AccountWithBalance> balances,
  required List<Transaction> selectedRange,
  required List<Transaction> today,
  required bool isToday,
  required Currency base,
  required DateTime now,
}) {
  Money sum(List<Transaction> txs, TransactionKind kind) => Money.sum(
    txs.where((t) => t.kind == kind && t.currency == base).map((t) => t.amount),
    base,
  );

  final balance = spendableTotal(balances, base);
  final reserved = Money.zero(base);
  final free = balance - reserved;

  final nextIncome = DateTime(now.year, now.month + 1, 1);
  // Calendar days, computed in UTC so a daylight-saving shift never makes a
  // day 23 or 25 hours long.
  final daysLeft = DateTime.utc(
    nextIncome.year,
    nextIncome.month,
    nextIncome.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  return TodaySummary(
    balance: balance,
    reserved: reserved,
    free: free,
    income: sum(selectedRange, TransactionKind.income),
    expenses: sum(selectedRange, TransactionKind.expense),
    safe: computeSafeToSpend(
      free: free,
      billsBeforeNextIncome: Money.zero(base),
      daysUntilNextIncome: daysLeft,
      spentToday: sum(today, TransactionKind.expense),
    ),
    isToday: isToday,
  );
}
