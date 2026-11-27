import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/widgets/segmented_switch.dart';
import 'package:pocket_flow/features/assets/presentation/assets_screen.dart';
import 'package:pocket_flow/features/money/presentation/money_screen.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// The Money tab. Assets lives inside it as a second segment, so the bottom
/// bar has three tabs: Today, Plan, Money. It sits in `app/` because it
/// composes two features' screens.
class MoneyHubScreen extends StatefulWidget {
  const MoneyHubScreen({super.key});

  @override
  State<MoneyHubScreen> createState() => _MoneyHubScreenState();
}

class _MoneyHubScreenState extends State<MoneyHubScreen> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: SegmentedSwitch(
              labels: [l10n.tabMoney, l10n.tabAssets],
              selected: _segment,
              onChanged: (i) => setState(() => _segment = i),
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
