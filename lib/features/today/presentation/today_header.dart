import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/today/domain/date_range.dart';
import 'package:pocket_flow/features/today/presentation/menu_sheet.dart';
import 'package:pocket_flow/features/today/presentation/range_sheet.dart';
import 'package:pocket_flow/features/today/presentation/today_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// The label on the date pill: `Today, 25 Nov`, `This week, 21–25 Nov` or a
/// plain `3–9 Nov` for a custom range.
String rangeLabel({
  required DateRange range,
  required DateTime now,
  required AppLocalizations l10n,
  required String locale,
  required bool bangla,
}) {
  final f = DateFormat('d MMM', locale);
  String short() {
    if (range.isSingleDay) return f.format(range.start);
    final sameMonth =
        range.start.year == range.end.year &&
        range.start.month == range.end.month;
    return sameMonth
        ? '${range.start.day}–${f.format(range.end)}'
        : '${f.format(range.start)} – ${f.format(range.end)}';
  }

  final preset = presetOf(range, now);
  final name = switch (preset) {
    RangePreset.today => l10n.rangeToday,
    RangePreset.yesterday => l10n.rangeYesterday,
    RangePreset.thisWeek => l10n.rangeThisWeek,
    RangePreset.thisMonth => l10n.rangeThisMonth,
    null => null,
  };
  final text = name == null ? short() : '$name, ${short()}';
  return bangla ? toBanglaDigits(text) : text;
}

/// Date pill, notifications bell (with unread badge) and the menu arrow.
class TodayHeader extends ConsumerWidget {
  const TodayHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final now = ref.watch(clockProvider).now();
    final range = ref.watch(selectedRangeProvider);
    final bangla = ref.watch(settingsProvider).languageCode == 'bn';
    final label = rangeLabel(
      range: range,
      now: now,
      l10n: l10n,
      locale: Localizations.localeOf(context).toString(),
      bangla: bangla,
    );
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: l10n.rangeAria(label),
            excludeSemantics: true,
            child: Pressable(
              radius: 24,
              onTap: () async {
                final picked = await showRangeSheet(
                  context,
                  current: range,
                  now: now,
                );
                if (picked != null) {
                  ref.read(selectedRangeProvider.notifier).select(picked);
                }
              },
              child: Container(
                height: 48,
                padding: const EdgeInsetsDirectional.only(start: 14, end: 12),
                decoration: BoxDecoration(
                  color: c.paper,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: c.line, width: 1.5),
                ),
                child: Row(
                  children: [
                    AppIconView(
                      AppIcon.calendar,
                      size: AppIconSize.control,
                      color: c.text,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.section.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    AppIconView(
                      AppIcon.chevronDown,
                      size: AppIconSize.tile,
                      color: c.text,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpace.s8),
        _RoundButton(
          icon: AppIcon.bell,
          label: l10n.notificationsLabel,
          showDot: true,
          onTap: () => ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.comingSoon))),
        ),
        const SizedBox(width: AppSpace.s8),
        _RoundButton(
          icon: AppIcon.chevronDown,
          label: l10n.openMenu,
          onTap: () => showMenuSheet(context),
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showDot = false,
  });

  final AppIcon icon;
  final String label;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        circle: true,
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
          child: Stack(
            children: [
              Center(
                child: AppIconView(
                  icon,
                  size: AppIconSize.control,
                  color: c.text,
                ),
              ),
              if (showDot)
                PositionedDirectional(
                  top: 11,
                  end: 13,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: c.expense,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.card, width: 1.5),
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
