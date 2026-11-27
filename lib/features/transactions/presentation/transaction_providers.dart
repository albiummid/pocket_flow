import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/flow_totals.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

/// Transactions on one calendar day (the key is any moment of that day).
final ledgerProvider = StreamProvider.autoDispose
    .family<List<Transaction>, DateTime>((ref, day) {
      final from = day.startOfDay;
      final to = DateTime(from.year, from.month, from.day + 1);
      return ref.watch(transactionRepositoryProvider).watchRange(from, to);
    });

/// One page of transactions over a span of days, newest first. The key is the
/// first and last day (inclusive) and the page [limit]; null means no limit.
final rangeLedgerProvider = StreamProvider.autoDispose
    .family<List<Transaction>, ({DateTime start, DateTime end, int? limit})>((
      ref,
      r,
    ) {
      final from = r.start.startOfDay;
      final end = r.end.startOfDay;
      final to = DateTime(end.year, end.month, end.day + 1);
      return ref
          .watch(transactionRepositoryProvider)
          .watchRange(from, to, limit: r.limit);
    });

/// Income and expense over a span of days (inclusive), in the base currency.
/// Summed over the whole range, so it does not depend on the ledger page.
final rangeTotalsProvider = StreamProvider.autoDispose
    .family<FlowTotals, ({DateTime start, DateTime end})>((ref, r) {
      final from = r.start.startOfDay;
      final end = r.end.startOfDay;
      final to = DateTime(end.year, end.month, end.day + 1);
      final base = ref.watch(baseCurrencyProvider);
      return ref
          .watch(transactionRepositoryProvider)
          .watchSumRangeMinor(from, to, currencyCode: base.code)
          .map((sums) => FlowTotals.fromMinor(sums, base));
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
