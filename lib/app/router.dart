import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/shell.dart';
import 'package:pocket_flow/features/accounts/presentation/add_account_screen.dart';
import 'package:pocket_flow/features/assets/presentation/assets_screen.dart';
import 'package:pocket_flow/features/money/presentation/money_screen.dart';
import 'package:pocket_flow/features/plan/presentation/plan_screen.dart';
import 'package:pocket_flow/features/today/presentation/today_screen.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/presentation/add_transaction_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/today',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/today', builder: (_, _) => const TodayScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/plan', builder: (_, _) => const PlanScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/money', builder: (_, _) => const MoneyScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/assets', builder: (_, _) => const AssetsScreen()),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/accounts/new',
        builder: (_, _) => const AddAccountScreen(),
      ),
      GoRoute(
        path: '/add',
        // Not opaque: the keypad sheet opens over the screen you came from.
        pageBuilder: (context, state) {
          final kind =
              TransactionKind.values
                  .asNameMap()[state.uri.queryParameters['kind']] ??
              TransactionKind.expense;
          return CustomTransitionPage<void>(
            key: state.pageKey,
            opaque: false,
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
            child: AddTransactionScreen(initialKind: kind),
          );
        },
      ),
    ],
  );
});
