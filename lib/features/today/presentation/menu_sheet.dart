import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/gradients.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// The menu that drops from the top when the header arrow is tapped: eight
/// shortcut tiles, then dark mode, hide amounts, currency, language and
/// settings (the v2 "Menu sheet" artboard).
Future<void> showMenuSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppTopSheet<void>(
    context: context,
    barrierLabel: l10n.closeMenu,
    builder: (_) => const _MenuContent(),
  );
}

class _MenuContent extends ConsumerWidget {
  const _MenuContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final settings = ref.watch(currentSettingsProvider);
    final base = ref.watch(baseCurrencyProvider);
    final isDark = c.brightness == Brightness.dark;

    final tiles = [
      (
        MenuTile.plan,
        AppIcon.tabPlan,
        l10n.tabPlan,
        () {
          Navigator.of(context).pop();
          context.push('/plan');
        },
      ),
      (
        MenuTile.budgets,
        AppIcon.budgets,
        l10n.menuBudgets,
        () {
          Navigator.of(context).pop();
          context.push('/budgets');
        },
      ),
      (
        MenuTile.loans,
        AppIcon.loans,
        l10n.menuLoans,
        () {
          Navigator.of(context).pop();
          context.push('/loans');
        },
      ),
      (
        MenuTile.jewelry,
        AppIcon.gem,
        l10n.menuJewelry,
        () {
          Navigator.of(context).pop();
          context.push('/jewelry');
        },
      ),
      (
        MenuTile.insights,
        AppIcon.pie,
        l10n.menuInsights,
        () {
          Navigator.of(context).pop();
          context.push('/insights');
        },
      ),
      (
        MenuTile.categories,
        AppIcon.tag,
        l10n.menuCategories,
        () {
          Navigator.of(context).pop();
          context.push('/categories');
        },
      ),
      (
        MenuTile.planned,
        AppIcon.plannedCal,
        l10n.menuPlanned,
        () {
          Navigator.of(context).pop();
          context.push('/planned');
        },
      ),
      (
        MenuTile.import,
        AppIcon.arrowDown,
        l10n.menuImport,
        () {
          Navigator.of(context).pop();
          context.push('/import');
        },
      ),
      (
        MenuTile.zakat,
        AppIcon.moon,
        l10n.menuZakat,
        () {
          Navigator.of(context).pop();
          context.push('/zakat');
        },
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.menuTitle,
                  style: context.type.title.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: l10n.closeMenu,
                excludeSemantics: true,
                child: Pressable(
                  circle: true,
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.card,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: AppIconView(
                        AppIcon.chevronUp,
                        size: AppIconSize.control,
                        color: c.text,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            runSpacing: 12,
            children: [
              for (final (tile, icon, label, onTap) in tiles)
                LayoutBuilder(
                  builder: (context, _) => SizedBox(
                    width: (MediaQuery.sizeOf(context).width - 40) / 4,
                    child: _Tile(
                      style: AppGradients.menuTile(tile),
                      icon: icon,
                      label: label,
                      onTap: onTap,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                _SwitchRow(
                  label: l10n.menuDarkMode,
                  value: isDark,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .change(
                        (s) => s.copyWith(
                          theme: v
                              ? ThemePreference.dark
                              : ThemePreference.light,
                        ),
                      ),
                ),
                _SwitchRow(
                  label: l10n.menuCupertinoStyle,
                  value: settings.uiStyle == UiStyle.cupertino,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .change(
                        (s) => s.copyWith(
                          uiStyle: v ? UiStyle.cupertino : UiStyle.material,
                        ),
                      ),
                ),
                _SwitchRow(
                  label: l10n.menuHideAmounts,
                  value: settings.hideAmounts,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .change((s) => s.copyWith(hideAmounts: v)),
                ),
                _SwitchRow(
                  label: l10n.menuNavLabelSelectedOnly,
                  value: settings.navLabelSelectedOnly,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .change((s) => s.copyWith(navLabelSelectedOnly: v)),
                ),
                _SwitchRow(
                  label: l10n.menuClassicMoneyView,
                  value: settings.moneyTabStyle == MoneyTabStyle.classic,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .change(
                        (s) => s.copyWith(
                          moneyTabStyle: v
                              ? MoneyTabStyle.classic
                              : MoneyTabStyle.modern,
                        ),
                      ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: _InfoCell(
                          label: l10n.menuCurrency,
                          value: '${base.code} ${base.symbol}',
                          onTap: () => showCurrencyPickerSheet(context, ref),
                        ),
                      ),
                      const SizedBox(width: AppSpace.s8),
                      Expanded(
                        child: _InfoCell(
                          label: l10n.menuLanguage,
                          value: l10n.languageName,
                          onTap: () => ref
                              .read(settingsProvider.notifier)
                              .change(
                                (s) => s.copyWith(
                                  languageCode: s.languageCode == 'bn'
                                      ? 'en'
                                      : 'bn',
                                ),
                              ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.s8),
                      Expanded(
                        child: Semantics(
                          button: true,
                          label: l10n.menuAllSettings,
                          excludeSemantics: true,
                          child: Pressable(
                            radius: 14,
                            onTap: () {
                              Navigator.of(context).pop();
                              context.push('/settings');
                            },
                            child: Container(
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: c.paper,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      l10n.menuAllSettings,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.type.section.copyWith(
                                        fontSize: 14,
                                        color: c.primaryText,
                                      ),
                                    ),
                                  ),
                                  AppIconView(
                                    AppIcon.chevronRight,
                                    size: 16,
                                    color: c.primaryText,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.style,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final MenuTileStyle style;
  final AppIcon icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 20,
        effectColor: style.on,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: style.gradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: style.shadow,
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: AppIconView(
                    icon,
                    size: AppIconSize.nav,
                    color: style.on,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.type.label.copyWith(
                  color: context.colors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      toggled: value,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 12,
        onTap: () => onChanged(!value),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: context.type.section.copyWith(fontSize: 15),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 48,
                height: 28,
                padding: const EdgeInsets.all(3),
                alignment: value
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  color: value ? c.primary : c.line,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: c.onPrimary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCell extends StatelessWidget {
  const _InfoCell({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cell = Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: c.paper,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.type.tag),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.section.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
    if (onTap == null) return cell;
    return Semantics(
      button: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Pressable(radius: 14, onTap: onTap, child: cell),
    );
  }
}
