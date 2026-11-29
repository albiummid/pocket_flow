import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/widgets/circle_icon_button.dart';
import 'package:pocket_flow/design/widgets/segmented_switch.dart';
import 'package:pocket_flow/features/assets/presentation/assets_screen.dart';
import 'package:pocket_flow/features/money/presentation/money_screen.dart';
import 'package:pocket_flow/features/notifications/presentation/notification_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// The Money tab. Assets lives inside it as a second segment, so the bottom
/// bar has two tabs: Home, Money. It sits in `app/` because it
/// composes two features' screens.
class MoneyHubScreen extends ConsumerStatefulWidget {
  const MoneyHubScreen({super.key, this.onOpenMenu});

  final VoidCallback? onOpenMenu;

  @override
  ConsumerState<MoneyHubScreen> createState() => _MoneyHubScreenState();
}

class _MoneyHubScreenState extends ConsumerState<MoneyHubScreen> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasAlerts = ref.watch(notificationsFeedProvider).isNotEmpty;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: SegmentedSwitch(
                    labels: [l10n.tabMoney, l10n.tabAssets],
                    selected: _segment,
                    onChanged: (i) => setState(() => _segment = i),
                  ),
                ),
                const SizedBox(width: AppSpace.s8),
                CircleIconButton(
                  icon: AppIcon.bell,
                  label: l10n.notificationsLabel,
                  showDot: hasAlerts,
                  onTap: () => context.push('/notifications'),
                ),
                const SizedBox(width: AppSpace.s8),
                CircleIconButton(
                  icon: AppIcon.chevronDown,
                  label: l10n.openMenu,
                  onTap: widget.onOpenMenu ?? () {},
                ),
              ],
            ),
          ),
          Expanded(
            // Both stay alive, so each keeps its scroll position.
            child: IndexedStack(
              index: _segment,
              children: [
                const MoneyScreen(),
                AssetsScreen(onOpenMoney: () => setState(() => _segment = 0)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
