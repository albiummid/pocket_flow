import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';

/// Opens a Khata bottom sheet: paper-toned, [AppRadius.sheet] top corners,
/// a grabber, and keyboard-aware padding. Used by the entry keypad, category
/// picker and other sheets so they all look alike.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool fullHeight = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    // Above the tab shell, so the bottom nav and + button sit under the scrim.
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.paper,
    barrierColor: context.colors.scrim.withValues(
      alpha: context.colors.scrim.a * 0.7,
    ),
    constraints: fullHeight
        ? BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height)
        : null,
    // A hairline on the top edge keeps the sheet readable against a dark,
    // dimmed screen where paper and backdrop are almost the same colour.
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
      side: BorderSide(color: context.colors.edge),
    ),
    builder: (ctx) => AppSheetFrame(child: builder(ctx)),
  );
}

/// The grabber plus keyboard inset around a sheet's content.
class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpace.s12),
          ExcludeSemantics(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: c.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s12),
          Flexible(child: child),
        ],
      ),
    );
  }
}

/// Shared Ivy-style bottom sheet anatomy: bold title row with close (and
/// optional delete) button, scrollable body, and a pinned full-width pill CTA.
class IvySheetBody extends StatelessWidget {
  const IvySheetBody({
    super.key,
    required this.title,
    required this.closeLabel,
    required this.child,
    this.ctaLabel,
    this.onCta,
    this.onDelete,
    this.deleteLabel,
  });

  final String title;
  final String closeLabel;
  final Widget child;
  final String? ctaLabel;
  final VoidCallback? onCta;
  final VoidCallback? onDelete;
  final String? deleteLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.title.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (onDelete != null) ...[
                Semantics(
                  button: true,
                  label: deleteLabel ?? 'Delete',
                  excludeSemantics: true,
                  child: Pressable(
                    circle: true,
                    onTap: onDelete,
                    child: Container(
                      width: kMinTapTarget,
                      height: kMinTapTarget,
                      decoration: BoxDecoration(
                        color: c.expense.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: AppIconView(
                          AppIcon.trash,
                          size: AppIconSize.control,
                          color: c.expense,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.s8),
              ],
              Semantics(
                button: true,
                label: closeLabel,
                excludeSemantics: true,
                child: Pressable(
                  circle: true,
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: kMinTapTarget,
                    height: kMinTapTarget,
                    decoration: BoxDecoration(
                      color: c.card,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: AppIconView(
                        AppIcon.close,
                        size: AppIconSize.control,
                        color: c.text,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: child,
          ),
        ),
        if (ctaLabel != null)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: SizedBox(
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: c.primary,
                    foregroundColor: c.onPrimary,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: onCta,
                  child: Text(
                    ctaLabel!,
                    style: context.type.section.copyWith(
                      color: c.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A centred dialog in the same style (due popup, confirmations).
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (ctx) => Dialog(
      backgroundColor: ctx.colors.card,
      insetPadding: const EdgeInsets.all(AppSpace.s20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: builder(ctx),
    ),
  );
}

/// A sheet that expands from the top edge (the Today menu), anchored to the
/// tapped header control. Tapping the dimmed area closes it.
Future<T?> showAppTopSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required String barrierLabel,
  Alignment anchorAlignment = Alignment.topRight,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    barrierColor: context.colors.scrim,
    transitionDuration: const Duration(milliseconds: 240),
    transitionBuilder: (_, anim, _, child) {
      final curved = CurvedAnimation(
        parent: anim,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          alignment: anchorAlignment,
          child: child,
        ),
      );
    },
    pageBuilder: (ctx, _, _) => Align(
      alignment: Alignment.topCenter,
      child: Material(
        color: ctx.colors.paper,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(AppRadius.sheet),
          ),
        ),
        child: SafeArea(bottom: false, child: builder(ctx)),
      ),
    ),
  );
}
