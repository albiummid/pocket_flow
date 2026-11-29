import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';

export 'package:pocket_flow/features/accounts/presentation/add_account_screen.dart'
    show showAddAccountSheet;

final accountsProvider = StreamProvider.autoDispose<List<Account>>(
  (ref) => ref.watch(accountRepositoryProvider).watchAll(),
);

final netFlowProvider = StreamProvider.autoDispose<Map<String, int>>(
  (ref) =>
      ref.watch(transactionRepositoryProvider).watchNetFlowMinorByAccount(),
);

/// Every account with its current balance (opening + recorded flow).
final balancesProvider =
    Provider.autoDispose<AsyncValue<List<AccountWithBalance>>>((ref) {
      final accounts = ref.watch(accountsProvider);
      final flow = ref.watch(netFlowProvider);
      if (accounts.hasError) {
        return AsyncError(accounts.error!, accounts.stackTrace!);
      }
      if (flow.hasError) return AsyncError(flow.error!, flow.stackTrace!);
      final a = accounts.value;
      final f = flow.value;
      if (a == null || f == null) {
        return const AsyncLoading();
      }
      return AsyncData(withBalances(a, f));
    });

/// The chip icon for an account, as in the design: phone for wallets, wallet
/// for cash, columns for banks.
AppIcon accountAppIcon(Account a) => switch (a.type) {
  AccountType.wallet => AppIcon.phone,
  AccountType.cash => AppIcon.wallet,
  AccountType.bank || AccountType.savings => AppIcon.bank,
  AccountType.creditCard => AppIcon.receipt,
  AccountType.gold => AppIcon.grid,
};
