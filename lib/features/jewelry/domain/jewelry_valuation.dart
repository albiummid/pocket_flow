import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/units.dart';
import 'package:pocket_flow/features/jewelry/domain/gold_rate.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';

/// Aggregate valuation and weight totals across jewelry holdings.
final class JewelrySummary {
  const JewelrySummary({
    required this.itemCount,
    required this.goldCount,
    required this.silverCount,
    required this.goldWeightMg,
    required this.silverWeightMg,
    required this.marketValue,
    required this.sellBackValue,
    required this.goldValue,
  });

  final int itemCount;
  final int goldCount;
  final int silverCount;
  final int goldWeightMg;
  final int silverWeightMg;
  final Money marketValue;
  final Money sellBackValue;
  final Money goldValue;

  Weight get goldWeight => Weight.milligrams(goldWeightMg);

  Weight get silverWeight => Weight.milligrams(silverWeightMg);
}

/// Computes market and sell-back valuations from [items] and manual [rates].
///
/// Typical Bangladesh jewelry sell-back deducts ~15% from pure metal value.
JewelrySummary summarizeJewelry(
  List<JewelryItem> items,
  List<GoldRate> rates,
  Currency currency,
) {
  final rateByMetal = <Metal, int>{};
  for (final r in rates) {
    if (r.currencyCode == currency.code && r.ratePerGramMinor > 0) {
      rateByMetal[r.metal] = r.ratePerGramMinor;
    }
  }

  var goldCount = 0;
  var silverCount = 0;
  var goldMg = 0;
  var silverMg = 0;
  var totalMarketMinor = 0;
  var goldValueMinor = 0;

  for (final item in items) {
    final netMg = item.metalWeight.mg;
    if (item.metal == Metal.gold) {
      goldCount++;
      goldMg += netMg;
    } else if (item.metal == Metal.silver) {
      silverCount++;
      silverMg += netMg;
    }

    final rate = rateByMetal[item.metal];
    if (rate != null) {
      final v = item.value(ratePerGramMinor: rate, currency: currency);
      if (v != null) {
        totalMarketMinor += v.minor;
        if (item.metal == Metal.gold) {
          goldValueMinor += v.minor;
        }
      }
    }
  }

  // 85% of pure metal market value for same-day buyback estimate.
  final sellBackMinor = (totalMarketMinor * 85 + 50) ~/ 100;

  return JewelrySummary(
    itemCount: items.length,
    goldCount: goldCount,
    silverCount: silverCount,
    goldWeightMg: goldMg,
    silverWeightMg: silverMg,
    marketValue: Money(totalMarketMinor, currency),
    sellBackValue: Money(sellBackMinor, currency),
    goldValue: Money(goldValueMinor, currency),
  );
}

/// Formats [weight] in tola to two decimal places using exact integer math.
String formatTola(Weight weight, {bool bangla = false}) {
  final hundredths =
      (weight.mg * 100 + Weight.mgPerVori ~/ 2) ~/ Weight.mgPerVori;
  final whole = hundredths ~/ 100;
  final frac = (hundredths % 100).toString().padLeft(2, '0');
  final raw = '$whole.$frac';
  return bangla ? toBanglaDigits(raw) : raw;
}
