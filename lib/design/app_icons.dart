import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The app's icons, drawn from the Lucide set (the same family the original
/// Khata artboards drew from). Screens ask for an [AppIcon] by role, never for
/// a font glyph directly, so swapping the set (Material Symbols, say) is a
/// change to this one table. Sizes follow the design: 24 (nav, header),
/// 20 (chips, buttons), 18 (row tiles).
enum AppIcon {
  plus(LucideIcons.plus),
  back(LucideIcons.chevronLeft),
  close(LucideIcons.x),
  check(LucideIcons.check),
  chevronRight(LucideIcons.chevronRight),
  chevronDown(LucideIcons.chevronDown),
  chevronUp(LucideIcons.chevronUp),
  calculator(LucideIcons.calculator),
  calendar(LucideIcons.calendar),
  calendarGrid(LucideIcons.calendarDays),
  backup(LucideIcons.cloudUpload),
  menu(LucideIcons.alignLeft),
  edit(LucideIcons.pencil),
  help(LucideIcons.circleQuestionMark),
  settings(LucideIcons.settings),
  phone(LucideIcons.smartphone),
  bell(LucideIcons.bell),
  receipt(LucideIcons.receiptText),
  sliders(LucideIcons.slidersHorizontal),
  trash(LucideIcons.trash2),
  listAdd(LucideIcons.listPlus),
  cart(LucideIcons.shoppingCart),
  bank(LucideIcons.landmark),
  transfer(LucideIcons.repeat2),
  restaurant(LucideIcons.utensils),
  bus(LucideIcons.bus),
  bolt(LucideIcons.zap),
  home(LucideIcons.house),
  bag(LucideIcons.shoppingBag),
  family(LucideIcons.users),
  heart(LucideIcons.heart),
  school(LucideIcons.graduationCap),
  gift(LucideIcons.gift),
  zakat(LucideIcons.handCoins),
  wallet(LucideIcons.wallet),
  grid(LucideIcons.layoutGrid),
  eye(LucideIcons.eye),
  eyeOff(LucideIcons.eyeOff),
  clockHand(LucideIcons.alarmClock),
  alertCircle(LucideIcons.circleAlert),
  budgets(LucideIcons.piggyBank),
  loans(LucideIcons.banknote),
  gem(LucideIcons.gem),
  pie(LucideIcons.chartPie),
  tag(LucideIcons.tag),
  plannedCal(LucideIcons.calendarCheck),
  moon(LucideIcons.moon),
  tabHome(LucideIcons.house),
  tabToday(LucideIcons.calendar),
  tabPlan(LucideIcons.listChecks),
  swap(LucideIcons.arrowLeftRight),
  arrowDown(LucideIcons.arrowDown),
  arrowUp(LucideIcons.arrowUp),
  clock(LucideIcons.clock),
  search(LucideIcons.search),
  globe(LucideIcons.globe),
  creditCard(LucideIcons.creditCard),
  medal(LucideIcons.award),
  flame(LucideIcons.flame),
  repeat(LucideIcons.repeat),
  archive(LucideIcons.archive),
  unarchive(LucideIcons.archiveRestore);

  const AppIcon(this.data);

  final IconData data;
}

/// Draws an [AppIcon] in [color] (defaults to the ambient icon colour).
class AppIconView extends StatelessWidget {
  const AppIconView(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.semanticLabel,
  });

  final AppIcon icon;
  final double size;
  final Color? color;

  /// Label for icon-only controls; null marks the icon decorative.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon.data,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
