import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/goal.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

final class CategorySpendItem {
  const CategorySpendItem({
    required this.categoryId,
    required this.nameEn,
    required this.nameBn,
    required this.colorKey,
    required this.spentMinor,
    required this.ratioOfTop,
  });

  final String categoryId;
  final String nameEn;
  final String nameBn;
  final String colorKey;
  final int spentMinor;
  final double ratioOfTop;

  String name({required bool bangla}) => bangla ? nameBn : nameEn;
}

final class InsightsReport {
  const InsightsReport({
    required this.healthScore,
    required this.incomeMinor,
    required this.expenseMinor,
    required this.dailySpendMinor,
    required this.dailyLevel,
    required this.topCategories,
  });

  final int healthScore;
  final int incomeMinor;
  final int expenseMinor;
  final Map<int, int> dailySpendMinor;
  final Map<int, int> dailyLevel;
  final List<CategorySpendItem> topCategories;
}

/// Computes monthly insights, spending heatmap levels (0..4), and a 0-100
/// financial health score from stored ledger facts.
InsightsReport computeMonthlyInsights({
  required DateTime month,
  required List<Transaction> transactions,
  required List<Category> categories,
  required List<Budget> budgets,
  required List<Goal> goals,
  required Currency currency,
}) {
  var incomeMinor = 0;
  var expenseMinor = 0;
  final dailySpend = <int, int>{};
  final catSpend = <String, int>{};

  for (final tx in transactions) {
    if (tx.currencyCode != currency.code) continue;
    if (tx.occurredAt.year != month.year ||
        tx.occurredAt.month != month.month) {
      continue;
    }
    if (tx.kind == TransactionKind.income) {
      incomeMinor += tx.amountMinor;
    } else if (tx.kind == TransactionKind.expense) {
      expenseMinor += tx.amountMinor;
      dailySpend[tx.occurredAt.day] =
          (dailySpend[tx.occurredAt.day] ?? 0) + tx.amountMinor;
      final cid = tx.categoryId ?? 'uncategorized';
      catSpend[cid] = (catSpend[cid] ?? 0) + tx.amountMinor;
    }
  }

  var maxDaily = 0;
  for (final v in dailySpend.values) {
    if (v > maxDaily) maxDaily = v;
  }

  final levels = <int, int>{};
  final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
  for (var d = 1; d <= daysInMonth; d++) {
    final spend = dailySpend[d] ?? 0;
    if (spend <= 0 || maxDaily <= 0) {
      levels[d] = 0;
    } else {
      final bucket = ((spend * 4 + maxDaily - 1) ~/ maxDaily).clamp(1, 4);
      levels[d] = bucket;
    }
  }

  final catById = {for (final c in categories) c.id: c};
  final sortedCats = catSpend.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final topSpend = sortedCats.isEmpty ? 0 : sortedCats.first.value;

  final topCategories = <CategorySpendItem>[
    for (final e in sortedCats.take(5))
      CategorySpendItem(
        categoryId: e.key,
        nameEn: catById[e.key]?.nameEn ?? 'Other',
        nameBn: catById[e.key]?.nameBn ?? 'অন্যান্য',
        colorKey: catById[e.key]?.colorKey ?? 'indigo',
        spentMinor: e.value,
        ratioOfTop: topSpend > 0 ? e.value / topSpend : 0,
      ),
  ];

  // Health score: 40 pts savings rate + 30 pts budgets on track + 30 pts reserves.
  var score = 40;
  if (incomeMinor > 0) {
    final savingsRate = ((incomeMinor - expenseMinor) * 40 ~/ incomeMinor)
        .clamp(0, 40);
    score = 20 + savingsRate;
  }
  if (budgets.isNotEmpty) {
    var onTrack = 0;
    for (final b in budgets) {
      if ((catSpend[b.categoryId] ?? 0) <= b.limitMinor) onTrack++;
    }
    score += (onTrack * 20 ~/ budgets.length);
  } else {
    score += 15;
  }
  if (goals.isNotEmpty) {
    final totalTarget = goals.fold<int>(0, (s, g) => s + g.targetMinor);
    final totalSaved = goals.fold<int>(0, (s, g) => s + g.savedMinor);
    if (totalTarget > 0) {
      score += ((totalSaved * 20) ~/ totalTarget).clamp(0, 20);
    }
  }

  return InsightsReport(
    healthScore: score.clamp(0, 100),
    incomeMinor: incomeMinor,
    expenseMinor: expenseMinor,
    dailySpendMinor: dailySpend,
    dailyLevel: levels,
    topCategories: topCategories,
  );
}
