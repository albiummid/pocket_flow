import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/update/domain/update_decision.dart';
import 'package:pocket_flow/features/update/presentation/update_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// All settings hub screen (`/settings`), matching `Settings.dc.html`.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final s = ref.watch(currentSettingsProvider);
    final base = ref.watch(baseCurrencyProvider);
    final version =
        ref.watch(installedAppVersionProvider).value ??
        ref.watch(currentAppVersionProvider);
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final expenseCount = categories
        .where((k) => k.kind == CategoryKind.expense)
        .length;
    final incomeCount = categories
        .where((k) => k.kind == CategoryKind.income)
        .length;

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    button: true,
                    label: l10n.backAction,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 12,
                      onTap: () => context.pop(),
                      child: Container(
                        width: kMinTapTarget,
                        height: kMinTapTarget,
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: AppIconView(
                            AppIcon.back,
                            size: AppIconSize.control,
                            color: c.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    l10n.settingsVersion(version.toString()),
                    style: context.type.label.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
                children: [
                  Text(
                    l10n.settingsTitle,
                    style: context.type.title.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _TopCard(
                          title: l10n.settingsCustomize,
                          subtitle: l10n.settingsCustomizeSub,
                          icon: AppIcon.sliders,
                          onTap: () => context.push('/customize'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _TopCard(
                          title: l10n.backupTitle,
                          subtitle: l10n.settingsBackupSub,
                          icon: AppIcon.backup,
                          onTap: () => context.push('/backup'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SectionLabel(l10n.settingsGroupLanguageMoney),
                  _SettingsRow(
                    icon: AppIcon.globe,
                    title: l10n.menuLanguage,
                    trailing: l10n.languageName,
                    onTap: () => ref
                        .read(settingsProvider.notifier)
                        .change(
                          (cur) => cur.copyWith(
                            languageCode: cur.languageCode == 'bn'
                                ? 'en'
                                : 'bn',
                          ),
                        ),
                  ),
                  _SettingsRow(
                    icon: AppIcon.calculator,
                    title: l10n.menuCurrency,
                    trailing: '${base.code} ${base.symbol}',
                    onTap: () => showCurrencyPickerSheet(context, ref),
                  ),
                  const SizedBox(height: 18),
                  _SectionLabel(l10n.settingsGroupPrivacy),
                  _SettingsSwitchRow(
                    icon: AppIcon.eyeOff,
                    title: l10n.settingsHideOnOpen,
                    subtitle: l10n.settingsHideOnOpenSub,
                    value: s.hideAmounts,
                    onChanged: (v) => ref
                        .read(settingsProvider.notifier)
                        .change((cur) => cur.copyWith(hideAmounts: v)),
                  ),
                  const SizedBox(height: 18),
                  _SectionLabel(l10n.settingsGroupAutomation),
                  _SettingsRow(
                    icon: AppIcon.phone,
                    title: l10n.settingsSmsInbox,
                    subtitle: l10n.settingsSmsInboxSub,
                    onTap: () => context.push('/sms-inbox'),
                  ),
                  const SizedBox(height: 18),
                  _SectionLabel(l10n.settingsGroupOrganize),
                  _SettingsRow(
                    icon: AppIcon.tag,
                    title: l10n.menuCategories,
                    subtitle: l10n.settingsCategoriesSub(
                      expenseCount,
                      incomeCount,
                    ),
                    onTap: () => context.push('/categories'),
                  ),
                  _SettingsRow(
                    icon: AppIcon.plannedCal,
                    title: l10n.plannedPaymentsTitle,
                    onTap: () => context.push('/planned'),
                  ),
                  const SizedBox(height: 18),
                  _SectionLabel(l10n.settingsGroupData),
                  _SettingsRow(
                    icon: AppIcon.arrowDown,
                    title: l10n.backupImportOther,
                    subtitle: l10n.backupImportOtherSub,
                    onTap: () => context.push('/import'),
                  ),
                  _SettingsRow(
                    icon: AppIcon.backup,
                    title: l10n.backupTitle,
                    subtitle: l10n.settingsBackupSub,
                    onTap: () => context.push('/backup'),
                  ),
                  _SettingsRow(
                    icon: AppIcon.arrowDown,
                    title: l10n.settingsCheckUpdates,
                    trailing: version.toString(),
                    onTap: () async {
                      final manifest = await ref
                          .read(releaseFetcherProvider)
                          .fetchLatestRelease();
                      final current = await ref.read(
                        installedAppVersionProvider.future,
                      );
                      if (!context.mounted) return;
                      if (manifest == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.updateUpToDate)),
                        );
                        return;
                      }
                      final decision = decideUpdate(
                        current: current,
                        manifest: manifest,
                      );
                      if (decision.state == UpdateState.upToDate) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.updateUpToDate)),
                        );
                        return;
                      }
                      await showUpdateSheet(
                        context,
                        manifest: manifest,
                        decision: decision,
                      );
                    },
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

class _TopCard extends StatelessWidget {
  const _TopCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final AppIcon icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: Pressable(
        radius: 16,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIconView(icon, size: 22, color: c.primaryText),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.section.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.label,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Text(
        text,
        style: context.type.meta.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final AppIcon icon;
  final String title;
  final String? subtitle;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: AppIconView(icon, size: 18, color: c.text)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.type.section.copyWith(fontSize: 15)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: context.type.label),
                ],
              ],
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: context.type.meta.copyWith(fontWeight: FontWeight.w700),
            ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            AppIconView(AppIcon.chevronRight, size: 16, color: c.text2),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: Pressable(radius: 8, onTap: onTap, child: row),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final AppIcon icon;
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
        radius: 8,
        onTap: () => onChanged(!value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: AppIconView(icon, size: 18, color: c.text),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.type.section.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: context.type.label),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 48,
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
