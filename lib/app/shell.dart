import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/widgets/capsule_nav.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// The frame around the four tabs: floating capsule plus the round + button.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final items = [
      CapsuleNavItem(label: l10n.tabToday, icon: Icons.calendar_today_outlined),
      CapsuleNavItem(label: l10n.tabPlan, icon: Icons.checklist_rounded),
      CapsuleNavItem(
        label: l10n.tabMoney,
        icon: Icons.account_balance_outlined,
      ),
      CapsuleNavItem(label: l10n.tabAssets, icon: Icons.diamond_outlined),
    ];
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: shell),
          Positioned(
            left: 16,
            right: 88,
            bottom: 16 + bottom,
            child: CapsuleNav(
              items: items,
              currentIndex: shell.currentIndex,
              onSelect: (i) =>
                  shell.goBranch(i, initialLocation: i == shell.currentIndex),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16 + bottom,
            child: AddButton(
              semanticLabel: l10n.addAction,
              // TODO(add-flow): open the arc menu (Expense, Income, Transfer).
              onPressed: () => context.push('/add?kind=expense'),
            ),
          ),
        ],
      ),
    );
  }
}
