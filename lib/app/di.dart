// Composition root: the one place that wires domain interfaces to their
// data-layer implementations. Everything else depends on these providers, so
// tests override them with fakes.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/data/database/connection.dart';
import 'package:pocket_flow/features/accounts/data/drift_account_repository.dart';
import 'package:pocket_flow/features/accounts/domain/account_repository.dart';
import 'package:pocket_flow/features/accounts/domain/create_account.dart';
import 'package:pocket_flow/features/categories/data/drift_category_repository.dart';
import 'package:pocket_flow/features/categories/domain/category_repository.dart';
import 'package:pocket_flow/features/settings/data/file_settings_store.dart';
import 'package:pocket_flow/features/settings/domain/settings_store.dart';
import 'package:pocket_flow/features/transactions/data/drift_transaction_repository.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction_repository.dart';
import 'package:uuid/uuid.dart';

final clockProvider = Provider<Clock>((_) => const SystemClock());

final settingsStoreProvider = Provider<SettingsStore>(
  (_) => FileSettingsStore(() async {
    final dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, 'settings.json'));
  }),
);

final newIdProvider = Provider<String Function()>((_) => const Uuid().v4);

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(openEncryptedConnection());
  ref.onDispose(db.close);
  return db;
});

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => DriftAccountRepository(ref.watch(databaseProvider)),
);

final createAccountProvider = Provider<CreateAccount>(
  (ref) => CreateAccount(
    repository: ref.watch(accountRepositoryProvider),
    newId: ref.watch(newIdProvider),
  ),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => DriftCategoryRepository(ref.watch(databaseProvider)),
);

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => DriftTransactionRepository(ref.watch(databaseProvider)),
);

final addTransactionProvider = Provider<AddTransaction>(
  (ref) => AddTransaction(
    repository: ref.watch(transactionRepositoryProvider),
    accounts: ref.watch(accountRepositoryProvider),
    clock: ref.watch(clockProvider),
    newId: ref.watch(newIdProvider),
  ),
);
