import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/goal.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';

abstract interface class PlannedPaymentRepository {
  Stream<List<PlannedPayment>> watchAll();
  Future<void> upsert(PlannedPayment payment);
  Future<void> delete(String id);
}

abstract interface class BudgetRepository {
  Stream<List<Budget>> watchAll();
  Future<void> upsert(Budget budget);
  Future<void> delete(String id);
}

abstract interface class GoalRepository {
  Stream<List<Goal>> watchAll();
  Future<void> upsert(Goal goal);
  Future<void> delete(String id);
}
