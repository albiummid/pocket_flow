import 'package:drift/drift.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/plan/domain/goal.dart';
import 'package:pocket_flow/features/plan/domain/plan_repository.dart';

final class DriftGoalRepository implements GoalRepository {
  DriftGoalRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Goal>> watchAll() {
    return _db
        .select(_db.goals)
        .watch()
        .map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<void> upsert(Goal goal) {
    return _db.transaction(() async {
      await _db
          .into(_db.goals)
          .insertOnConflictUpdate(
            GoalsCompanion(
              id: Value(goal.id),
              name: Value(goal.name),
              targetMinor: Value(goal.targetMinor),
              savedMinor: Value(goal.savedMinor),
              currencyCode: Value(goal.currencyCode),
              accountId: Value(goal.accountId),
              colorKey: Value(goal.colorKey),
              deadline: Value(goal.deadline),
            ),
          );
    });
  }

  @override
  Future<void> delete(String id) {
    return _db.transaction(() async {
      await (_db.delete(_db.goals)..where((t) => t.id.equals(id))).go();
    });
  }

  Goal _toDomain(GoalRow r) => Goal(
    id: r.id,
    name: r.name,
    targetMinor: r.targetMinor,
    savedMinor: r.savedMinor,
    currencyCode: r.currencyCode,
    accountId: r.accountId,
    colorKey: r.colorKey,
    deadline: r.deadline,
  );
}
