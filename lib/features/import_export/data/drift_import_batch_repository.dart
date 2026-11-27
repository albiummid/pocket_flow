import 'package:drift/drift.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/import_export/domain/import_batch.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

final class DriftImportBatchRepository implements ImportBatchRepository {
  DriftImportBatchRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<ImportBatch>> watchAll() {
    final query = _db.select(_db.importBatches)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<void> commitBatch({
    required ImportBatch batch,
    required List<Account> newAccounts,
    required List<Transaction> transactions,
  }) {
    return _db.transaction(() async {
      for (final a in newAccounts) {
        await _db
            .into(_db.accounts)
            .insertOnConflictUpdate(
              AccountsCompanion(
                id: Value(a.id),
                name: Value(a.name),
                type: Value(a.type.name),
                currencyCode: Value(a.currencyCode),
                openingMinor: Value(a.openingMinor),
                ownerId: Value(a.ownerId),
                excludeFromTotals: Value(a.excludeFromTotals),
                archived: Value(a.archived),
                colorKey: Value(a.colorKey),
              ),
            );
      }
      for (final t in transactions) {
        await _db
            .into(_db.transactions)
            .insert(
              TransactionsCompanion(
                id: Value(t.id),
                kind: Value(t.kind.name),
                amountMinor: Value(t.amountMinor),
                currencyCode: Value(t.currencyCode),
                accountId: Value(t.accountId),
                toAccountId: Value(t.toAccountId),
                categoryId: Value(t.categoryId),
                title: Value(t.title),
                note: Value(t.note),
                occurredAt: Value(t.occurredAt),
                createdAt: Value(t.createdAt),
                source: Value(t.source.name),
                importBatchId: Value(batch.id),
                recurringId: Value(t.recurringId),
              ),
            );
      }
      await _db
          .into(_db.importBatches)
          .insert(
            ImportBatchesCompanion(
              id: Value(batch.id),
              sourceApp: Value(batch.sourceApp),
              fileName: Value(batch.fileName),
              createdAt: Value(batch.createdAt),
              rowCount: Value(batch.rowCount),
            ),
          );
    });
  }

  @override
  Future<void> undoBatch(String batchId) {
    return _db.transaction(() async {
      await (_db.delete(
        _db.transactions,
      )..where((t) => t.importBatchId.equals(batchId))).go();
      await (_db.delete(
        _db.importBatches,
      )..where((t) => t.id.equals(batchId))).go();
    });
  }

  ImportBatch _toDomain(ImportBatchRow r) => ImportBatch(
    id: r.id,
    sourceApp: r.sourceApp,
    fileName: r.fileName,
    createdAt: r.createdAt,
    rowCount: r.rowCount,
  );
}
