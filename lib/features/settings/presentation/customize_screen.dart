import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/category_palette.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/design/widgets/tinted_tile.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Appearance and layout customization screen (`/customize`), matching
/// `Customize.dc.html`.
class CustomizeScreen extends ConsumerWidget {
  const CustomizeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final s = ref.watch(currentSettingsProvider);
    final fmt = ref.watch(amountFormatProvider);
    final notifier = ref.read(settingsProvider.notifier);

    final themeLabel = switch (s.theme) {
      ThemePreference.auto => l10n.customizeThemeAuto,
      ThemePreference.light => l10n.customizeThemeLight,
      ThemePreference.dark => l10n.customizeThemeDark,
    };

    final activeAccent = s.accentArgb ?? c.primary.toARGB32();
    final previewTone = categoryTone('mint');

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 64,
              padding: const EdgeInsets.fromLTRB(8, 0, 20, 0),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: c.line)),
              ),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: l10n.backAction,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 12,
                      onTap: () => context.pop(),
                      child: SizedBox(
                        width: kMinTapTarget,
                        height: kMinTapTarget,
                        child: Center(
                          child: AppIconView(
                            AppIcon.back,
                            size: AppIconSize.nav,
                            color: c.primaryText,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.customizeTitle,
                      style: context.type.title.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 36),
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.line)),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: c.line),
                      ),
                      child: Row(
                        children: [
                          TintedTile(
                            icon: AppIcon.cart.data,
                            tone: previewTone.tone,
                            onTone: previewTone.onTone,
                            fg: previewTone.fg(c.brightness),
                            style: s.iconStyle == CategoryIconStyle.classic
                                ? IconStyle.classic
                                : IconStyle.simple,
                            size: 42,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.notepadDefaultTitle,
                                  style: context.type.section,
                                ),
                                Text(
                                  fmt.format(
                                    const Money(24835000, Currency.bdt),
                                  ),
                                  style: context.type.label.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            fmt.format(const Money(-124000, Currency.bdt)),
                            style: context.type.section,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Pressable(
                    radius: 0,
                    onTap: () => notifier.change(
                      (cur) => cur.copyWith(
                        theme: switch (cur.theme) {
                          ThemePreference.auto => ThemePreference.light,
                          ThemePreference.light => ThemePreference.dark,
                          ThemePreference.dark => ThemePreference.auto,
                        },
                      ),
                    ),
                    child: Container(
                      height: 64,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: c.line)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              l10n.customizeTheme,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.section,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            children: [
                              Text(
                                themeLabel,
                                style: context.type.body.copyWith(
                                  fontSize: 15,
                                  color: c.text2,
                                ),
                              ),
                              const SizedBox(width: 4),
                              AppIconView(
                                AppIcon.chevronRight,
                                size: 16,
                                color: c.text2,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  _CustomSwitchRow(
                    title: l10n.customizePureBlack,
                    subtitle: l10n.customizePureBlackSub,
                    value: s.pureBlack,
                    onChanged: (v) =>
                        notifier.change((cur) => cur.copyWith(pureBlack: v)),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.line)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.customizeIconStyle,
                          style: context.type.section,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _IconStyleButton(
                                label: l10n.customizeClassic,
                                classic: true,
                                selected:
                                    s.iconStyle == CategoryIconStyle.classic,
                                onTap: () => notifier.change(
                                  (cur) => cur.copyWith(
                                    iconStyle: CategoryIconStyle.classic,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _IconStyleButton(
                                label: l10n.customizeSimple,
                                classic: false,
                                selected:
                                    s.iconStyle == CategoryIconStyle.simple,
                                onTap: () => notifier.change(
                                  (cur) => cur.copyWith(
                                    iconStyle: CategoryIconStyle.simple,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.line)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.customizeAccentColor,
                          style: context.type.section,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final (name, color) in AppAccentPalette.main)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Semantics(
                                  button: true,
                                  label: name,
                                  selected: activeAccent == color.toARGB32(),
                                  excludeSemantics: true,
                                  child: GestureDetector(
                                    onTap: () => notifier.change(
                                      (cur) => cur.copyWith(
                                        accentArgb: color.toARGB32(),
                                      ),
                                    ),
                                    child: Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                        border: activeAccent == color.toARGB32()
                                            ? Border.all(
                                                color: c.text,
                                                width: 3,
                                              )
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.customizeMoreColors,
                          style: context.type.meta.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (final (name, color) in AppAccentPalette.more)
                              Semantics(
                                button: true,
                                label: name,
                                selected: activeAccent == color.toARGB32(),
                                excludeSemantics: true,
                                child: GestureDetector(
                                  onTap: () => notifier.change(
                                    (cur) => cur.copyWith(
                                      accentArgb: color.toARGB32(),
                                    ),
                                  ),
                                  child: Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                      border: activeAccent == color.toARGB32()
                                          ? Border.all(color: c.text, width: 3)
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _CustomSwitchRow(
                    title: l10n.customizeLedgerLines,
                    subtitle: l10n.customizeLedgerLinesSub,
                    value: s.ledgerLines,
                    onChanged: (v) =>
                        notifier.change((cur) => cur.copyWith(ledgerLines: v)),
                  ),
                  _CustomSwitchRow(
                    title: l10n.customizeShowPaisa,
                    subtitle: l10n.customizeShowPaisaSub,
                    value: s.minorDisplay == MinorDisplay.always,
                    onChanged: (v) => notifier.change(
                      (cur) => cur.copyWith(
                        minorDisplay: v
                            ? MinorDisplay.always
                            : MinorDisplay.whenNeeded,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.line)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            l10n.customizeNumberStyle,
                            style: context.type.section,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _SegmentButton(
                                label: '1,00,000',
                                selected: s.numberStyle == NumberStyle.lakh,
                                onTap: () => notifier.change(
                                  (cur) => cur.copyWith(
                                    numberStyle: NumberStyle.lakh,
                                  ),
                                ),
                              ),
                              _SegmentButton(
                                label: '100,000',
                                selected:
                                    s.numberStyle == NumberStyle.international,
                                onTap: () => notifier.change(
                                  (cur) => cur.copyWith(
                                    numberStyle: NumberStyle.international,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.customizeMoneyTabStyle,
                          style: context.type.section,
                        ),
                        Text(
                          l10n.customizeMoneyTabSub,
                          style: context.type.meta,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _MoneyStyleCard(
                                title: l10n.customizeClassic,
                                subtitle: l10n.customizeClassicSub,
                                selected:
                                    s.moneyTabStyle == MoneyTabStyle.classic,
                                onTap: () => notifier.change(
                                  (cur) => cur.copyWith(
                                    moneyTabStyle: MoneyTabStyle.classic,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MoneyStyleCard(
                                title: l10n.customizeModern,
                                subtitle: l10n.customizeModernSub,
                                selected:
                                    s.moneyTabStyle == MoneyTabStyle.modern,
                                onTap: () => notifier.change(
                                  (cur) => cur.copyWith(
                                    moneyTabStyle: MoneyTabStyle.modern,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (s.moneyTabStyle == MoneyTabStyle.modern) ...[
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  l10n.customizeModernLayout,
                                  style: context.type.section.copyWith(
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: c.card,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _SegmentButton(
                                      label: l10n.customizeLayoutBento,
                                      selected:
                                          s.modernLayout == ModernLayout.bento,
                                      onTap: () => notifier.change(
                                        (cur) => cur.copyWith(
                                          modernLayout: ModernLayout.bento,
                                        ),
                                      ),
                                    ),
                                    _SegmentButton(
                                      label: l10n.customizeLayoutStack,
                                      selected:
                                          s.modernLayout == ModernLayout.stack,
                                      onTap: () => notifier.change(
                                        (cur) => cur.copyWith(
                                          modernLayout: ModernLayout.stack,
                                        ),
                                      ),
                                    ),
                                    _SegmentButton(
                                      label: l10n.customizeLayoutMixed,
                                      selected:
                                          s.modernLayout == ModernLayout.mixed,
                                      onTap: () => notifier.change(
                                        (cur) => cur.copyWith(
                                          modernLayout: ModernLayout.mixed,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomSwitchRow extends StatelessWidget {
  const _CustomSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      toggled: value,
      label: title,
      excludeSemantics: true,
      child: Pressable(
        radius: 0,
        onTap: () => onChanged(!value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.type.section),
                    const SizedBox(height: 2),
                    Text(subtitle, style: context.type.meta),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 50,
                height: 30,
                padding: const EdgeInsets.all(3),
                alignment: value
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  color: value ? c.primary : c.line,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Container(
                  width: 24,
                  height: 24,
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

class _IconStyleButton extends StatelessWidget {
  const _IconStyleButton({
    required this.label,
    required this.classic,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool classic;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t1 = categoryTone('mint');
    final t2 = categoryTone('indigo');
    final t3 = categoryTone('pink');
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 14,
        onTap: onTap,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TintedTile(
                  icon: AppIcon.cart.data,
                  tone: t1.tone,
                  onTone: t1.onTone,
                  fg: t1.fg(c.brightness),
                  style: classic ? IconStyle.classic : IconStyle.simple,
                ),
                const SizedBox(width: 6),
                TintedTile(
                  icon: AppIcon.bolt.data,
                  tone: t2.tone,
                  onTone: t2.onTone,
                  fg: t2.fg(c.brightness),
                  style: classic ? IconStyle.classic : IconStyle.simple,
                ),
                const SizedBox(width: 6),
                TintedTile(
                  icon: AppIcon.heart.data,
                  tone: t3.tone,
                  onTone: t3.onTone,
                  fg: t3.fg(c.brightness),
                  style: classic ? IconStyle.classic : IconStyle.simple,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? c.accentSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                label.toUpperCase(),
                style: context.type.meta.copyWith(
                  color: selected ? c.text : c.text2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      radius: 9,
      onTap: onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? c.paper : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: context.type.meta.copyWith(
            fontSize: 12,
            color: selected ? c.text : c.text2,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _MoneyStyleCard extends StatelessWidget {
  const _MoneyStyleCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      excludeSemantics: true,
      child: Pressable(
        radius: 16,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.paper,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? c.primary : c.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.type.section.copyWith(fontSize: 14)),
              const SizedBox(height: 2),
              Text(subtitle, style: context.type.label),
            ],
          ),
        ),
      ),
    );
  }
}
