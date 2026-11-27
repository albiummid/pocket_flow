import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

/// Income and expense over a span of days, in one currency. Built from the
/// per-kind sums the repository computes over the whole range, so it does not
/// depend on how many rows a ledger page shows.
final class FlowTotals {
  const FlowTotals({required this.income, required this.expense});

  factory FlowTotals.fromMinor(Map<TransactionKind, int> sums, Currency c) =>
      FlowTotals(
        income: Money(sums[TransactionKind.income] ?? 0, c),
        expense: Money(sums[TransactionKind.expense] ?? 0, c),
      );

  factory FlowTotals.zero(Currency c) =>
      FlowTotals(income: Money.zero(c), expense: Money.zero(c));

  final Money income;
  final Money expense;
}
