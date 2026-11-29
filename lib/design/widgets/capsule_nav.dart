import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/platform_style.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';

class CapsuleNavItem {
  const CapsuleNavItem({required this.label, required this.icon});

  final String label;
  final AppIcon icon;
}

/// Floating bottom capsule. By default all tabs show their icon and label;
/// when [selectedLabelOnly] is true, only the selected tab shows its label.
class CapsuleNav extends StatelessWidget {
  const CapsuleNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    this.selectedLabelOnly = false,
  });

  final List<CapsuleNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final bool selectedLabelOnly;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tabs = _SlidingTabs(
      items: items,
      currentIndex: currentIndex,
      onSelect: onSelect,
      selectedLabelOnly: selectedLabelOnly,
    );
    const radius = AppRadius.capsule;
    final Widget bar = isCupertino(context)
        // Cupertino: frosted glass. A light blur (strong blur washes the page
        // out), a see-through tint, a hairline rim that is brighter at the
        // top, and a shadow drawn only outside the capsule so it does not show
        // through the glass.
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: c.brightness == Brightness.dark ? 0.14 : 0.08,
                  ),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                  blurStyle: BlurStyle.outer,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  color: c.navCapsule.withValues(
                    alpha: c.brightness == Brightness.dark ? 0.5 : 0.6,
                  ),
                  child: Center(child: tabs),
                ),
              ),
            ),
          )
        // Material: a solid capsule with a soft shadow.
        : Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: c.navCapsule,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x381B1B2F),
                  blurRadius: 28,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Center(child: tabs),
          );
    return Semantics(container: true, label: 'Main', child: bar);
  }
}

const double _tabHeight = 48;
const double _idleTabWidth = 44;
const double _selectedPad = 12;
const double _iconLabelGap = 5;

/// The tabs plus one accent pill that slides from the old tab to the new one.
class _SlidingTabs extends StatefulWidget {
  const _SlidingTabs({
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    required this.selectedLabelOnly,
  });

  final List<CapsuleNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final bool selectedLabelOnly;

  @override
  State<_SlidingTabs> createState() => _SlidingTabsState();
}

class _SlidingTabsState extends State<_SlidingTabs>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: 1,
  );
  late int _from = widget.currentIndex;

  @override
  void didUpdateWidget(_SlidingTabs old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) {
      _from = old.currentIndex;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<({double x, double w})> _layout(
    int selected,
    List<double> natural,
    double available,
  ) {
    final n = widget.items.length;
    if (!widget.selectedLabelOnly || n == 0) {
      final w = n > 0 ? available / n : 0.0;
      return [for (var i = 0; i < n; i++) (x: i * w, w: w)];
    }
    final room = available - _idleTabWidth * (n - 1);
    final selectedWidth = natural[selected] <= room
        ? natural[selected]
        : _idleTabWidth;
    final widths = [
      for (var i = 0; i < n; i++) i == selected ? selectedWidth : _idleTabWidth,
    ];
    final used = widths.fold<double>(0, (a, b) => a + b);
    final gap = n > 1 ? ((available - used) / (n - 1)).clamp(0, 1e9) : 0.0;
    var x = 0.0;
    final out = <({double x, double w})>[];
    for (var i = 0; i < n; i++) {
      out.add((x: x, w: widths[i]));
      x += widths[i] + gap;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final to = widget.currentIndex;
    final n = widget.items.length;
    final labelStyle = context.type.section.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w700,
    );
    final labelWidths = [
      for (final item in widget.items)
        (TextPainter(
              text: TextSpan(text: item.label, style: labelStyle),
              maxLines: 1,
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
            )..layout()).width.ceilToDouble() +
            1,
    ];
    final natural = [
      for (final w in labelWidths)
        _selectedPad * 2 + AppIconSize.control + _iconLabelGap + w,
    ];
    return SizedBox(
      height: _tabHeight,
      child: LayoutBuilder(
        builder: (context, box) {
          final from = _layout(_from, natural, box.maxWidth);
          final target = _layout(to, natural, box.maxWidth);
          final labelRoom =
              box.maxWidth -
              (n - 1) * _idleTabWidth -
              _selectedPad * 2 -
              AppIconSize.control -
              _iconLabelGap;
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = Curves.easeOutCubic.transform(_controller.value);
              double lerp(double a, double b) => a + (b - a) * t;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: lerp(from[_from].x, target[to].x),
                    width: lerp(from[_from].w, target[to].w),
                    top: 0,
                    height: _tabHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.navActivePill,
                        borderRadius: BorderRadius.circular(_tabHeight / 2),
                      ),
                    ),
                  ),
                  for (var i = 0; i < n; i++)
                    Positioned(
                      left: lerp(from[i].x, target[i].x),
                      width: lerp(from[i].w, target[i].w),
                      top: 0,
                      height: _tabHeight,
                      child: _Tab(
                        item: widget.items[i],
                        selected: i == to,
                        selectedLabelOnly: widget.selectedLabelOnly,
                        // 1 when this tab is fully active, 0 when idle.
                        active: i == to
                            ? t
                            : (i == _from && _from != to ? 1 - t : 0),
                        maxLabelWidth: labelWidths[i] <= labelRoom
                            ? labelWidths[i]
                            : 0,
                        style: labelStyle,
                        onTap: () => widget.onSelect(i),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.selected,
    required this.selectedLabelOnly,
    required this.active,
    required this.maxLabelWidth,
    required this.style,
    required this.onTap,
  });

  final CapsuleNavItem item;
  final bool selected;
  final bool selectedLabelOnly;
  final double active;
  final double maxLabelWidth;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = Color.lerp(c.navIdle, c.navActiveLabel, active)!;
    final showLabel = !selectedLabelOnly || (active > 0 && maxLabelWidth > 0);
    final labelOpacity = selectedLabelOnly ? active : 1.0;
    final gap = selectedLabelOnly ? _iconLabelGap * active : _iconLabelGap;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: Pressable(
        radius: _tabHeight / 2,
        onTap: onTap,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIconView(item.icon, size: AppIconSize.control, color: fg),
                if (showLabel) ...[
                  SizedBox(width: gap),
                  Flexible(
                    child: Opacity(
                      opacity: labelOpacity,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          item.label,
                          maxLines: 1,
                          softWrap: false,
                          style: style.copyWith(color: fg),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The round add button next to the capsule.
class AddButton extends StatelessWidget {
  const AddButton({
    super.key,
    required this.onPressed,
    required this.semanticLabel,
  });

  final VoidCallback onPressed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final icon = AppIconView(AppIcon.plus, size: 26, color: c.onPrimary);
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Pressable(
        circle: true,
        onTap: onPressed,
        child: isCupertino(context)
            // Cupertino: the same frosted glass as the nav capsule, tinted
            // with the accent, so the page shows through it too.
            ? DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: c.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                      blurStyle: BlurStyle.outer,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      width: 64,
                      height: 64,
                      color: c.primary.withValues(alpha: 0.62),
                      child: Center(child: icon),
                    ),
                  ),
                ),
              )
            // Material: solid accent with a soft glow.
            : Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: c.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: c.glow,
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Center(child: icon),
              ),
      ),
    );
  }
}

/// Ivy Wallet-style docked bottom bar: Home on the left, centered raised +
/// button, Money on the right.
class ClassicNav extends StatelessWidget {
  const ClassicNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    required this.onAdd,
    required this.addSemanticLabel,
  }) : assert(items.length == 2);

  static const double _raise = 10;

  final List<CapsuleNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  final String addSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Semantics(
      container: true,
      label: 'Main',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: _raise),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.paper,
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      Expanded(
                        child: _ClassicTab(
                          item: items[0],
                          selected: currentIndex == 0,
                          onTap: () => onSelect(0),
                        ),
                      ),
                      const SizedBox(width: 72),
                      Expanded(
                        child: _ClassicTab(
                          item: items[1],
                          selected: currentIndex == 1,
                          onTap: () => onSelect(1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Semantics(
                button: true,
                label: addSemanticLabel,
                excludeSemantics: true,
                child: Pressable(
                  radius: 18,
                  onTap: onAdd,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: c.glow,
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: AppIconView(
                        AppIcon.plus,
                        size: 24,
                        color: c.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassicTab extends StatelessWidget {
  const _ClassicTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final CapsuleNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.primaryText : c.text2;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: Pressable(
        radius: 16,
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIconView(item.icon, size: AppIconSize.control, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.section.copyWith(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: fg,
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
