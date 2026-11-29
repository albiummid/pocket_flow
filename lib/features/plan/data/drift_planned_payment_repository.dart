import 'package:drift/drift.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/plan/domain/plan_repository.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

final class DriftPlannedPaymentRepository implements PlannedPaymentRepository {
  DriftPlannedPaymentRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<PlannedPayment>> watchAll() {
    final query = _db.select(_db.plannedPayments)
      ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<void> upsert(PlannedPayment payment) {
    return _db.transaction(() async {
      await _db
          .into(_db.plannedPayments)
          .insertOnConflictUpdate(
            PlannedPaymentsCompanion(
              id: Value(payment.id),
              title: Value(payment.title),
              kind: Value(payment.kind.name),
              amountMinor: Value(payment.amountMinor),
              currencyCode: Value(payment.currencyCode),
              accountId: Value(payment.accountId),
              categoryId: Value(payment.categoryId),
              dueDate: Value(payment.dueDate),
              repeat: Value(payment.repeat.name),
              autoRecord: Value(payment.autoRecord),
              remindOffsets: Value(payment.remindOffsets.join(',')),
              status: Value(payment.status.name),
              paidAt: Value(payment.paidAt),
            ),
          );
    });
  }

  @override
  Future<void> delete(String id) {
    return _db.transaction(() async {
      await (_db.delete(
        _db.plannedPayments,
      )..where((t) => t.id.equals(id))).go();
    });
  }

  PlannedPayment _toDomain(PlannedPaymentRow r) => PlannedPayment(
    id: r.id,
    title: r.title,
    kind: TransactionKind.values.byName(r.kind),
    amountMinor: r.amountMinor,
    currencyCode: r.currencyCode,
    accountId: r.accountId,
    categoryId: r.categoryId,
    dueDate: r.dueDate,
    repeat: RepeatRule.values.byName(r.repeat),
    autoRecord: r.autoRecord,
    remindOffsets: _parseOffsets(r.remindOffsets),
    status: PlannedStatus.values.byName(r.status),
    paidAt: r.paidAt,
  );

  List<int> _parseOffsets(String raw) {
    if (raw.trim().isEmpty) return const [];
    return [
      for (final part in raw.split(','))
        if (int.tryParse(part.trim()) != null) int.parse(part.trim()),
    ];
  }
}
