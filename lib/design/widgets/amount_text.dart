import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';

/// Shows [money] using [format]. The caller supplies the format (usually from
/// settings) so this widget stays free of feature code.
class AmountText extends StatelessWidget {
  const AmountText({
    super.key,
    required this.money,
    required this.format,
    required this.style,
    this.color,
  });

  final Money money;
  final AmountFormat format;
  final TextStyle style;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      format.format(money),
      style: color == null ? style : style.copyWith(color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
