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
  static const heroShadow = Color(0x2E1B1B2F);
  static const incomeShadow = Color(0x471FCF9C);
  static const expenseShadow = Color(0x331B1B2F);

  /// The gradient, ink colour and shadow for a menu tile (Budgets, Loans...).
  static MenuTileStyle menuTile(MenuTile tile) => switch (tile) {
    MenuTile.budgets => const MenuTileStyle(
      Color(0xFF3A2FB8),
      Color(0xFF6E5FF0),
      Color(0xFFFFFFFF),
      Color(0x593A2FB8),
    ),
    MenuTile.loans => const MenuTileStyle(
      Color(0xFF6CC0FA),
      Color(0xFF2E86D6),
      Color(0xFF04213A),
      Color(0x4D2E86D6),
    ),
    MenuTile.jewelry => const MenuTileStyle(
      Color(0xFFF8DB7E),
      Color(0xFFC8922A),
      Color(0xFF2B2105),
      Color(0x4DC8922A),
    ),
    MenuTile.insights => const MenuTileStyle(
      Color(0xFF1FCF9C),
      Color(0xFF5BF0CC),
      Color(0xFF062A1F),
      Color(0x4D1FCF9C),
    ),
    MenuTile.categories => const MenuTileStyle(
      Color(0xFFE6489A),
      Color(0xFFA3124F),
      Color(0xFFFFFFFF),
      Color(0x59A3124F),
    ),
    MenuTile.planned => const MenuTileStyle(
      Color(0xFFFFB070),
      Color(0xFFE8662C),
      Color(0xFF2A0E02),
      Color(0x4DE8662C),
    ),
    MenuTile.import => const MenuTileStyle(
      Color(0xFF7B4BDB),
      Color(0xFF4B2A99),
      Color(0xFFFFFFFF),
      Color(0x594B2A99),
    ),
    MenuTile.zakat => const MenuTileStyle(
      Color(0xFFD9483A),
      Color(0xFFF59A6B),
      Color(0xFF2E0A06),
      Color(0x4DD9483A),
    ),
  };

  /// Amber "upcoming" and red "overdue" bars on Today.
  static const upcomingBar = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFC15E), Color(0xFFF59E0B)],
  );
  static const onUpcomingBar = Color(0xFF2E1C00);
  static const overdueBar = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFB3261E), Color(0xFFE8604F)],
  );
  static const onOverdueBar = Color(0xFFFFFFFF);
}

enum MenuTile {
  budgets,
  loans,
  jewelry,
  insights,
  categories,
  planned,
  import,
  zakat,
}

class MenuTileStyle {
  const MenuTileStyle(this.from, this.to, this.on, this.shadow);

  final Color from;
  final Color to;
  final Color on;
  final Color shadow;

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [from, to],
  );
}
