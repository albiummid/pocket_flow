import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';

void main() {
  testWidgets('every AppIcon renders at 24 px', (tester) async {
    for (final icon in AppIcon.values) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            child: AppIconView(icon, color: const Color(0xFF000000)),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: icon.name);
      expect(tester.getSize(find.byType(AppIconView)), const Size(24, 24));
    }
  });
}
