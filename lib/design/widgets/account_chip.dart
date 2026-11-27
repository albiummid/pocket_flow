import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';

/// A 44 px pill that picks an account. Selected is ink on paper; unselected is
/// outlined ([outlined], used on the keypad sheet) or a quiet card fill.
class AccountChip extends StatelessWidget {
  const AccountChip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.outlined = false,
  });

  final String label;
  final AppIcon icon;
  final bool selected;
  final VoidCallback onTap;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = selected ? c.text : (outlined ? c.paper : c.card);
    final fg = selected ? c.paper : c.text;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 22,
        effectColor: fg,
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsetsDirectional.only(start: 12, end: 16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(22),
            border: selected || !outlined
                ? null
                : Border.all(color: c.line, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconView(icon, size: AppIconSize.tile, color: fg),
              const SizedBox(width: AppSpace.s8),
              Text(
                label,
                style: context.type.section.copyWith(fontSize: 14, color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
