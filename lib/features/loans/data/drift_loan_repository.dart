import 'package:drift/drift.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/loans/domain/loan.dart';
import 'package:pocket_flow/features/loans/domain/loan_repository.dart';

final class DriftLoanRepository implements LoanRepository {
  DriftLoanRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Loan>> watchAll() {
    final query = _db.select(_db.loans)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<void> upsert(Loan loan) {
    return _db.transaction(() async {
      await _db
          .into(_db.loans)
          .insertOnConflictUpdate(
            LoansCompanion(
              id: Value(loan.id),
              personName: Value(loan.personName),
              direction: Value(loan.direction.name),
              principalMinor: Value(loan.principalMinor),
              paidMinor: Value(loan.paidMinor),
              currencyCode: Value(loan.currencyCode),
              dueDate: Value(loan.dueDate),
              note: Value(loan.note),
              createdAt: Value(loan.createdAt),
            ),
          );
    });
  }

  @override
  Future<void> recordPayment(String id, int amountMinor) {
    if (amountMinor <= 0) return Future.value();
    return _db.transaction(() async {
      final row = await (_db.select(
        _db.loans,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row == null) return;
      final nextPaid = (row.paidMinor + amountMinor).clamp(
        0,
        row.principalMinor,
      );
      await (_db.update(_db.loans)..where((t) => t.id.equals(id))).write(
        LoansCompanion(paidMinor: Value(nextPaid)),
      );
    });
  }

  @override
  Future<void> delete(String id) {
    return _db.transaction(() async {
      await (_db.delete(_db.loans)..where((t) => t.id.equals(id))).go();
    });
  }

  Loan _toDomain(LoanRow r) => Loan(
    id: r.id,
    personName: r.personName,
    direction: LoanDirection.values.byName(r.direction),
    principalMinor: r.principalMinor,
    paidMinor: r.paidMinor,
    currencyCode: r.currencyCode,
    dueDate: r.dueDate,
    note: r.note,
    createdAt: r.createdAt,
  );
}
