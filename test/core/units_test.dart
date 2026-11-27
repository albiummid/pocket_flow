import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/units.dart';

void main() {
  test('one vori is 11.664 g', () {
    expect(Weight.fromVori(vori: 1).mg, 11664);
    expect(Weight.parseGrams('11.664').toVori().format(), '1 vori');
  });

  test('4 vori 6 ana 2 rati is 51.273 g', () {
    final w = Weight.fromVori(vori: 4, ana: 6, rati: 2);
    expect(w.mg, 51273);
    expect(w.grams(), '51.273');
    final p = w.toVori();
    expect((p.vori, p.ana, p.rati, p.leftoverMg), (4, 6, 2, 0));
  });

  test('formats in English and Bangla, skipping zero parts', () {
    final p = Weight.fromVori(vori: 4, ana: 6, rati: 2).toVori();
    expect(p.format(), '4 vori 6 ana 2 rati');
    expect(p.format(bangla: true), '৪ ভরি ৬ আনা ২ রতি');
    expect(const Weight.zero().toVori().format(), '0 rati');
    expect(Weight.fromVori(ana: 3).toVori().format(), '3 ana');
  });

  test('grams parsing accepts up to milligram precision', () {
    expect(Weight.parseGrams('2.5').mg, 2500);
    expect(Weight.parseGrams('10').mg, 10000);
    expect(() => Weight.parseGrams('1.2345'), throwsFormatException);
    expect(() => Weight.parseGrams('abc'), throwsFormatException);
  });

  test('grams text', () {
    expect(const Weight.milligrams(1500).grams(), '1.500');
    expect(const Weight.milligrams(1500).grams(decimals: 1), '1.5');
    expect(const Weight.milligrams(1500).grams(decimals: 0), '1');
  });

  test(
    'vori parts convert back to within 1 mg for every weight up to 60 g',
    () {
      for (var mg = 0; mg <= 60000; mg++) {
        final p = Weight.milligrams(mg).toVori();
        final back = Weight.fromVori(
          vori: p.vori,
          ana: p.ana,
          rati: p.rati,
          mg: p.leftoverMg,
        ).mg;
        expect(
          (back - mg).abs() <= 1,
          isTrue,
          reason: '$mg mg came back as $back mg',
        );
      }
    },
  );

  test(
    'a rati is half a milligram off whole, so odd rati round to the nearest mg',
    () {
      expect(Weight.fromVori(rati: 1).mg, 122); // 121.5 mg
      expect(Weight.fromVori(rati: 2).mg, 243);
      expect(Weight.fromVori(ana: 1).mg, Weight.fromVori(rati: 6).mg);
    },
  );
}
