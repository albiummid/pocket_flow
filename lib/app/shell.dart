import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/widgets/capsule_nav.dart';
import 'package:pocket_flow/features/accounts/presentation/add_account_screen.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/presentation/add_menu.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// The frame around the two tabs: Modern (floating capsule + round + button)
/// or Classic (Ivy-style docked bar with Home, centered +, Accounts).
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
    final navbarStyle = ref.watch(
      currentSettingsProvider.select((s) => s.navbarStyle),
    );
    final items = [
      CapsuleNavItem(label: l10n.tabHome, icon: AppIcon.tabHome),
      CapsuleNavItem(label: l10n.tabAccounts, icon: AppIcon.bank),
    ];
    void onSelect(int i) =>
        shell.goBranch(i, initialLocation: i == shell.currentIndex);
    void onAdd() {
      if (shell.currentIndex == 1) {
        showAddAccountSheet(context);
      } else {
        showAddMenu(context, classic: navbarStyle == NavbarStyle.classic);
      }
    }

    if (navbarStyle == NavbarStyle.classic) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: ClassicNav(
          items: items,
          currentIndex: shell.currentIndex,
          onSelect: onSelect,
          onAdd: onAdd,
          addSemanticLabel: l10n.addAction,
        ),
      );
    }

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
              onSelect: onSelect,
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16 + bottom,
            child: AddButton(semanticLabel: l10n.addAction, onPressed: onAdd),
          ),
        ],
      ),
    );
  }
}
