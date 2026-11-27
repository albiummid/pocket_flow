import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/core/money.dart';

part 'goal.freezed.dart';

@freezed
abstract class Goal with _$Goal {
  const factory Goal({
    required String id,
    required String name,
    required int targetMinor,
    @Default(0) int savedMinor,
    @Default('BDT') String currencyCode,
    String? accountId,
    @Default('violet') String colorKey,
    DateTime? deadline,
  }) = _Goal;

  const Goal._();

  Currency get currency => Currency.byCode(currencyCode);

  Money get target => Money(targetMinor, currency);

  Money get saved => Money(savedMinor, currency);
}

/// Progress ratio for [g] clamped to `0.0..1.0`.
double goalProgressRatio(Goal g) {
  if (g.targetMinor <= 0) return 0.0;
  return (g.savedMinor / g.targetMinor).clamp(0.0, 1.0);
}
