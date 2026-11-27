import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Radius of the arc the three actions sit on, around the + button's centre.
const double _arcRadius = 215;

/// Shows the arc add menu (Expense, Income, Transfer) over the current screen,
/// matching the v2 "Add menu" artboard. Picking an action opens `/add`.
Future<void> showAddMenu(BuildContext context) {
  final router = GoRouter.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: AppLocalizations.of(context).closeAction,
    barrierColor: context.colors.scrim,
    transitionDuration: const Duration(milliseconds: 180),
    transitionBuilder: (_, anim, _, child) =>
        FadeTransition(opacity: anim, child: child),
    pageBuilder: (ctx, _, _) => _AddMenuOverlay(
      onPick: (kind) {
        Navigator.of(ctx).pop();
        router.push('/add?kind=${kind.name}');
      },
    ),
  );
}

class _AddMenuOverlay extends StatelessWidget {
  const _AddMenuOverlay({required this.onPick});

  final ValueChanged<TransactionKind> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    // Centre of the + button (64 px, 16 px from the right and bottom edges).
    final cx = size.width - 16 - 32;
    final cy = size.height - 16 - bottom - 32;

    final actions = [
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

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          for (final a in actions)
            Positioned(
              left: cx + _arcRadius * math.cos(a.deg * math.pi / 180) - 45,
              top: cy - _arcRadius * math.sin(a.deg * math.pi / 180) - 30,
              width: 90,
              child: _ArcAction(
                label: a.label,
                icon: a.icon,
                fill: a.fill,
                on: a.on,
                onTap: () => onPick(a.kind),
              ),
            ),
          Positioned(
            right: 16,
            bottom: 16 + bottom,
            child: Semantics(
              button: true,
              label: l10n.closeAction,
              excludeSemantics: true,
              child: Pressable(
                circle: true,
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: c.paper,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: AppIconView(
                      AppIcon.close,
                      size: AppIconSize.nav,
                      color: c.text,
                      strokeWidth: 2.4,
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
                child: AppIconView(
                  icon,
                  size: AppIconSize.nav,
                  color: on,
                  strokeWidth: 2.2,
                ),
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
