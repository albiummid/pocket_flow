import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/widgets/capsule_nav.dart';
import 'package:pocket_flow/features/transactions/presentation/add_menu.dart';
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
      // Today sits in the middle, the most-used tab under the thumb.
      CapsuleNavItem(label: l10n.tabPlan, icon: AppIcon.tabPlan),
      CapsuleNavItem(label: l10n.tabToday, icon: AppIcon.tabToday),
      CapsuleNavItem(label: l10n.tabMoney, icon: AppIcon.bank),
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
              onPressed: () => showAddMenu(context),
            ),
          ),
        ],
      ),
    );
  }
}
