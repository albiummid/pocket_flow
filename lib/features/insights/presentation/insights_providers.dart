import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/insights/domain/insights_calculator.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/goal.dart';
import 'package:pocket_flow/features/plan/presentation/plan_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/presentation/transaction_providers.dart';

final monthlyInsightsProvider = Provider<InsightsReport>((ref) {
  final now = ref.watch(clockProvider).now();
  final monthStart = DateTime(now.year, now.month);
  final monthEnd = DateTime(now.year, now.month + 1);
  final txs =
      ref
          .watch(
            rangeLedgerProvider((
              start: monthStart,
              end: monthEnd,
              limit: null,
            )),
          )
          .value ??
      const <Transaction>[];
  final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
  final budgets = ref.watch(budgetsProvider).value ?? const <Budget>[];
  final goals = ref.watch(goalsProvider).value ?? const <Goal>[];
  final base = ref.watch(baseCurrencyProvider);

  return computeMonthlyInsights(
    month: now,
    transactions: txs,
    categories: categories,
    budgets: budgets,
    goals: goals,
    currency: base,
  );
});
