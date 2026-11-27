import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Placeholder. The designed screen is the Plan artboard: two-tone day strip,
/// All / New list quick actions, and tap-to-pay rows.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.tabPlan, style: context.type.title),
            const SizedBox(height: 12),
            Text(l10n.planPlaceholder, style: context.type.meta),
          ],
        ),
      ),
    );
  }
}
