import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/platform_style.dart';
import 'package:pocket_flow/design/tokens.dart';

/// Makes [child] tappable with a visible press effect (ripple on Android,
/// highlight on every platform) plus a light haptic tick. Needs no iOS theme.
///
/// The effect is drawn in a transparent [Material] stacked *above* [child], so
/// it shows over the child's own fill. Pass the child's corner [radius], or
/// [circle] for round controls, so the effect is clipped to its shape.
class Pressable extends StatelessWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.child,
    this.radius = 0,
    this.circle = false,
    this.haptic = true,
    this.effectColor,
  });

  final VoidCallback? onTap;
  final Widget child;
  final double radius;
  final bool circle;
  final bool haptic;

  /// Colour of the press effect; defaults to the text colour, softened.
  final Color? effectColor;

  @override
  Widget build(BuildContext context) {
    final shape = circle
        ? const CircleBorder()
        : RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    final tap = onTap;
    final effect = effectColor ?? context.colors.text;
    final ios = isCupertino(context);
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: shape,
              // Material: a ripple. Cupertino: a soft highlight, no ripple.
              splashFactory: ios
                  ? NoSplash.splashFactory
                  : InkRipple.splashFactory,
              splashColor: effect.withValues(alpha: 0.16),
              highlightColor: effect.withValues(alpha: ios ? 0.14 : 0.08),
              onTap: tap == null
                  ? null
                  : () {
                      if (haptic) HapticFeedback.selectionClick();
                      tap();
                    },
            ),
          ),
        ),
      ],
    );
  }
}
