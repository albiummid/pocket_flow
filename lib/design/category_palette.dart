import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';

/// Colours for one category: [tone] fills a classic tile, [onTone] is the icon
/// on it, and the light/dark foregrounds are the icon and label colours on a
/// tinted (simple) tile, checked for 4.5:1 on the matching ground.
final class CategoryTone {
  const CategoryTone(this.tone, this.onTone, this.fgLight, this.fgDark);

  final Color tone;
  final Color onTone;
  final Color fgLight;
  final Color fgDark;

  Color fg(Brightness b) => b == Brightness.dark ? fgDark : fgLight;
}

CategoryTone categoryTone(String key) => switch (key) {
  'mint' => const CategoryTone(
    Color(0xFF2BD4A0),
    Color(0xFF062A1F),
    Color(0xFF0A6E4D),
    Color(0xFF3EE0AE),
  ),
  'coral' => const CategoryTone(
    Color(0xFFF26B5B),
    Color(0xFF2E0A06),
    Color(0xFFA8371F),
    Color(0xFFFF9A8B),
  ),
  'blue' => const CategoryTone(
    Color(0xFF3BA4F5),
    Color(0xFF04213A),
    Color(0xFF175FA8),
    Color(0xFF7DB3F0),
  ),
  'violet' => const CategoryTone(
    Color(0xFF7C3AED),
    Color(0xFFFFFFFF),
    Color(0xFF6D3FC0),
    Color(0xFFB39AF2),
  ),
  'pink' => const CategoryTone(
    Color(0xFFEE5DA8),
    Color(0xFF2E0618),
    Color(0xFFC42A73),
    Color(0xFFFF8FC0),
  ),
  'amber' => const CategoryTone(
    Color(0xFFF5A524),
    Color(0xFF2E1C00),
    Color(0xFF8A5A00),
    Color(0xFFF2B84B),
  ),
  'rose' => const CategoryTone(
    Color(0xFFFF8FA3),
    Color(0xFF330A14),
    Color(0xFFB0304A),
    Color(0xFFFFA3B3),
  ),
  'green' => const CategoryTone(
    Color(0xFF22B07D),
    Color(0xFF04241A),
    Color(0xFF0E7F5B),
    Color(0xFF6BD49A),
  ),
  'lilac' => const CategoryTone(
    Color(0xFFC084FC),
    Color(0xFF22073A),
    Color(0xFF7A3FC0),
    Color(0xFFD2A8FF),
  ),
  'sand' => const CategoryTone(
    Color(0xFFE9C46A),
    Color(0xFF2B2105),
    Color(0xFF7A5C10),
    Color(0xFFE9C46A),
  ),
  _ => const CategoryTone(
    Color(0xFF5B4FE6),
    Color(0xFFFFFFFF),
    Color(0xFF4338CA),
    Color(0xFFA29CFF),
  ),
};

/// Category icon keys are stored in the database; this maps them to icons.
/// Swap for the design's own SVG set when it is exported.
IconData categoryIcon(String key) => switch (key) {
  'cart' => Icons.shopping_cart_outlined,
  'restaurant' => Icons.restaurant_outlined,
  'bus' => Icons.directions_bus_outlined,
  'bolt' => Icons.bolt_outlined,
  'home' => Icons.home_outlined,
  'bag' => Icons.shopping_bag_outlined,
  'family' => Icons.people_outline,
  'heart' => Icons.favorite_border,
  'school' => Icons.school_outlined,
  'gift' => Icons.card_giftcard_outlined,
  'moon' => Icons.nightlight_outlined,
  'wallet' => Icons.account_balance_wallet_outlined,
  _ => Icons.category_outlined,
};

/// The same keys as [categoryIcon], drawn with the design's own icon set.
AppIcon categoryAppIcon(String key) => switch (key) {
  'cart' => AppIcon.cart,
  'restaurant' => AppIcon.restaurant,
  'bus' => AppIcon.bus,
  'bolt' => AppIcon.bolt,
  'home' => AppIcon.home,
  'bag' => AppIcon.bag,
  'family' => AppIcon.family,
  'heart' => AppIcon.heart,
  'school' => AppIcon.school,
  'gift' => AppIcon.gift,
  'moon' => AppIcon.zakat,
  'wallet' => AppIcon.wallet,
  _ => AppIcon.grid,
};
