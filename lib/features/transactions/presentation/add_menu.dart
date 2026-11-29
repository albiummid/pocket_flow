import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Radius of the arc the three actions sit on, around the + button's centre.
const double _modernArcRadius = 215;

/// Shows the arc add menu (Expense, Income, Transfer) over the current screen.
///
/// When [classic] is true, actions spring out in an Ivy-style triangle from
/// the centered ClassicNav + button over a frosted scrim, and the button turns
/// into a close cross.
Future<void> showAddMenu(BuildContext context, {bool classic = false}) {
  final router = GoRouter.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: AppLocalizations.of(context).closeAction,
    barrierColor: classic ? Colors.transparent : context.colors.scrim,
    transitionDuration: const Duration(milliseconds: 240),
    transitionBuilder: (_, _, _, child) => child,
    pageBuilder: (ctx, anim, _) => _AddMenuOverlay(
      animation: anim,
      classic: classic,
      onPick: (kind) {
        Navigator.of(ctx).pop();
        router.push('/add?kind=${kind.name}');
      },
    ),
  );
}

class _AddMenuOverlay extends StatelessWidget {
  const _AddMenuOverlay({
    required this.animation,
    required this.classic,
    required this.onPick,
  });

  final Animation<double> animation;
  final bool classic;
  final ValueChanged<TransactionKind> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final bottom = MediaQuery.paddingOf(context).bottom;

    // Centre of the + button in the active navbar style.
    final cx = classic ? size.width / 2 : size.width - 16 - 32;
    final cy = classic
        ? size.height - 48 - bottom
        : size.height - 16 - bottom - 32;

    final classicActions = [
      (
        kind: TransactionKind.transfer,
        label: l10n.kindTransfer,
        icon: AppIcon.swap,
        fill: c.transfer,
        on: c.onTransfer,
        dx: 0.0,
        dy: -188.0,
      ),
      (
        kind: TransactionKind.income,
        label: l10n.kindIncome,
        icon: AppIcon.arrowDown,
        fill: c.income,
        on: c.onIncome,
        dx: -96.0,
        dy: -102.0,
      ),
      (
        kind: TransactionKind.expense,
        label: l10n.kindExpense,
        icon: AppIcon.arrowUp,
        fill: c.expense,
        on: c.onExpense,
        dx: 96.0,
        dy: -102.0,
      ),
    ];

    final modernActions = [
      (
        kind: TransactionKind.income,
        label: l10n.kindIncome,
        icon: AppIcon.arrowDown,
        fill: c.income,
        on: c.onIncome,
        deg: 115.0,
      ),
      (
        kind: TransactionKind.transfer,
        label: l10n.kindTransfer,
        icon: AppIcon.swap,
        fill: c.transfer,
        on: c.onTransfer,
        deg: 140.0,
      ),
      (
        kind: TransactionKind.expense,
        label: l10n.kindExpense,
        icon: AppIcon.arrowUp,
        fill: c.expense,
        on: c.onExpense,
        deg: 90.0,
      ),
    ];

    final reveal = CurvedAnimation(
      parent: animation,
      curve: classic ? Curves.easeOutBack : Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final fade = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    return Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final t = reveal.value;
          final f = fade.value.clamp(0.0, 1.0);
          return Stack(
            children: [
              if (classic)
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 6 * f, sigmaY: 6 * f),
                      child: ColoredBox(
                        color: c.scrim.withValues(alpha: c.scrim.a * f),
                      ),
                    ),
                  ),
                ),
              if (classic)
                for (final a in classicActions)
                  Positioned(
                    left: cx + a.dx * t - 60,
                    top: cy + a.dy * t - 32,
                    width: 120,
                    child: Opacity(
                      opacity: f,
                      child: Transform.scale(
                        scale: (0.35 + 0.65 * t).clamp(0.0, 1.2),
                        child: _IvyAction(
                          label: a.label,
                          icon: a.icon,
                          fill: a.fill,
                          on: a.on,
                          onTap: () => onPick(a.kind),
                        ),
                      ),
                    ),
                  )
              else
                for (final a in modernActions)
                  Positioned(
                    left:
                        cx +
                        (_modernArcRadius * t) *
                            math.cos(a.deg * math.pi / 180) -
                        60,
                    top:
                        cy -
                        (_modernArcRadius * t) *
                            math.sin(a.deg * math.pi / 180) -
                        30,
                    width: 120,
                    child: Opacity(
                      opacity: f,
                      child: Transform.scale(
                        scale: (0.4 + 0.6 * t).clamp(0.0, 1.2),
                        child: _ArcAction(
                          label: a.label,
                          icon: a.icon,
                          fill: a.fill,
                          on: a.on,
                          onTap: () => onPick(a.kind),
                        ),
                      ),
                    ),
                  ),
              Positioned(
                left: cx - (classic ? 26 : 32),
                top: cy - (classic ? 26 : 32),
                child: Semantics(
                  button: true,
                  label: l10n.closeAction,
                  excludeSemantics: true,
                  child: Pressable(
                    circle: !classic,
                    radius: classic ? 18 : 32,
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: classic ? 52 : 64,
                      height: classic ? 52 : 64,
                      decoration: BoxDecoration(
                        color: c.paper,
                        shape: classic ? BoxShape.rectangle : BoxShape.circle,
                        borderRadius: classic
                            ? BorderRadius.circular(18)
                            : null,
                        boxShadow: classic
                            ? [
                                BoxShadow(
                                  color: c.scrim.withValues(alpha: 0.25),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Transform.rotate(
                          angle: (1 - f) * (-math.pi / 4),
                          child: AppIconView(
                            AppIcon.close,
                            size: AppIconSize.nav,
                            color: c.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _IvyAction extends StatelessWidget {
  const _IvyAction({
    required this.label,
    required this.icon,
    required this.fill,
    required this.on,
    required this.onTap,
  });

  final String label;
  final AppIcon icon;
  final Color fill;
  final Color on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 20,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: fill.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: AppIconView(icon, size: AppIconSize.nav, color: on),
              ),
            ),
            const SizedBox(height: AppSpace.s8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.section.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.onInk,
                shadows: [
                  Shadow(
                    color: c.scrim,
                    blurRadius: 8,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArcAction extends StatelessWidget {
  const _ArcAction({
    required this.label,
    required this.icon,
    required this.fill,
    required this.on,
    required this.onTap,
  });

  final String label;
  final AppIcon icon;
  final Color fill;
  final Color on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 16,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
              child: Center(
                child: AppIconView(icon, size: AppIconSize.nav, color: on),
              ),
            ),
            const SizedBox(height: AppSpace.s8),
            Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.paper,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                label,
                style: context.type.section.copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
