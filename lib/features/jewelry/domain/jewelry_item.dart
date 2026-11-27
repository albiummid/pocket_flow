import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/units.dart';

part 'jewelry_item.freezed.dart';

enum Metal { gold, silver, other }

@freezed
abstract class JewelryItem with _$JewelryItem {
  const factory JewelryItem({
    required String id,
    required String name,
    required Metal metal,

    /// `24K`, `22K`, `21K`, `18K`. Others have no factor and cannot be valued.
    required String purity,

    /// Gross weight in milligrams.
    required int weightMg,

    /// Weight of stones, which is not metal.
    @Default(0) int stoneWeightMg,
    int? makingChargeMinor,
    int? purchasePriceMinor,
    DateTime? purchasedAt,
    @Default('household') String ownerId,
    String? location,
    @Default(<String>[]) List<String> photos,
    String? model3dRef,
    String? nfcTagId,
    @Default('') String notes,
  }) = _JewelryItem;

  const JewelryItem._();

  Weight get weight => Weight.milligrams(weightMg);

  Weight get metalWeight => Weight.milligrams(weightMg - stoneWeightMg);

  /// Market value of the metal: weight x (karat / 24) x the 24K rate per
  /// gram, in exact integer arithmetic. Null when the purity is unknown.
  /// Making charges are not included.
  Money? value({
    required int ratePerGramMinor,
    Currency currency = Currency.bdt,
  }) {
    final karat = purityKarat(purity);
    if (karat == null) return null;
    // mg x karat x (minor per gram) / (24 karat x 1000 mg per gram), rounded.
    final minor = (metalWeight.mg * karat * ratePerGramMinor + 12000) ~/ 24000;
    return Money(minor, currency);
  }
}

/// The karat in a purity string (`22K` is 22), or null if it is not a karat.
int? purityKarat(String purity) {
  final m = RegExp(r'^(\d{1,2})\s*[kK]$').firstMatch(purity.trim());
  if (m == null) return null;
  final karat = int.parse(m.group(1)!);
  return karat >= 1 && karat <= 24 ? karat : null;
}
