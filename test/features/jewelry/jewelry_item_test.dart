import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/units.dart';
import 'package:pocket_flow/features/jewelry/domain/gold_rate.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_valuation.dart';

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

  test('summarizeJewelry aggregates weights, market value, and sell-back', () {
    final rates = [
      GoldRate(
        id: 'rate_gold',
        metal: Metal.gold,
        ratePerGramMinor: 1000000, // ৳ 10,000 / g
        updatedAt: DateTime(2026, 11, 25),
      ),
    ];
    const items = [
      JewelryItem(
        id: 'j1',
        name: 'Necklace',
        metal: Metal.gold,
        purity: '24K',
        weightMg: 11664, // 1 vori
      ),
      JewelryItem(
        id: 'j2',
        name: 'Bangle',
        metal: Metal.gold,
        purity: '22K',
        weightMg: 11664, // 1 vori
      ),
    ];

    final summary = summarizeJewelry(items, rates, Currency.bdt);
    expect(summary.goldCount, 2);
    expect(summary.goldWeightMg, 23328);
    // 11664000 + 10692000 = 22356000
    expect(summary.marketValue, const Money(22356000, Currency.bdt));
    // 85% of 22356000 = 19002600
    expect(summary.sellBackValue, const Money(19002600, Currency.bdt));
    expect(formatTola(const Weight.milligrams(23328)), '2.00');
  });
}
