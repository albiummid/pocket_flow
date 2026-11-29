import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/theme.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/widgets/capsule_nav.dart';

void main() {
  const items = [
    CapsuleNavItem(label: 'Home', icon: AppIcon.tabHome),
    CapsuleNavItem(label: 'Plan', icon: AppIcon.tabPlan),
    CapsuleNavItem(label: 'Money', icon: AppIcon.bank),
    CapsuleNavItem(label: 'Assets', icon: AppIcon.gem),
  ];

  // One theme object, so the app does not animate between two equal themes.
  final theme = buildAppTheme(brightness: Brightness.light);
  Widget bar(
    int index,
    ValueChanged<int> onSelect, {
    bool selectedLabelOnly = false,
  }) => MaterialApp(
    theme: theme,
    home: Scaffold(
      body: Align(
        alignment: Alignment.bottomLeft,
        child: SizedBox(
          width: 300,
          child: CapsuleNav(
            items: items,
            currentIndex: index,
            selectedLabelOnly: selectedLabelOnly,
            onSelect: onSelect,
          ),
        ),
      ),
    ),
  );

  final pill = find.byWidgetPredicate(
    (w) =>
        w is DecoratedBox &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).color == AppColors.light.navActivePill,
  );

  testWidgets('the pill slides between tabs instead of jumping', (
    tester,
  ) async {
    int? picked;
    await tester.pumpWidget(bar(0, (i) => picked = i));
    final startX = tester.getTopLeft(pill).dx;

    await tester.pumpWidget(bar(2, (i) => picked = i));
    await tester.pump(const Duration(milliseconds: 90));
    final midX = tester.getTopLeft(pill).dx;

    await tester.pumpAndSettle();
    final endX = tester.getTopLeft(pill).dx;

    expect(endX, greaterThan(startX));
    expect(midX, greaterThan(startX));
    expect(midX, lessThan(endX)); // in motion, not teleported
    expect(picked, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all tabs show their labels and tabs still tap', (tester) async {
    int? picked;
    await tester.pumpWidget(bar(1, (i) => picked = i));
    await tester.pumpAndSettle();
    expect(tester.getSize(pill).height, 48);
    for (final label in ['Home', 'Plan', 'Money', 'Assets']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(find.bySemanticsLabel('Assets'));
    expect(picked, 3);
  });

  testWidgets('selectedLabelOnly shows only the selected tab label', (
    tester,
  ) async {
    int? picked;
    await tester.pumpWidget(bar(1, (i) => picked = i, selectedLabelOnly: true));
    await tester.pumpAndSettle();
    expect(find.text('Plan'), findsOneWidget);
    for (final other in ['Home', 'Money', 'Assets']) {
      expect(find.text(other), findsNothing);
    }
    await tester.tap(find.bySemanticsLabel('Assets'));
    expect(picked, 3);
  });

  testWidgets(
    'Cupertino CapsuleNav and AddButton render without a glass shine border',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(
            brightness: Brightness.light,
            platform: TargetPlatform.iOS,
          ),
          home: Scaffold(
            body: Row(
              children: [
                SizedBox(
                  width: 240,
                  child: CapsuleNav(
                    items: items.take(2).toList(),
                    currentIndex: 0,
                    onSelect: (_) {},
                  ),
                ),
                AddButton(semanticLabel: 'Add', onPressed: () {}),
              ],
            ),
          ),
        ),
      );

      final glassPaints = find.byWidgetPredicate(
        (w) => w is BackdropFilter && w.child is CustomPaint,
      );
      expect(glassPaints, findsNothing);
    },
  );
}
