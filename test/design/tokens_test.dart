import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/tokens.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('AppColors.withAccent', () {
    const indigo = Color(0xFF4338CA);
    const teal = Color(0xFF0F766E);
    const amber = Color(0xFFB45309);
    const brightLime = Color(0xFFA3E635);

    for (final entry in <String, AppColors>{
      'light': AppColors.light,
      'dark': AppColors.dark,
      'darkPureBlack': AppColors.darkPureBlack,
    }.entries) {
      test('${entry.key} derives nav and day-pill tokens from accent', () {
        final base = entry.value;
        for (final accent in [indigo, teal, amber, brightLime]) {
          final themed = base.withAccent(accent);

          expect(themed.primary, accent);
          expect(themed.navActivePill, isNot(base.navActivePill));
          expect(themed.navActiveLabel, isNot(base.navActiveLabel));
          expect(
            themed.dayPillSelectedBottom,
            isNot(base.dayPillSelectedBottom),
          );

          expect(
            _contrastRatio(themed.navActiveLabel, themed.navActivePill),
            greaterThanOrEqualTo(4.5),
            reason: 'navActiveLabel must be legible on navActivePill',
          );
          expect(
            _contrastRatio(themed.onPrimary, themed.dayPillSelectedBottom),
            greaterThanOrEqualTo(4.5),
            reason: 'onPrimary must be legible on dayPillSelectedBottom',
          );
          expect(
            _contrastRatio(themed.primaryText, themed.paper),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            _contrastRatio(themed.accentText, themed.accentSoft),
            greaterThanOrEqualTo(4.5),
          );
        }
      });
    }
  });
}
