import 'dart:async';

import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_repository.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/domain/category_repository.dart';
import 'package:pocket_flow/features/import_export/domain/backup_format.dart';
import 'package:pocket_flow/features/import_export/domain/backup_service.dart';
import 'package:pocket_flow/features/import_export/domain/csv_export.dart'
    as csv_export;
import 'package:pocket_flow/features/import_export/domain/import_batch.dart';
import 'package:pocket_flow/features/jewelry/domain/gold_rate.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_repository.dart';
import 'package:pocket_flow/features/loans/domain/loan.dart';
import 'package:pocket_flow/features/loans/domain/loan_repository.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/goal.dart';
import 'package:pocket_flow/features/plan/domain/plan_repository.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/domain/settings_store.dart';
import 'package:pocket_flow/features/speed_entry/domain/buying_list_item.dart';
import 'package:pocket_flow/features/speed_entry/domain/buying_list_repository.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction_repository.dart';

/// Re-reads [read] after every change notification.
Stream<T> _live<T>(StreamController<void> changes, T Function() read) async* {
  yield read();
  await for (final _ in changes.stream) {
    yield read();
  }
}

class InMemoryAccountRepository implements AccountRepository {
  InMemoryAccountRepository([Iterable<Account> initial = const []]) {
    for (final a in initial) {
      _items[a.id] = a;
    }
  }

  final _items = <String, Account>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Account>> watchAll() =>
      _live(_changes, () => _items.values.toList());

  @override
  Stream<Account?> watchById(String id) => _live(_changes, () => _items[id]);

  @override
  Future<Account?> byId(String id) async => _items[id];

  @override
  Future<void> upsert(Account account) async {
    _items[account.id] = account;
    _changes.add(null);
  }

  @override
  Future<void> setArchived(String id, {required bool archived}) async {
    final a = _items[id];
    if (a != null) _items[id] = a.copyWith(archived: archived);
    _changes.add(null);
  }
}

class InMemoryCategoryRepository implements CategoryRepository {
  InMemoryCategoryRepository([Iterable<Category> initial = const []]) {
    for (final c in initial) {
      _items[c.id] = c;
    }
  }

  final _items = <String, Category>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Category>> watchAll() =>
      _live(_changes, () => _items.values.toList());

  @override
  Future<void> upsert(Category category) async {
    _items[category.id] = category;
    _changes.add(null);
  }
}

class InMemoryTransactionRepository implements TransactionRepository {
  InMemoryTransactionRepository([Iterable<Transaction> initial = const []]) {
    items.addAll(initial);
  }

  final items = <Transaction>[];
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<Transaction>> watchRange(
    DateTime fromInclusive,
    DateTime toExclusive, {
    int? limit,
    int? offset,
  }) {
    return _live(_changes, () {
      final list =
          items
              .where(
                (t) =>
                    !t.occurredAt.isBefore(fromInclusive) &&
                    t.occurredAt.isBefore(toExclusive),
              )
              .toList()
            ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
      final start = (offset ?? 0).clamp(0, list.length);
      final end = limit == null
          ? list.length
          : (start + limit).clamp(start, list.length);
      return list.sublist(start, end);
    });
  }

  @override
  Stream<Map<TransactionKind, int>> watchSumRangeMinor(
    DateTime fromInclusive,
    DateTime toExclusive, {
    required String currencyCode,
  }) {
    return _live(_changes, () {
      final sums = <TransactionKind, int>{};
      for (final t in items) {
        if (t.occurredAt.isBefore(fromInclusive) ||
            !t.occurredAt.isBefore(toExclusive) ||
            t.currencyCode != currencyCode) {
          continue;
        }
        sums[t.kind] = (sums[t.kind] ?? 0) + t.amountMinor;
      }
      return sums;
    });
  }

  @override
  Stream<List<Transaction>> watchByAccount(String accountId) {
    return _live(_changes, () {
      final list =
          items
              .where(
                (t) => t.accountId == accountId || t.toAccountId == accountId,
              )
              .toList()
            ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
      return list;
    });
  }

  @override
  Future<Transaction?> byId(String id) async {
    for (final t in items) {
      if (t.id == id) return t;
    }
    return null;
  }

  @override
  Stream<Map<String, int>> watchNetFlowMinorByAccount() {
    return _live(_changes, () {
      final flow = <String, int>{};
      for (final t in items) {
        switch (t.kind) {
          case TransactionKind.income:
            flow[t.accountId] = (flow[t.accountId] ?? 0) + t.amountMinor;
          case TransactionKind.expense:
            flow[t.accountId] = (flow[t.accountId] ?? 0) - t.amountMinor;
          case TransactionKind.transfer:
            flow[t.accountId] = (flow[t.accountId] ?? 0) - t.amountMinor;
            final to = t.toAccountId;
            if (to != null) flow[to] = (flow[to] ?? 0) + t.amountMinor;
        }
      }
      return flow;
    });
  }

  @override
  Future<void> add(Transaction transaction) async {
    items.add(transaction);
    _changes.add(null);
  }

  @override
  Future<void> update(Transaction transaction) async {
    final index = items.indexWhere((t) => t.id == transaction.id);
    if (index >= 0) {
      items[index] = transaction;
    } else {
      items.add(transaction);
    }
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    items.removeWhere((t) => t.id == id);
    _changes.add(null);
  }
}

class InMemoryLoanRepository implements LoanRepository {
  InMemoryLoanRepository([Iterable<Loan> initial = const []]) {
    for (final loan in initial) {
      _items[loan.id] = loan;
    }
  }

  final _items = <String, Loan>{};
  final _changes = StreamController<void>.broadcast();

  List<Loan> get items => _items.values.toList();

  @override
  Stream<List<Loan>> watchAll() => _live(_changes, () {
    final list = _items.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  });

  @override
  Future<void> upsert(Loan loan) async {
    _items[loan.id] = loan;
    _changes.add(null);
  }

  @override
  Future<void> recordPayment(String id, int amountMinor) async {
    if (amountMinor <= 0) return;
    final current = _items[id];
    if (current == null) return;
    final nextPaid = (current.paidMinor + amountMinor).clamp(
      0,
      current.principalMinor,
    );
    _items[id] = current.copyWith(paidMinor: nextPaid);
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.add(null);
  }
}

class InMemoryPlannedPaymentRepository implements PlannedPaymentRepository {
  InMemoryPlannedPaymentRepository([
    Iterable<PlannedPayment> initial = const [],
  ]) {
    for (final p in initial) {
      _items[p.id] = p;
    }
  }

  final _items = <String, PlannedPayment>{};
  final _changes = StreamController<void>.broadcast();

  List<PlannedPayment> get items => _items.values.toList();

  @override
  Stream<List<PlannedPayment>> watchAll() => _live(_changes, () {
    final list = _items.values.toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  });

  @override
  Future<void> upsert(PlannedPayment payment) async {
    _items[payment.id] = payment;
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.add(null);
  }
}

class InMemoryBudgetRepository implements BudgetRepository {
  InMemoryBudgetRepository([Iterable<Budget> initial = const []]) {
    for (final b in initial) {
      _items[b.id] = b;
    }
  }

  final _items = <String, Budget>{};
  final _changes = StreamController<void>.broadcast();

  List<Budget> get items => _items.values.toList();

  @override
  Stream<List<Budget>> watchAll() =>
      _live(_changes, () => _items.values.toList());

  @override
  Future<void> upsert(Budget budget) async {
    _items[budget.id] = budget;
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.add(null);
  }
}

class InMemoryGoalRepository implements GoalRepository {
  InMemoryGoalRepository([Iterable<Goal> initial = const []]) {
    for (final g in initial) {
      _items[g.id] = g;
    }
  }

  final _items = <String, Goal>{};
  final _changes = StreamController<void>.broadcast();

  List<Goal> get items => _items.values.toList();

  @override
  Stream<List<Goal>> watchAll() =>
      _live(_changes, () => _items.values.toList());

  @override
  Future<void> upsert(Goal goal) async {
    _items[goal.id] = goal;
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.add(null);
  }
}

/// Keeps settings in memory and remembers every save.
class InMemorySettingsStore implements SettingsStore {
  InMemorySettingsStore([this.saved = const AppSettings()]);

  AppSettings saved;
  int saves = 0;

  @override
  Future<AppSettings> load() async => saved;

  @override
  Future<void> save(AppSettings settings) async {
    saved = settings;
    saves++;
  }
}

class InMemoryBuyingListRepository implements BuyingListRepository {
  InMemoryBuyingListRepository([Iterable<BuyingListItem> initial = const []]) {
    for (final item in initial) {
      _items[item.id] = item;
    }
  }

  final _items = <String, BuyingListItem>{};
  final _changes = StreamController<void>.broadcast();

  List<BuyingListItem> get items => _items.values.toList();

  @override
  Stream<List<BuyingListItem>> watchAll() =>
      _live(_changes, () => _items.values.toList());

  @override
  Future<void> upsert(BuyingListItem item) async {
    _items[item.id] = item;
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.add(null);
  }

  @override
  Future<void> clearDone() async {
    _items.removeWhere((_, item) => item.done);
    _changes.add(null);
  }
}

class InMemoryJewelryRepository implements JewelryRepository {
  InMemoryJewelryRepository([Iterable<JewelryItem> initial = const []]) {
    for (final item in initial) {
      _items[item.id] = item;
    }
  }

  final _items = <String, JewelryItem>{};
  final _changes = StreamController<void>.broadcast();

  List<JewelryItem> get items => _items.values.toList();

  @override
  Stream<List<JewelryItem>> watchAll() => _live(_changes, () {
    final list = _items.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return list;
  });

  @override
  Future<JewelryItem?> byId(String id) async => _items[id];

  @override
  Future<void> upsert(JewelryItem item) async {
    _items[item.id] = item;
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    _items.remove(id);
    _changes.add(null);
  }
}

class InMemoryGoldRateRepository implements GoldRateRepository {
  InMemoryGoldRateRepository([Iterable<GoldRate> initial = const []]) {
    for (final rate in initial) {
      _items[rate.id] = rate;
    }
  }

  final _items = <String, GoldRate>{};
  final _changes = StreamController<void>.broadcast();

  List<GoldRate> get items => _items.values.toList();

  @override
  Stream<List<GoldRate>> watchAll() =>
      _live(_changes, () => _items.values.toList());

  @override
  Future<void> upsert(GoldRate rate) async {
    _items[rate.id] = rate;
    _changes.add(null);
  }
}

class InMemoryImportBatchRepository implements ImportBatchRepository {
  InMemoryImportBatchRepository(
    this._accountRepo,
    this._txRepo, [
    Iterable<ImportBatch> initial = const [],
  ]) {
    for (final b in initial) {
      _batches[b.id] = b;
    }
  }

  final InMemoryAccountRepository _accountRepo;
  final InMemoryTransactionRepository _txRepo;
  final _batches = <String, ImportBatch>{};
  final _changes = StreamController<void>.broadcast();

  List<ImportBatch> get items => _batches.values.toList();

  @override
  Stream<List<ImportBatch>> watchAll() => _live(_changes, () {
    final list = _batches.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  });

  @override
  Future<void> commitBatch({
    required ImportBatch batch,
    required List<Account> newAccounts,
    required List<Transaction> transactions,
  }) async {
    for (final a in newAccounts) {
      await _accountRepo.upsert(a);
    }
    for (final t in transactions) {
      await _txRepo.add(t.copyWith(importBatchId: batch.id));
    }
    _batches[batch.id] = batch;
    _changes.add(null);
  }

  @override
  Future<void> undoBatch(String batchId) async {
    final toRemove = _txRepo.items
        .where((t) => t.importBatchId == batchId)
        .map((t) => t.id)
        .toList();
    for (final id in toRemove) {
      await _txRepo.delete(id);
    }
    _batches.remove(batchId);
    _changes.add(null);
  }
}

class InMemoryBackupRepository implements BackupRepository {
  InMemoryBackupRepository(this._accountRepo, this._txRepo);

  final InMemoryAccountRepository _accountRepo;
  final InMemoryTransactionRepository _txRepo;
  String? lastExported;

  @override
  Future<String> exportBackupJson({String? password}) async {
    final accounts = await _accountRepo.watchAll().first;
    final plain =
        '{"manifest":{"formatVersion":$kBackupFormatVersion,"appVersion":"0.1.0","createdAt":"2026-11-25T12:00:00.000","counts":{"accounts":${accounts.length},"transactions":${_txRepo.items.length}}},"data":{"accounts":[],"categories":[],"transactions":[]}}';
    lastExported = encodeBackupEnvelope(plain, password: password);
    return lastExported!;
  }

  @override
  Future<Map<String, int>> restoreBackupJson(
    String rawText, {
    String? password,
  }) async {
    final decoded = decodeBackupEnvelope(rawText, password: password);
    final manifest = BackupManifest.fromJson(
      decoded['manifest']! as Map<String, Object?>,
    );
    return manifest.counts;
  }

  @override
  Future<String> exportTransactionsCsv() async {
    final accs = await _accountRepo.watchAll().first;
    return csv_export.exportTransactionsCsv(
      _txRepo.items,
      accounts: {for (final a in accs) a.id: a},
    );
  }
}
