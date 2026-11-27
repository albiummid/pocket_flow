import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/widgets/capsule_nav.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/presentation/add_menu.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// The frame around the three tabs: floating capsule plus the round + button.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final selectedLabelOnly = ref.watch(
      currentSettingsProvider.select((s) => s.navLabelSelectedOnly),
    );
    final items = [
      // Home sits in the middle, the most-used tab under the thumb.
      CapsuleNavItem(label: l10n.tabPlan, icon: AppIcon.tabPlan),
      CapsuleNavItem(label: l10n.tabHome, icon: AppIcon.tabHome),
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
              selectedLabelOnly: selectedLabelOnly,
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
