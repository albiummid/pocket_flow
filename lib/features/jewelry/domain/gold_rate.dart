import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';

part 'gold_rate.freezed.dart';

/// Manual 24K (or pure metal) rate per gram stored in minor units.
@freezed
abstract class GoldRate with _$GoldRate {
  const factory GoldRate({
    required String id,
    required Metal metal,
    required int ratePerGramMinor,
    @Default('BDT') String currencyCode,
    required DateTime updatedAt,
  }) = _GoldRate;

  const GoldRate._();

  Currency get currency => Currency.byCode(currencyCode);

  Money get ratePerGram => Money(ratePerGramMinor, currency);

  /// Price of 1 vori (11.664 g) at this 24K per-gram rate.
  Money get ratePerVori =>
      Money((ratePerGramMinor * 11664 + 500) ~/ 1000, currency);
}
