import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The Khata icon set, ported from the v2 reference artboards: 24 px grid,
/// round caps and joins, stroke only. Sizes follow the design: 24 (nav,
/// header), 20 (chips, buttons), 18 (row tiles).
enum AppIcon {
  plus('<path d="M12 5v14M5 12h14"/>'),
  back('<path d="M15 5l-7 7 7 7"/>'),
  close('<path d="M6 6l12 12M18 6L6 18"/>'),
  check('<path d="M5 12l5 5 9-10"/>'),
  chevronRight('<path d="M9 6l6 6-6 6"/>'),
  chevronDown('<path d="M6 9l6 6 6-6"/>'),
  chevronUp('<path d="M6 15l6-6 6 6"/>'),
  calculator(
    '<rect x="5" y="3" width="14" height="18" rx="3"/>'
    '<path d="M8 7h8M8 12h.01M12 12h.01M16 12h.01M8 16h.01M12 16h.01M16 16h.01"/>',
  ),
  calendar('<path d="M4 5h16v15H4zM4 10h16M9 3v4M15 3v4"/>'),
  calendarGrid(
    '<rect x="4" y="5" width="16" height="16" rx="3"/>'
    '<path d="M9 3v4M15 3v4M8 12h.01M12 12h.01M16 12h.01M8 16h.01M12 16h.01M16 16h.01"/>',
  ),
  backup(
    '<path d="M7 18a5 5 0 0 1-.6-10A6 6 0 0 1 18 9a4.5 4.5 0 0 1-.5 9M12 12v8M9 15l3-3 3 3"/>',
  ),
  menu('<path d="M4 6h16M4 12h16M4 18h10"/>'),
  edit('<path d="M4 20l4-1 11-11-3-3L5 16z"/>'),
  help(
    '<circle cx="12" cy="12" r="9"/>'
    '<path d="M9.6 9.4a2.5 2.5 0 1 1 3.5 2.3c-.7.4-1.1.9-1.1 1.7M12 17h.01"/>',
  ),
  settings(
    '<circle cx="12" cy="12" r="3"/>'
    '<path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z"/>',
  ),
  phone(
    '<path d="M8 3h8a1 1 0 0 1 1 1v16a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1zM11 18h2"/>',
  ),
  bell(
    '<path d="M6 8a6 6 0 1 1 12 0c0 7 3 8 3 8H3s3-1 3-8M10 20a2 2 0 0 0 4 0"/>',
  ),
  receipt('<path d="M6 3h9l4 4v14H6zM9 9h6M9 13h6M9 17h4"/>'),
  sliders(
    '<path d="M4 7h6M16 7h4M4 12h2M12 12h8M4 17h8M18 17h2"/>'
    '<circle cx="13" cy="7" r="2"/><circle cx="9" cy="12" r="2"/>'
    '<circle cx="15" cy="17" r="2"/>',
  ),
  trash('<path d="M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3"/>'),
  listAdd('<path d="M4 6h12M4 11h12M4 16h7M17 14v6M14 17h6"/>'),
  cart('<path d="M3 4h2l2.4 11h10.2L20 8H6.2M9 20h.01M17 20h.01"/>'),
  bank('<path d="M3 10l9-6 9 6M5 10v8M10 10v8M14 10v8M19 10v8M3 20h18"/>'),
  transfer(
    '<path d="M17 2l4 4-4 4M3 11V9a3 3 0 0 1 3-3h15M7 22l-4-4 4-4M21 13v2a3 3 0 0 1-3 3H3"/>',
  ),
  restaurant(
    '<path d="M7 3v8M5 3v5a2 2 0 0 0 4 0V3M7 11v10M17 3c-2 2-2 6 0 8v10"/>',
  ),
  bus(
    '<path d="M5 16V6a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v10M5 11h14M7 19v-3M17 19v-3M5 16h14"/>',
  ),
  bolt('<path d="M13 2L4 14h7l-1 8 9-12h-7z"/>'),
  home('<path d="M3 11l9-7 9 7v9H3z"/>'),
  bag('<path d="M6 7h12l-1 13H7zM9 7a3 3 0 0 1 6 0"/>'),
  family(
    '<path d="M9 11a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM3 20a6 6 0 0 1 12 0M16 5a3 3 0 0 1 0 6M21 20a6 6 0 0 0-4-5.6"/>',
  ),
  heart(
    '<path d="M12 20s-7-4.5-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.5-7 10-7 10z"/>',
  ),
  school('<path d="M2 9l10-5 10 5-10 5zM6 11v5c3 2 9 2 12 0v-5"/>'),
  gift(
    '<path d="M4 10h16v10H4zM2 7h20v3H2zM12 7v13M12 7c-2-4-6-3-5 0M12 7c2-4 6-3 5 0"/>',
  ),
  zakat('<path d="M12 3v18M7 8h7a3 3 0 0 1 0 6H8"/>'),
  wallet(
    '<path d="M4 7h15a1 1 0 0 1 1 1v11H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h11v3M16 13h.01"/>',
  ),
  grid('<path d="M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z"/>'),
  eye(
    '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12zM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z"/>',
  ),
  eyeOff(
    '<path d="M3 3l18 18M10.6 5.1A10 10 0 0 1 12 5c6.5 0 10 7 10 7a17 17 0 0 1-3 3.8M6.6 6.6C3.8 8.3 2 12 2 12s3.5 7 10 7a10 10 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2"/>',
  ),
  clockHand('<path d="M12 7v5l3 2M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z"/>'),
  alertCircle(
    '<path d="M12 8v5M12 16h.01M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z"/>',
  ),
  budgets(
    '<path d="M12 3c4.4 0 8 1.3 8 3s-3.6 3-8 3-8-1.3-8-3 3.6-3 8-3zM4 6v6c0 1.7 3.6 3 8 3s8-1.3 8-3V6M4 12v6c0 1.7 3.6 3 8 3s8-1.3 8-3v-6"/>',
  ),
  loans('<path d="M7 7h13l-4-4M17 17H4l4 4"/>'),
  gem('<path d="M6 4h12l3 5-9 11L3 9zM3 9h18"/>'),
  pie('<path d="M12 3a9 9 0 1 0 9 9h-9zM15 3.5A9 9 0 0 1 20.5 9H15z"/>'),
  tag('<path d="M3 3h8l10 10-8 8L3 11zM7.5 7.5h.01"/>'),
  plannedCal('<path d="M4 5h16v15H4zM4 10h16M9 3v4M15 3v4M8 15l2 2 4-4"/>'),
  moon('<path d="M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5z"/>'),
  tabToday('<path d="M3 5h18v16H3zM3 10h18M8 3v4M16 3v4"/>'),
  tabPlan(
    '<path d="M9 6h11M9 12h11M9 18h11M4 6l1 1 2-2M4 12l1 1 2-2M4 18l1 1 2-2"/>',
  ),
  swap('<path d="M4 8h14l-3-3M20 16H6l3 3"/>'),
  arrowDown('<path d="M12 4v12M7 11l5 5 5-5M5 20h14"/>'),
  arrowUp('<path d="M12 20V8M7 13l5-5 5 5M5 4h14"/>'),
  clock('<circle cx="12" cy="13" r="8"/><path d="M12 9v4l2.5 2M9 2h6"/>'),
  search('<circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/>');

  const AppIcon(this._body);
  final String _body;

  String svg({double strokeWidth = 2}) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
      'fill="none" stroke="#000" stroke-width="$strokeWidth" '
      'stroke-linecap="round" stroke-linejoin="round">$_body</svg>';
}

/// Draws an [AppIcon] in [color] (defaults to the ambient icon colour).
class AppIconView extends StatelessWidget {
  const AppIconView(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.strokeWidth = 2,
    this.semanticLabel,
  });

  final AppIcon icon;
  final double size;
  final Color? color;
  final double strokeWidth;

  /// Label for icon-only controls; null marks the icon decorative.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? IconTheme.of(context).color;
    return SvgPicture.string(
      icon.svg(strokeWidth: strokeWidth),
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      colorFilter: tint == null
          ? null
          : ColorFilter.mode(tint, BlendMode.srcIn),
    );
  }
}
