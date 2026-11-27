import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/today/presentation/today_providers.dart';

/// An amount that turns into `৳ ••••` while hide-amounts is on and its card
/// [id] has not been tapped open.
class HideableAmount extends ConsumerWidget {
  const HideableAmount({
    super.key,
    required this.id,
    required this.money,
    required this.style,
    this.color,
    this.prefix = '',
  });

  final String id;
  final Money money;
  final TextStyle style;
  final Color? color;

  /// Shown only while the amount is visible, e.g. `+` for income.
  final String prefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(amountVisibleProvider(id));
    final fmt = ref.watch(amountFormatProvider);
    return Text(
      visible ? '$prefix${fmt.format(money)}' : maskedAmount(money.currency),
      style: color == null ? style : style.copyWith(color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// What a hidden amount looks like.
String maskedAmount(Currency currency) => '${currency.symbol} ••••';
