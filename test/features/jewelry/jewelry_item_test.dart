import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';

void main() {
  test('purity karat', () {
    expect(purityKarat('22K'), 22);
    expect(purityKarat('18k'), 18);
    expect(purityKarat(' 24K '), 24);
    expect(purityKarat('traditional'), isNull);
    expect(purityKarat('30K'), isNull);
  });

  test('one vori of 22K gold at Tk 10,000 per gram is valued exactly', () {
    const item = JewelryItem(
      id: 'j1',
      name: 'Bangle',
      metal: Metal.gold,
      purity: '22K',
      weightMg: 11664,
    );
    // 11.664 g x 22/24 x Tk 10,000 = Tk 106,920.00
    expect(
      item.value(ratePerGramMinor: 1000000),
      const Money(10692000, Currency.bdt),
    );
  });

  test('stones are not metal and are left out of the value', () {
    const item = JewelryItem(
      id: 'j2',
      name: 'Ring',
      metal: Metal.gold,
      purity: '24K',
      weightMg: 5000,
      stoneWeightMg: 1000,
    );
    expect(item.metalWeight.mg, 4000);
    expect(
      item.value(ratePerGramMinor: 1000000),
      const Money(4000000, Currency.bdt),
    );
  });

  test('an unknown purity cannot be valued', () {
    const item = JewelryItem(
      id: 'j3',
      name: 'Chain',
      metal: Metal.gold,
      purity: 'traditional',
      weightMg: 1000,
    );
    expect(item.value(ratePerGramMinor: 1000000), isNull);
  });
}
