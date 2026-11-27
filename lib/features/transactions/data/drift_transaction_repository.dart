import 'package:drift/drift.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction_repository.dart';

final class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Transaction>> watchRange(
    DateTime fromInclusive,
    DateTime toExclusive,
  ) {
    final query = _db.select(_db.transactions)
      ..where(
        (t) =>
            t.occurredAt.isBiggerOrEqualValue(fromInclusive) &
            t.occurredAt.isSmallerThanValue(toExclusive),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<Transaction>> watchByAccount(String accountId) {
    final query = _db.select(_db.transactions)
      ..where(
        (t) => t.accountId.equals(accountId) | t.toAccountId.equals(accountId),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<Transaction?> byId(String id) async {
    final row = await (_db.select(
      _db.transactions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  /// Folds every transaction in Dart. Fine for a personal ledger; if it ever
  /// shows up in a profile, move it into a SQL view.
  ///
  /// Transfers assume both accounts share a currency. A cross-currency
  /// transfer needs a stored destination amount (add `toAmountMinor`).
  @override
  Stream<Map<String, int>> watchNetFlowMinorByAccount() {
    return _db.select(_db.transactions).watch().map((rows) {
      final flow = <String, int>{};
      for (final r in rows) {
        switch (TransactionKind.values.byName(r.kind)) {
          case TransactionKind.income:
            flow[r.accountId] = (flow[r.accountId] ?? 0) + r.amountMinor;
          case TransactionKind.expense:
            flow[r.accountId] = (flow[r.accountId] ?? 0) - r.amountMinor;
          case TransactionKind.transfer:
            flow[r.accountId] = (flow[r.accountId] ?? 0) - r.amountMinor;
            final to = r.toAccountId;
            if (to != null) flow[to] = (flow[to] ?? 0) + r.amountMinor;
        }
      }
      return flow;
    });
  }

  @override
  Future<void> add(Transaction t) {
    // One database transaction: balance-affecting writes are all or nothing.
    return _db.transaction(() async {
      await _db
          .into(_db.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: t.id,
              kind: t.kind.name,
              amountMinor: t.amountMinor,
              currencyCode: t.currencyCode,
              accountId: t.accountId,
              toAccountId: Value(t.toAccountId),
              categoryId: Value(t.categoryId),
              title: Value(t.title),
              note: Value(t.note),
              occurredAt: t.occurredAt,
              createdAt: t.createdAt,
              source: Value(t.source.name),
              importBatchId: Value(t.importBatchId),
              recurringId: Value(t.recurringId),
            ),
          );
    });
  }

  @override
  Future<void> update(Transaction t) {
    return _db.transaction(() async {
      await (_db.update(
        _db.transactions,
      )..where((row) => row.id.equals(t.id))).write(
        TransactionsCompanion(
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
          importBatchId: Value(t.importBatchId),
          recurringId: Value(t.recurringId),
        ),
      );
    });
  }

  @override
  Future<void> delete(String id) {
    return _db.transaction(() async {
      await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
    });
  }

  Transaction _toDomain(TransactionRow r) => Transaction(
    id: r.id,
    kind: TransactionKind.values.byName(r.kind),
    amountMinor: r.amountMinor,
    currencyCode: r.currencyCode,
    accountId: r.accountId,
    toAccountId: r.toAccountId,
    categoryId: r.categoryId,
    title: r.title,
    note: r.note,
    occurredAt: r.occurredAt,
    createdAt: r.createdAt,
    source: TransactionSource.values.byName(r.source),
    importBatchId: r.importBatchId,
    recurringId: r.recurringId,
  );
}
