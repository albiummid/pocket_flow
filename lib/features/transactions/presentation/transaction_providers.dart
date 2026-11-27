import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

/// Transactions on one calendar day (the key is any moment of that day).
final ledgerProvider = StreamProvider.autoDispose
    .family<List<Transaction>, DateTime>((ref, day) {
      final from = day.startOfDay;
      final to = DateTime(from.year, from.month, from.day + 1);
      return ref.watch(transactionRepositoryProvider).watchRange(from, to);
    });

/// Transactions over a span of days, newest first (the key is its first and
/// last day, inclusive).
final rangeLedgerProvider = StreamProvider.autoDispose
    .family<List<Transaction>, ({DateTime start, DateTime end})>((ref, r) {
      final from = r.start.startOfDay;
      final end = r.end.startOfDay;
      final to = DateTime(end.year, end.month, end.day + 1);
      return ref.watch(transactionRepositoryProvider).watchRange(from, to);
    });

/// All transactions touching one account (source or transfer destination).
final accountTransactionsProvider = StreamProvider.autoDispose
    .family<List<Transaction>, String>(
      (ref, accountId) =>
          ref.watch(transactionRepositoryProvider).watchByAccount(accountId),
    );

/// Looks up one transaction by id (used when `/transactions/:id` opens without
/// an `extra` payload).
final transactionByIdProvider = FutureProvider.autoDispose
    .family<Transaction?, String>(
      (ref, id) => ref.watch(transactionRepositoryProvider).byId(id),
    );
