import 'package:material_ui/material_ui.dart';

/// Every colour the app uses. Widgets read these from the theme; a colour
/// literal anywhere outside `lib/design/` fails `tool/check_architecture.dart`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.paper,
    required this.card,
    required this.soft,
    required this.raised,
    required this.well,
    required this.line,
    required this.edge,
    required this.text,
    required this.text2,
    required this.primary,
    required this.onPrimary,
    required this.primaryText,
    required this.accentSoft,
    required this.accentText,
    required this.ink,
    required this.onInk,
    required this.expense,
    required this.income,
    required this.incomeText,
    required this.upcoming,
    required this.transfer,
    required this.onIncome,
    required this.onExpense,
    required this.onTransfer,
    required this.navCapsule,
    required this.navActivePill,
    required this.navActiveLabel,
    required this.navIdle,
    required this.scrim,
    required this.glow,
    required this.dayPillTop,
    required this.dayPillBottom,
    required this.dayPillSelectedBottom,
    required this.dayPillHandle,
    required this.brightness,
  });

  final Brightness brightness;

  /// Screen ground (paper / background).
  final Color paper;
  final Color card;

  /// Soft tint (e.g. calendar range band).
  final Color soft;
  final Color raised;

  /// Chips, check circles, quiet fills.
  final Color well;
  final Color line;

  /// Outlines of outlined chips and buttons.
  final Color edge;
  final Color text;
  final Color text2;

  /// Accent fills (buttons, selected day). Text on it is [onPrimary].
  final Color primary;
  final Color onPrimary;

  /// Accent used for text and icons on [paper] (meets 4.5:1).
  final Color primaryText;
  final Color accentSoft;
  final Color accentText;

  /// High-contrast neutral surface (ledger dot, hero/selected chips).
  final Color ink;
  final Color onInk;

  final Color expense;
  final Color income;
  final Color incomeText;
  final Color upcoming;

  /// Transfer accent and the text colour on income, expense and transfer fills.
  final Color transfer;
  final Color onIncome;
  final Color onExpense;
  final Color onTransfer;
  final Color navCapsule;
  final Color navActivePill;
  final Color navActiveLabel;
  final Color navIdle;
  final Color scrim;
  final Color glow;

  /// Two-tone day picker pills on Plan.
  final Color dayPillTop;
  final Color dayPillBottom;
  final Color dayPillSelectedBottom;
  final Color dayPillHandle;

  /// Convenience aliases matching the design reference names.
  Color get background => paper;
  Color get red => expense;
  Color get mint => income;
  Color get mintText => incomeText;
  Color get onMint => onIncome;

  static const light = AppColors(
    brightness: Brightness.light,
    paper: Color(0xFFFAF6F7),
    card: Color(0xFFF2EBEE),
    soft: Color(0xFFE7E4F8),
    raised: Color(0xFFE9E0E5),
    well: Color(0xFFEBE0E5),
    line: Color(0xFFE9E1E6),
    edge: Color(0xFFDCCFD6),
    text: Color(0xFF1B1B2F),
    text2: Color(0xFF5B5B73),
    primary: Color(0xFFC9385A),
    onPrimary: Color(0xFFFFFFFF),
    primaryText: Color(0xFFB02A4B),
    accentSoft: Color(0xFFF3D6DE),
    accentText: Color(0xFFA02848),
    ink: Color(0xFF1B1B2F),
    onInk: Color(0xFFFFFDF8),
    expense: Color(0xFFB3261E),
    income: Color(0xFF2BD4A0),
    incomeText: Color(0xFF047857),
    upcoming: Color(0xFFF5A524),
    transfer: Color(0xFF4338CA),
    onIncome: Color(0xFF062A1F),
    onExpense: Color(0xFFFFFFFF),
    onTransfer: Color(0xFFFFFFFF),
    navCapsule: Color(0xFF1B1B2F),
    navActivePill: Color(0xFF3A1621),
    navActiveLabel: Color(0xFFF48BA7),
    navIdle: Color(0xFFC9C7D6),
    scrim: Color(0x661B1B2F),
    glow: Color(0x59C9385A),
    dayPillTop: Color(0xFFEEE5E9),
    dayPillBottom: Color(0xFFE6DBE1),
    dayPillSelectedBottom: Color(0xFF9C2342),
    dayPillHandle: Color(0x8CFFFFFF),
  );

  static const dark = AppColors(
    brightness: Brightness.dark,
    paper: Color(0xFF0A0A0C),
    card: Color(0xFF151518),
    soft: Color(0xFF1F1F24),
    raised: Color(0xFF1C1C20),
    well: Color(0xFF26262B),
    line: Color(0xFF26262B),
    edge: Color(0xFF2E2E33),
    text: Color(0xFFF4F1F2),
    text2: Color(0xFFA9A6AD),
    primary: Color(0xFFC9385A),
    onPrimary: Color(0xFFFFFFFF),
    primaryText: Color(0xFFF48BA7),
    accentSoft: Color(0xFF3A1621),
    accentText: Color(0xFFF48BA7),
    ink: Color(0xFF1F1F24),
    onInk: Color(0xFFF4F1F2),
    expense: Color(0xFFFF7A70),
    income: Color(0xFF3EE0AE),
    incomeText: Color(0xFF3EE0AE),
    upcoming: Color(0xFFFFB547),
    transfer: Color(0xFF7DB3F0),
    onIncome: Color(0xFF062A1F),
    onExpense: Color(0xFF2A0705),
    onTransfer: Color(0xFF0A0A0C),
    navCapsule: Color(0xFF17171A),
    navActivePill: Color(0xFF3A1621),
    navActiveLabel: Color(0xFFF48BA7),
    navIdle: Color(0xFFA9A6AD),
    scrim: Color(0x8C000000),
    glow: Color(0x66C9385A),
    dayPillTop: Color(0xFF18181B),
    dayPillBottom: Color(0xFF222226),
    dayPillSelectedBottom: Color(0xFF9C2342),
    dayPillHandle: Color(0x8CFFFFFF),
  );

  /// Dark with a true-black ground for AMOLED screens.
  static final darkPureBlack = dark.copyWith(
    paper: const Color(0xFF000000),
    card: const Color(0xFF101012),
    soft: const Color(0xFF17171A),
    raised: const Color(0xFF17171A),
    well: const Color(0xFF1E1E22),
    line: const Color(0xFF1E1E22),
    ink: const Color(0xFF17171A),
    dayPillTop: const Color(0xFF101012),
    dayPillBottom: const Color(0xFF17171A),
  );

  /// Re-derives the accent-dependent colours for a user-chosen [accent]
  /// while keeping text contrast at 4.5:1 or better.
  AppColors withAccent(Color accent) {
    final isDark = brightness == Brightness.dark;
    final onAccent = _contrast(const Color(0xFFFFFFFF), accent) >= 4.5
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF1B1B2F);
    final softAccent = Color.alphaBlend(accent.withValues(alpha: 0.16), paper);
    final activePill = Color.alphaBlend(
      accent.withValues(alpha: 0.24),
      navCapsule,
    );
    final activeLabel = _readable(accent, activePill, lighten: true);
    final selectedDayBottom = _readable(
      Color.lerp(accent, const Color(0xFF000000), 0.22)!,
      onAccent,
      lighten: onAccent != const Color(0xFFFFFFFF),
    );
    return copyWith(
      primary: accent,
      onPrimary: onAccent,
      primaryText: _readable(accent, paper, lighten: isDark),
      accentSoft: softAccent,
      accentText: _readable(accent, softAccent, lighten: isDark),
      navActivePill: activePill,
      navActiveLabel: activeLabel,
      dayPillSelectedBottom: selectedDayBottom,
      glow: accent.withValues(alpha: isDark ? 0.4 : 0.35),
    );
  }

  @override
  AppColors copyWith({
    Color? paper,
    Color? card,
    Color? soft,
    Color? raised,
    Color? well,
    Color? line,
    Color? edge,
    Color? text,
    Color? text2,
    Color? primary,
    Color? onPrimary,
    Color? primaryText,
    Color? accentSoft,
    Color? accentText,
    Color? ink,
    Color? onInk,
    Color? expense,
    Color? income,
    Color? incomeText,
    Color? upcoming,
    Color? transfer,
    Color? onIncome,
    Color? onExpense,
    Color? onTransfer,
    Color? navCapsule,
    Color? navActivePill,
    Color? navActiveLabel,
    Color? navIdle,
    Color? scrim,
    Color? glow,
    Color? dayPillTop,
    Color? dayPillBottom,
    Color? dayPillSelectedBottom,
    Color? dayPillHandle,
  }) {
    return AppColors(
      brightness: brightness,
      paper: paper ?? this.paper,
      card: card ?? this.card,
      soft: soft ?? this.soft,
      raised: raised ?? this.raised,
      well: well ?? this.well,
      line: line ?? this.line,
      edge: edge ?? this.edge,
      text: text ?? this.text,
      text2: text2 ?? this.text2,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryText: primaryText ?? this.primaryText,
      accentSoft: accentSoft ?? this.accentSoft,
      accentText: accentText ?? this.accentText,
      ink: ink ?? this.ink,
      onInk: onInk ?? this.onInk,
      expense: expense ?? this.expense,
      income: income ?? this.income,
      incomeText: incomeText ?? this.incomeText,
      upcoming: upcoming ?? this.upcoming,
      transfer: transfer ?? this.transfer,
      onIncome: onIncome ?? this.onIncome,
      onExpense: onExpense ?? this.onExpense,
      onTransfer: onTransfer ?? this.onTransfer,
      navCapsule: navCapsule ?? this.navCapsule,
      navActivePill: navActivePill ?? this.navActivePill,
      navActiveLabel: navActiveLabel ?? this.navActiveLabel,
      navIdle: navIdle ?? this.navIdle,
      scrim: scrim ?? this.scrim,
      glow: glow ?? this.glow,
      dayPillTop: dayPillTop ?? this.dayPillTop,
      dayPillBottom: dayPillBottom ?? this.dayPillBottom,
      dayPillSelectedBottom:
          dayPillSelectedBottom ?? this.dayPillSelectedBottom,
      dayPillHandle: dayPillHandle ?? this.dayPillHandle,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      paper: l(paper, other.paper),
      card: l(card, other.card),
      soft: l(soft, other.soft),
      raised: l(raised, other.raised),
      well: l(well, other.well),
      line: l(line, other.line),
      edge: l(edge, other.edge),
      text: l(text, other.text),
      text2: l(text2, other.text2),
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      primaryText: l(primaryText, other.primaryText),
      accentSoft: l(accentSoft, other.accentSoft),
      accentText: l(accentText, other.accentText),
      ink: l(ink, other.ink),
      onInk: l(onInk, other.onInk),
      expense: l(expense, other.expense),
      income: l(income, other.income),
      incomeText: l(incomeText, other.incomeText),
      upcoming: l(upcoming, other.upcoming),
      transfer: l(transfer, other.transfer),
      onIncome: l(onIncome, other.onIncome),
      onExpense: l(onExpense, other.onExpense),
      onTransfer: l(onTransfer, other.onTransfer),
      navCapsule: l(navCapsule, other.navCapsule),
      navActivePill: l(navActivePill, other.navActivePill),
      navActiveLabel: l(navActiveLabel, other.navActiveLabel),
      navIdle: l(navIdle, other.navIdle),
      scrim: l(scrim, other.scrim),
      glow: l(glow, other.glow),
      dayPillTop: l(dayPillTop, other.dayPillTop),
      dayPillBottom: l(dayPillBottom, other.dayPillBottom),
      dayPillSelectedBottom: l(
        dayPillSelectedBottom,
        other.dayPillSelectedBottom,
      ),
      dayPillHandle: l(dayPillHandle, other.dayPillHandle),
    );
  }
}

typedef AppTokens = AppColors;
typedef ColorSchemeExt = AppColors;

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Nudges [accent] toward black (or white) until it reads on [background].
Color _readable(Color accent, Color background, {required bool lighten}) {
  var c = accent;
  final target = lighten ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  for (var i = 0; i < 12 && _contrast(c, background) < 4.5; i++) {
    c = Color.lerp(c, target, 0.12)!;
  }
  return c;
}

/// Radii (logical pixels).
abstract final class AppRadius {
  static const tile = 9.0;
  static const chip = 12.0;
  static const card = 18.0;
  static const sheet = 28.0;
  static const dayPill = 14.0;
  static const capsule = 32.0;
}

abstract final class AppSpace {
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
}

/// Icon sizes: one scale across the app.
abstract final class AppIconSize {
  static const nav = 24.0;
  static const control = 20.0;
  static const tile = 18.0;
}

/// Minimum interactive size. Draw smaller visuals inside a box this big.
const double kMinTapTarget = 44;

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

/// Curated accent swatches from `Customize.dc.html` (4 primary + 18 extra).
abstract final class AppAccentPalette {
  static const main = <(String, Color)>[
    ('Crimson', Color(0xFFC9385A)),
    ('Indigo', Color(0xFF4338CA)),
    ('Teal', Color(0xFF0F766E)),
    ('Amber', Color(0xFFB45309)),
  ];

  static const more = <(String, Color)>[
    ('Brick', Color(0xFFB3261E)),
    ('Rose', Color(0xFFD6456F)),
    ('Orange', Color(0xFFD9631E)),
    ('Gold', Color(0xFFB8860B)),
    ('Olive', Color(0xFF6B8E23)),
    ('Green', Color(0xFF2E9E5B)),
    ('Jade', Color(0xFF0F9D84)),
    ('Cyan', Color(0xFF1294B8)),
    ('Blue', Color(0xFF1E6FD0)),
    ('Royal', Color(0xFF3B5BDB)),
    ('Purple', Color(0xFF7C3AED)),
    ('Orchid', Color(0xFFA24FD8)),
    ('Magenta', Color(0xFFC2417F)),
    ('Cocoa', Color(0xFF8B5E3C)),
    ('Slate', Color(0xFF5B6B82)),
    ('Wine', Color(0xFF9C2F4E)),
    ('Moss', Color(0xFF55795A)),
    ('Lilac', Color(0xFF7D6AA8)),
  ];
}
