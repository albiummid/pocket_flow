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

/// Floating bottom capsule. The selected tab shows icon and full title on a
/// maroon pill that slides between tabs; the others show the icon only.
class CapsuleNav extends StatelessWidget {
  const CapsuleNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<CapsuleNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tabs = _SlidingTabs(
      items: items,
      currentIndex: currentIndex,
      onSelect: onSelect,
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
                child: CustomPaint(
                  foregroundPainter: _GlassRim(c.navIdle),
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
const double _idlePad = 10;
const double _iconLabelGap = 6;
const double _minGap = 0;

/// The tabs plus one accent pill that slides from the old tab to the new one
/// while the widths of the tabs ease at the same time.
class _SlidingTabs extends StatefulWidget {
  const _SlidingTabs({
    required this.items,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<CapsuleNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;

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

  /// Left edge and width of every tab when [selected] is the active one.
  List<({double x, double w})> _layout(
    int selected,
    List<double> natural,
    double available,
  ) {
    final n = widget.items.length;
    final room = available - _idleTabWidth * (n - 1) - _minGap * (n - 1);
    // If the label does not fit whole, the pill shows the icon alone rather
    // than a clipped "Tod...".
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
    final labelStyle = context.type.section.copyWith(fontSize: 14);
    final labelWidths = [
      for (final item in widget.items)
        // Measured with the user's text scale, rounded up with a pixel to
        // spare, so the real label never lands a hair too wide and gets cut.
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
        _selectedPad * 2 + AppIconSize.nav + _iconLabelGap + w,
    ];
    return SizedBox(
      height: _tabHeight,
      child: LayoutBuilder(
        builder: (context, box) {
          final from = _layout(_from, natural, box.maxWidth);
          final target = _layout(to, natural, box.maxWidth);
          // The most a label may take: what is left after the other tabs.
          final labelRoom =
              box.maxWidth -
              (widget.items.length - 1) * (_idleTabWidth + _minGap) -
              _selectedPad * 2 -
              AppIconSize.nav -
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
                  for (var i = 0; i < widget.items.length; i++)
                    Positioned(
                      left: lerp(from[i].x, target[i].x),
                      width: lerp(from[i].w, target[i].w),
                      top: 0,
                      height: _tabHeight,
                      child: _Tab(
                        item: widget.items[i],
                        selected: i == to,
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
    required this.active,
    required this.maxLabelWidth,
    required this.style,
    required this.onTap,
  });

  final CapsuleNavItem item;
  final bool selected;
  final double active;
  final double maxLabelWidth;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = Color.lerp(c.navIdle, c.navActiveLabel, active)!;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: Pressable(
        radius: _tabHeight / 2,
        onTap: onTap,
        child: ClipRect(
          child: OverflowBox(
            maxWidth: double.infinity,
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              // The icon keeps its place (12 px in) and drifts to 16 px as the
              // tab opens, so it never clips while the tab widens or narrows.
              padding: EdgeInsetsDirectional.only(
                start:
                    _idlePad +
                    (_selectedPad - _idlePad) *
                        (maxLabelWidth > 0 ? active : 0),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIconView(item.icon, size: AppIconSize.nav, color: fg),
                  if (active > 0 && maxLabelWidth > 0) ...[
                    SizedBox(width: _iconLabelGap * active),
                    Opacity(
                      opacity: active,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxLabelWidth),
                        // Scales down a hair instead of ending in "..." if the
                        // real text is ever wider than what was measured.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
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
    final icon = AppIconView(
      AppIcon.plus,
      size: AppIconSize.nav,
      color: c.onPrimary,
    );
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
                    child: CustomPaint(
                      foregroundPainter: _GlassRim(c.onPrimary),
                      child: Container(
                        width: 64,
                        height: 64,
                        color: c.primary.withValues(alpha: 0.62),
                        child: Center(child: icon),
                      ),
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
                      color: c.primary.withValues(alpha: 0.35),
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

/// A 1 px outline around the capsule, bright at the top and fading toward the
/// bottom, as light catching the edge of glass.
class _GlassRim extends CustomPainter {
  const _GlassRim(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(0.5);
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(size.height / 2),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0.08)],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_GlassRim old) => old.color != color;
}
