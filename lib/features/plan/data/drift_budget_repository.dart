import 'package:drift/drift.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/plan_repository.dart';

final class DriftBudgetRepository implements BudgetRepository {
  DriftBudgetRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Budget>> watchAll() {
    return _db
        .select(_db.budgets)
        .watch()
        .map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<void> upsert(Budget budget) {
    return _db.transaction(() async {
      await _db
          .into(_db.budgets)
          .insertOnConflictUpdate(
            BudgetsCompanion(
              id: Value(budget.id),
              categoryId: Value(budget.categoryId),
              limitMinor: Value(budget.limitMinor),
              currencyCode: Value(budget.currencyCode),
            ),
          );
    });
  }

  @override
  Future<void> delete(String id) {
    return _db.transaction(() async {
      await (_db.delete(_db.budgets)..where((t) => t.id.equals(id))).go();
    });
  }

  Budget _toDomain(BudgetRow r) => Budget(
    id: r.id,
    categoryId: r.categoryId,
    limitMinor: r.limitMinor,
    currencyCode: r.currencyCode,
  );
}
