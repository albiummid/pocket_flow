import 'package:pocket_flow/features/transactions/domain/transaction.dart';

abstract interface class TransactionRepository {
  /// Transactions with `fromInclusive <= occurredAt < toExclusive`, newest first.
  Stream<List<Transaction>> watchRange(
    DateTime fromInclusive,
    DateTime toExclusive,
  );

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
