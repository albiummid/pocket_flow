import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/tokens.dart';

enum IconStyle {
  /// Solid colour tile with a contrasting icon.
  classic,

  /// 15% tint of the colour with the icon in the colour.
  simple,
}

/// Rounded square with an icon: the category and row tile. [tone] is the
/// category colour; [onTone] is the icon colour on the solid (classic) tile
/// and [fg] is the icon colour on the tinted (simple) tile.
class TintedTile extends StatelessWidget {
  const TintedTile({
    super.key,
    required this.icon,
    required this.tone,
    required this.onTone,
    required this.fg,
    this.style = IconStyle.simple,
    this.size = 30,
  });

  final IconData icon;
  final Color tone;
  final Color onTone;
  final Color fg;
  final IconStyle style;
  final double size;

  @override
  Widget build(BuildContext context) {
    final classic = style == IconStyle.classic;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: classic ? tone : tone.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppRadius.tile),
        ),
        child: Icon(icon, size: AppIconSize.tile, color: classic ? onTone : fg),
      ),
    );
  }
}
