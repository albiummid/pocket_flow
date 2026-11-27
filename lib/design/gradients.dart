import 'package:material_ui/material_ui.dart';

abstract final class AppGradients {
  /// The dark hero card at the top of Today.
  static LinearGradient hero(Brightness b) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: b == Brightness.dark
        ? const [Color(0xFF1F1F24), Color(0xFF43434D)]
        : const [Color(0xFF1B1B2F), Color(0xFF77758A)],
  );

  static LinearGradient income() => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1FCF9C), Color(0xFF5BF0CC)],
  );

  static LinearGradient expense() => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B1B2F), Color(0xFF3A3A55)],
  );

  /// Ink on the income gradient and light text on the expense gradient.
  static const onIncome = Color(0xFF062A1F);
  static const onExpense = Color(0xFFFFFDF8);
  static const onHero = Color(0xFFFFFDF8);
  static const heroTrack = Color(0x38FFFFFF);
  static const heroFill = Color(0xFF3EE0AE);
}
