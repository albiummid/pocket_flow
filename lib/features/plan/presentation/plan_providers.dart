import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/goal.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/presentation/transaction_providers.dart';

final plannedPaymentsProvider =
    StreamProvider.autoDispose<List<PlannedPayment>>(
      (ref) => ref.watch(plannedPaymentRepositoryProvider).watchAll(),
    );

final budgetsProvider = StreamProvider.autoDispose<List<Budget>>(
  (ref) => ref.watch(budgetRepositoryProvider).watchAll(),
);

final goalsProvider = StreamProvider.autoDispose<List<Goal>>(
  (ref) => ref.watch(goalRepositoryProvider).watchAll(),
);

/// Budget spending progress for the current calendar month (from [clockProvider]).
final budgetProgressProvider =
    Provider.autoDispose<AsyncValue<BudgetProgressSummary>>((ref) {
      final now = ref.watch(clockProvider).now();
      final monthStart = DateTime(now.year, now.month, 1);
      final monthEnd = DateTime(now.year, now.month + 1, 0);
      final budgets = ref.watch(budgetsProvider);
      final txs = ref.watch(
        rangeLedgerProvider((start: monthStart, end: monthEnd, limit: null)),
      );
      if (budgets.hasError) {
        return AsyncError(budgets.error!, budgets.stackTrace!);
      }
      if (txs.hasError) {
        return AsyncError(txs.error!, txs.stackTrace!);
      }
      final b = budgets.value;
      final t = txs.value;
      if (b == null || t == null) return const AsyncLoading();
      final base = ref.watch(baseCurrencyProvider);
      return AsyncData(
        computeBudgetProgress(
          b,
          t.where((tx) => tx.kind == TransactionKind.expense).toList(),
          base,
        ),
      );
    });
