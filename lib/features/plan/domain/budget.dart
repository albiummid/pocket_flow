import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

part 'budget.freezed.dart';

@freezed
abstract class Budget with _$Budget {
  const factory Budget({
    required String id,
    required String categoryId,
    required int limitMinor,
    @Default('BDT') String currencyCode,
  }) = _Budget;

  const Budget._();

  Currency get currency => Currency.byCode(currencyCode);

  Money get limit => Money(limitMinor, currency);
}

final class BudgetProgressItem {
  const BudgetProgressItem({
    required this.budget,
    required this.spentMinor,
    required this.limitMinor,
    required this.remainingMinor,
    required this.ratio,
    required this.isOver,
  });

  final Budget budget;
  final int spentMinor;
  final int limitMinor;
  final int remainingMinor;
  final double ratio;
  final bool isOver;

  Money get spent => Money(spentMinor, budget.currency);
  Money get limit => Money(limitMinor, budget.currency);
  Money get remaining => Money(remainingMinor, budget.currency);
}

final class BudgetProgressSummary {
  const BudgetProgressSummary({
    required this.items,
    required this.totalSpent,
    required this.totalLimit,
    required this.onTrackCount,
    required this.overCount,
  });

  final List<BudgetProgressItem> items;
  final Money totalSpent;
  final Money totalLimit;
  final int onTrackCount;
  final int overCount;

  double get ratio => totalLimit.minor <= 0
      ? 0.0
      : (totalSpent.minor / totalLimit.minor).clamp(0.0, 1.0);

  bool get isOver => totalSpent.minor > totalLimit.minor;
}

/// Computes per-budget and overall spending progress in [base] currency.
BudgetProgressSummary computeBudgetProgress(
  List<Budget> budgets,
  List<Transaction> expenses,
  Currency base,
) {
  final spentByCategory = <String, int>{};
  for (final tx in expenses) {
    if (tx.kind != TransactionKind.expense || tx.currency != base) continue;
    final catId = tx.categoryId;
    if (catId == null) continue;
    spentByCategory[catId] = (spentByCategory[catId] ?? 0) + tx.amountMinor;
  }

  final items = <BudgetProgressItem>[];
  var totalSpentMinor = 0;
  var totalLimitMinor = 0;
  var onTrackCount = 0;
  var overCount = 0;

  for (final b in budgets) {
    if (b.currency != base) continue;
    final spentMinor = spentByCategory[b.categoryId] ?? 0;
    final limitMinor = b.limitMinor;
    final remainingMinor = limitMinor - spentMinor;
    final ratio = limitMinor <= 0
        ? 0.0
        : (spentMinor / limitMinor).clamp(0.0, 1.0);
    final isOver = spentMinor > limitMinor;

    items.add(
      BudgetProgressItem(
        budget: b,
        spentMinor: spentMinor,
        limitMinor: limitMinor,
        remainingMinor: remainingMinor,
        ratio: ratio,
        isOver: isOver,
      ),
    );

    totalSpentMinor += spentMinor;
    totalLimitMinor += limitMinor;
    if (isOver) {
      overCount++;
    } else {
      onTrackCount++;
    }
  }

  return BudgetProgressSummary(
    items: items,
    totalSpent: Money(totalSpentMinor, base),
    totalLimit: Money(totalLimitMinor, base),
    onTrackCount: onTrackCount,
    overCount: overCount,
  );
}
