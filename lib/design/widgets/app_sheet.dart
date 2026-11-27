import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/tokens.dart';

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
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.paper,
    barrierColor: context.colors.scrim,
    constraints: fullHeight
        ? BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height)
        : null,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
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
