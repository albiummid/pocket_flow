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
    DateTime toExclusive, {
    int? limit,
    int? offset,
  }) {
    final query = _db.select(_db.transactions)
      ..where(
        (t) =>
            t.occurredAt.isBiggerOrEqualValue(fromInclusive) &
            t.occurredAt.isSmallerThanValue(toExclusive),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.occurredAt),
        (t) => OrderingTerm.desc(t.id),
      ]);
    // SQLite treats LIMIT -1 as no limit, so an offset alone still works.
    if (limit != null || offset != null) {
      query.limit(limit ?? -1, offset: offset);
    }
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  /// Totals per kind, summed in SQLite over the whole range so a paged list
  /// never changes them.
  @override
  Stream<Map<TransactionKind, int>> watchSumRangeMinor(
    DateTime fromInclusive,
    DateTime toExclusive, {
    required String currencyCode,
  }) {
    return _db
        .customSelect(
          '''
          SELECT kind, SUM(amount_minor) AS total
          FROM transactions
          WHERE occurred_at >= ?1 AND occurred_at < ?2 AND currency_code = ?3
          GROUP BY kind
          ''',
          variables: [
            Variable.withDateTime(fromInclusive),
            Variable.withDateTime(toExclusive),
            Variable.withString(currencyCode),
          ],
          readsFrom: {_db.transactions},
        )
        .watch()
        .map(
          (rows) => {
            for (final r in rows)
              TransactionKind.values.byName(r.read<String>('kind')): r
                  .read<int>('total'),
          },
        );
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

  /// Net flow per account, aggregated in SQLite so only the result set is
  /// read on each change, not every row.
  ///
  /// Outflows (expense, transfer source) are negative, income is positive.
  /// A transfer adds to `to_account_id`. The inner union produces one partial
  /// sum per account and direction; the outer `GROUP BY` merges them so each
  /// account appears once.
  ///
  /// Transfers assume both accounts share a currency. A cross-currency
  /// transfer needs a stored destination amount (add `toAmountMinor`).
  /// Regression-tested against the original Dart fold in
  /// `test/data/transaction_repository_test.dart`.
  @override
  Stream<Map<String, int>> watchNetFlowMinorByAccount() {
    return _db
        .customSelect(
          '''
          SELECT account_id AS id, SUM(flow) AS flow
          FROM (
            SELECT account_id,
                   SUM(CASE WHEN kind = 'income' THEN amount_minor
                            ELSE -amount_minor END) AS flow
            FROM transactions
            GROUP BY account_id
            UNION ALL
            SELECT to_account_id, SUM(amount_minor)
            FROM transactions
            WHERE kind = 'transfer' AND to_account_id IS NOT NULL
            GROUP BY to_account_id
          )
          GROUP BY account_id
          ''',
          readsFrom: {_db.transactions},
        )
        .watch()
        .map(
          (rows) => {
            for (final r in rows) r.read<String>('id'): r.read<int>('flow'),
          },
        );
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
