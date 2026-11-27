import 'package:pocket_flow/features/transactions/domain/transaction.dart';

abstract interface class TransactionRepository {
  /// Transactions with `fromInclusive <= occurredAt < toExclusive`, newest
  /// first. [limit] and [offset] page the list; they never change totals, use
  /// [watchSumRangeMinor] for those.
  Stream<List<Transaction>> watchRange(
    DateTime fromInclusive,
    DateTime toExclusive, {
    int? limit,
    int? offset,
  });

  /// Income and expense totals in minor units for [currencyCode] over the
  /// whole range (not paged). Kinds with no rows are absent.
  Stream<Map<TransactionKind, int>> watchSumRangeMinor(
    DateTime fromInclusive,
    DateTime toExclusive, {
    required String currencyCode,
  });

  /// Transactions touching [accountId] (as source or transfer destination),
  /// newest first.
  Stream<List<Transaction>> watchByAccount(String accountId);

  Future<Transaction?> byId(String id);

  /// Account id to net flow in minor units (see `withBalances`).
  Stream<Map<String, int>> watchNetFlowMinorByAccount();

  /// Writes [transaction] atomically.
  Future<void> add(Transaction transaction);

  Future<void> update(Transaction transaction);

  Future<void> delete(String id);
}
