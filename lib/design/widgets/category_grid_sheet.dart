import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';

/// One tile in the category grid.
@immutable
class CategoryGridItem {
  const CategoryGridItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.fill,
    required this.onFill,
  });

  final String id;
  final String label;
  final AppIcon icon;
  final Color fill;
  final Color onFill;
}

/// The "Choose category" sheet from the v2 transaction details artboard: a
/// four-column grid of round coloured tiles with the selection ringed.
/// Returns the picked id, or null if dismissed.
Future<String?> showCategoryGridSheet(
  BuildContext context, {
  required String title,
  required List<CategoryGridItem> items,
  required String? selectedId,
}) {
  return showAppSheet<String>(
    context: context,
    builder: (_) =>
        CategoryGridSheet(title: title, items: items, selectedId: selectedId),
  );
}

class CategoryGridSheet extends StatelessWidget {
  const CategoryGridSheet({
    super.key,
    required this.title,
    required this.items,
    required this.selectedId,
  });

  final String title;
  final List<CategoryGridItem> items;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s20,
        AppSpace.s4,
        AppSpace.s20,
        AppSpace.s20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.type.title.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, box) {
              final cell = box.maxWidth / 4;
              return Wrap(
                runSpacing: 18,
                children: [
                  for (final k in items)
                    SizedBox(
                      width: cell,
                      child: _CategoryCell(
                        item: k,
                        selected: k.id == selectedId,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryCell extends StatelessWidget {
  const _CategoryCell({required this.item, required this.selected});

  final CategoryGridItem item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: Pressable(
        radius: 16,
        onTap: () => Navigator.of(context).pop(item.id),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: item.fill,
                shape: BoxShape.circle,
                boxShadow: selected
                    ? [
                        BoxShadow(color: c.primary, spreadRadius: 6),
                        BoxShadow(color: c.paper, spreadRadius: 3),
                      ]
                    : null,
              ),
              child: Center(
                child: AppIconView(
                  item.icon,
                  size: AppIconSize.nav,
                  color: item.onFill,
                ),
              ),
            ),
            const SizedBox(height: AppSpace.s8),
            Text(
              item.label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: context.type.label.copyWith(
                color: c.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
