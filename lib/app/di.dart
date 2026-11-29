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
import 'package:pocket_flow/features/assets/domain/get_net_worth.dart';
import 'package:pocket_flow/features/categories/data/drift_category_repository.dart';
import 'package:pocket_flow/features/categories/domain/category_repository.dart';
import 'package:pocket_flow/features/import_export/data/drift_backup_repository.dart';
import 'package:pocket_flow/features/import_export/data/drift_import_batch_repository.dart';
import 'package:pocket_flow/features/import_export/domain/backup_service.dart';
import 'package:pocket_flow/features/import_export/domain/import_batch.dart';
import 'package:pocket_flow/features/jewelry/data/drift_jewelry_repository.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_repository.dart';
import 'package:pocket_flow/features/loans/data/drift_loan_repository.dart';
import 'package:pocket_flow/features/loans/domain/loan_repository.dart';
import 'package:pocket_flow/features/plan/data/drift_budget_repository.dart';
import 'package:pocket_flow/features/plan/data/drift_goal_repository.dart';
import 'package:pocket_flow/features/plan/data/drift_planned_payment_repository.dart';
import 'package:pocket_flow/features/plan/domain/pay_planned_payment.dart';
import 'package:pocket_flow/features/plan/domain/plan_repository.dart';
import 'package:pocket_flow/features/settings/data/file_settings_store.dart';
import 'package:pocket_flow/features/settings/domain/settings_store.dart';
import 'package:pocket_flow/features/speed_entry/data/drift_buying_list_repository.dart';
import 'package:pocket_flow/features/speed_entry/domain/buying_list_repository.dart';
import 'package:pocket_flow/features/today/domain/get_today_summary.dart';
import 'package:pocket_flow/features/transactions/data/drift_transaction_repository.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction_repository.dart';
import 'package:pocket_flow/features/update/data/github_release_service.dart';
import 'package:pocket_flow/features/update/domain/release_fetcher.dart';
import 'package:uuid/uuid.dart';

final clockProvider = Provider<Clock>((_) => const SystemClock());

final getTodaySummaryProvider = Provider<GetTodaySummary>(
  (ref) => GetTodaySummary(clock: ref.watch(clockProvider)),
);

final getNetWorthProvider = Provider<GetNetWorth>((_) => const GetNetWorth());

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

final loanRepositoryProvider = Provider<LoanRepository>(
  (ref) => DriftLoanRepository(ref.watch(databaseProvider)),
);

final plannedPaymentRepositoryProvider = Provider<PlannedPaymentRepository>(
  (ref) => DriftPlannedPaymentRepository(ref.watch(databaseProvider)),
);

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => DriftBudgetRepository(ref.watch(databaseProvider)),
);

final goalRepositoryProvider = Provider<GoalRepository>(
  (ref) => DriftGoalRepository(ref.watch(databaseProvider)),
);

final payPlannedPaymentProvider = Provider<PayPlannedPayment>(
  (ref) => PayPlannedPayment(
    repository: ref.watch(plannedPaymentRepositoryProvider),
    addTransaction: ref.watch(addTransactionProvider),
    clock: ref.watch(clockProvider),
  ),
);

final buyingListRepositoryProvider = Provider<BuyingListRepository>(
  (ref) => DriftBuyingListRepository(ref.watch(databaseProvider)),
);

final jewelryRepositoryProvider = Provider<JewelryRepository>(
  (ref) => DriftJewelryRepository(ref.watch(databaseProvider)),
);

final goldRateRepositoryProvider = Provider<GoldRateRepository>(
  (ref) => DriftGoldRateRepository(ref.watch(databaseProvider)),
);

final importBatchRepositoryProvider = Provider<ImportBatchRepository>(
  (ref) => DriftImportBatchRepository(ref.watch(databaseProvider)),
);

final backupRepositoryProvider = Provider<BackupRepository>(
  (ref) => DriftBackupRepository(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);

final releaseFetcherProvider = Provider<ReleaseFetcher>(
  (_) => GitHubReleaseService(),
);
