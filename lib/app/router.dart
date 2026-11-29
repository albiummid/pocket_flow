import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/money_hub_screen.dart';
import 'package:pocket_flow/app/shell.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/features/accounts/presentation/account_detail_screen.dart';
import 'package:pocket_flow/features/accounts/presentation/add_account_screen.dart';
import 'package:pocket_flow/features/categories/presentation/categories_screen.dart';
import 'package:pocket_flow/features/import_export/presentation/backup_screen.dart';
import 'package:pocket_flow/features/import_export/presentation/import_screen.dart';
import 'package:pocket_flow/features/insights/presentation/insights_screen.dart';
import 'package:pocket_flow/features/jewelry/presentation/jewelry_detail_screen.dart';
import 'package:pocket_flow/features/jewelry/presentation/jewelry_screen.dart';
import 'package:pocket_flow/features/loans/presentation/loans_screen.dart';
import 'package:pocket_flow/features/notifications/presentation/notifications_screen.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/plan/presentation/budgets_screen.dart';
import 'package:pocket_flow/features/plan/presentation/due_popup.dart';
import 'package:pocket_flow/features/plan/presentation/plan_screen.dart';
import 'package:pocket_flow/features/plan/presentation/planned_screen.dart';
import 'package:pocket_flow/features/plan/presentation/schedule_screen.dart';
import 'package:pocket_flow/features/settings/presentation/customize_screen.dart';
import 'package:pocket_flow/features/settings/presentation/settings_screen.dart';
import 'package:pocket_flow/features/sms_inbox/presentation/sms_inbox_screen.dart';
import 'package:pocket_flow/features/speed_entry/presentation/buying_list_screen.dart';
import 'package:pocket_flow/features/speed_entry/presentation/notepad_screen.dart';
import 'package:pocket_flow/features/speed_entry/presentation/quick_add_sheet.dart';
import 'package:pocket_flow/features/today/presentation/menu_sheet.dart';
import 'package:pocket_flow/features/today/presentation/today_screen.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/presentation/add_transaction_screen.dart';
import 'package:pocket_flow/features/transactions/presentation/transaction_detail_screen.dart';
import 'package:pocket_flow/features/zakat/presentation/zakat_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, _) => TodayScreen(
                  onOpenQuickAdd: () => showQuickAddSheet(context),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/money',
                builder: (context, _) =>
                    MoneyHubScreen(onOpenMenu: () => showMenuSheet(context)),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/plan',
        builder: (context, _) =>
            PlanScreen(onOpenMenu: () => showMenuSheet(context)),
      ),
      GoRoute(
        path: '/accounts/new',
        builder: (_, _) => const AddAccountScreen(),
      ),
      GoRoute(
        path: '/accounts/:id',
        builder: (_, state) =>
            AccountDetailScreen(accountId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/transactions/:id',
        builder: (_, state) => TransactionDetailScreen(
          transactionId: state.pathParameters['id']!,
          initialTransaction: state.extra as Transaction?,
        ),
      ),
      GoRoute(path: '/loans', builder: (_, _) => const LoansScreen()),
      GoRoute(path: '/jewelry', builder: (_, _) => const JewelryScreen()),
      GoRoute(
        path: '/jewelry/:id',
        builder: (_, state) =>
            JewelryDetailScreen(itemId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/budgets', builder: (_, _) => const BudgetsScreen()),
      GoRoute(path: '/planned', builder: (_, _) => const PlannedScreen()),
      GoRoute(path: '/schedule', builder: (_, _) => const ScheduleScreen()),
      GoRoute(path: '/notepad', builder: (_, _) => const NotepadScreen()),
      GoRoute(
        path: '/buying-list',
        builder: (_, _) => const BuyingListScreen(),
      ),
      GoRoute(path: '/backup', builder: (_, _) => const BackupScreen()),
      GoRoute(path: '/import', builder: (_, _) => const ImportScreen()),
      GoRoute(path: '/insights', builder: (_, _) => const InsightsScreen()),
      GoRoute(path: '/categories', builder: (_, _) => const CategoriesScreen()),
      GoRoute(path: '/zakat', builder: (_, _) => const ZakatScreen()),
      GoRoute(path: '/sms-inbox', builder: (_, _) => const SmsInboxScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/customize', builder: (_, _) => const CustomizeScreen()),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/due',
        pageBuilder: (context, state) {
          final payment = state.extra as PlannedPayment;
          return CustomTransitionPage<void>(
            key: state.pageKey,
            opaque: false,
            barrierDismissible: true,
            barrierColor: context.colors.scrim,
            transitionDuration: const Duration(milliseconds: 180),
            reverseTransitionDuration: const Duration(milliseconds: 150),
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
            child: DuePopup(payment: payment, onClose: () => context.pop()),
          );
        },
      ),
      GoRoute(
        path: '/add',
        // Not opaque: the keypad sheet opens over the screen you came from.
        pageBuilder: (context, state) {
          final kind =
              TransactionKind.values
                  .asNameMap()[state.uri.queryParameters['kind']] ??
              TransactionKind.expense;
          final accountId = state.uri.queryParameters['accountId'];
          return CustomTransitionPage<void>(
            key: state.pageKey,
            opaque: false,
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
            child: AddTransactionScreen(
              initialKind: kind,
              initialAccountId: accountId,
            ),
          );
        },
      ),
    ],
  );
});
