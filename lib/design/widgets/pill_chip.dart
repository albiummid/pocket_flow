import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';

enum PillChipStyle { tinted, outlined }

/// A 30-high chip inside a 44-high tap target (the look of the design, the
/// reach of an accessible control).
class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = PillChipStyle.outlined,
    this.selected = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PillChipStyle style;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tinted = style == PillChipStyle.tinted;
    final fg = tinted ? c.accentText : c.text;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kMinTapTarget),
          child: Center(
            widthFactor: 1,
            child: Container(
              height: 30,
              padding: EdgeInsets.fromLTRB(icon == null ? 12 : 10, 0, 12, 0),
              decoration: BoxDecoration(
                color: tinted ? c.accentSoft : null,
                border: tinted ? null : Border.all(color: c.edge),
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: AppIconSize.control, color: fg),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: context.type.body.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
