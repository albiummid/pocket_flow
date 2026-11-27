import 'dart:async';

import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_repository.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/domain/category_repository.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/domain/settings_store.dart';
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
    DateTime toExclusive,
  ) {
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
      return list;
    });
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
  Future<void> delete(String id) async {
    items.removeWhere((t) => t.id == id);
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
