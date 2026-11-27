import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/units.dart';

enum ZakatNisabStandard { gold, silver }

final class ZakatSummary {
  const ZakatSummary({
    required this.cashAndBank,
    required this.goldAndSilver,
    required this.loansReceivable,
    required this.debtsOwed,
    required this.netZakatable,
    required this.nisabThreshold,
    required this.isAboveNisab,
    required this.zakatDue,
  });

  final Money cashAndBank;
  final Money goldAndSilver;
  final Money loansReceivable;
  final Money debtsOwed;
  final Money netZakatable;
  final Money nisabThreshold;
  final bool isAboveNisab;
  final Money zakatDue;
}

/// 7.5 tola gold in mg (87.48 g) and 52.5 tola silver in mg (612.36 g).
const int kGoldNisabMg =
    7 * Weight.mgPerVori + Weight.mgPerVori ~/ 2; // 87,480 mg
const int kSilverNisabMg =
    52 * Weight.mgPerVori + Weight.mgPerVori ~/ 2; // 612,360 mg

/// Computes zakatable wealth and 2.5% Zakat due using exact integer arithmetic.
ZakatSummary computeZakat({
  required Money cashAndBank,
  required Money goldAndSilver,
  required Money loansReceivable,
  required Money debtsOwed,
  required int goldRatePerGramMinor,
  required int silverRatePerGramMinor,
  required ZakatNisabStandard standard,
}) {
  final currency = cashAndBank.currency;
  final netMinor =
      cashAndBank.minor +
      goldAndSilver.minor +
      loansReceivable.minor -
      debtsOwed.minor;
  final clampedNet = netMinor > 0 ? netMinor : 0;

  final nisabMinor = switch (standard) {
    ZakatNisabStandard.gold =>
      (kGoldNisabMg * goldRatePerGramMinor + 500) ~/ 1000,
    ZakatNisabStandard.silver =>
      (kSilverNisabMg * silverRatePerGramMinor + 500) ~/ 1000,
  };

  final above = nisabMinor > 0 && clampedNet >= nisabMinor;
  // 2.5% = 25 / 1000, rounded to nearest minor unit.
  final dueMinor = above ? (clampedNet * 25 + 500) ~/ 1000 : 0;

  return ZakatSummary(
    cashAndBank: cashAndBank,
    goldAndSilver: goldAndSilver,
    loansReceivable: loansReceivable,
    debtsOwed: debtsOwed,
    netZakatable: Money(clampedNet, currency),
    nisabThreshold: Money(nisabMinor, currency),
    isAboveNisab: above,
    zakatDue: Money(dueMinor, currency),
  );
}
