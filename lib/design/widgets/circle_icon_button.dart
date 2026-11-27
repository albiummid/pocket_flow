import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';

/// 48×48 circular header action button used for notifications and the top-sheet
/// menu trigger across top-level tabs.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.showDot = false,
  });

  final AppIcon icon;
  final String label;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        circle: true,
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
          child: Stack(
            children: [
              Center(
                child: AppIconView(
                  icon,
                  size: AppIconSize.control,
                  color: c.text,
                ),
              ),
              if (showDot)
                PositionedDirectional(
                  top: 11,
                  end: 13,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: c.expense,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.card, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
