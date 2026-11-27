import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/today/domain/date_range.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Opens the date picker sheet: four presets, or tap a first and last day on
/// the calendar. Returns the chosen range, or null if dismissed.
Future<DateRange?> showRangeSheet(
  BuildContext context, {
  required DateRange current,
  required DateTime now,
}) {
  return showAppSheet<DateRange>(
    context: context,
    builder: (_) => RangeSheet(current: current, now: now),
  );
}

class RangeSheet extends StatefulWidget {
  const RangeSheet({super.key, required this.current, required this.now});

  final DateRange current;
  final DateTime now;

  @override
  State<RangeSheet> createState() => _RangeSheetState();
}

class _RangeSheetState extends State<RangeSheet> {
  late RangePick _pick = RangePick.from(widget.current);
  late DateTime _month = DateTime(
    widget.current.end.year,
    widget.current.end.month,
  );

  bool get _canGoNext {
    final today = widget.now;
    return _month.year < today.year ||
        (_month.year == today.year && _month.month < today.month);
  }

  String _short(DateFormat f, DateRange r) {
    if (r.isSingleDay) return f.format(r.start);
    final same = r.start.month == r.end.month && r.start.year == r.end.year;
    return same
        ? '${r.start.day}–${f.format(r.end)}'
        : '${f.format(r.start)} – ${f.format(r.end)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final bangla = locale.startsWith('bn');
    String digits(String s) => bangla ? toBanglaDigits(s) : s;
    final today = widget.now.startOfDay;
    final picked = _pick.toRange();
    // Always six week rows, so a short month does not shrink the sheet when
    // you page between months.
    final cells = <DateTime?>[
      ...monthGrid(_month),
      ...List<DateTime?>.filled(42 - monthGrid(_month).length, null),
    ];
    final presets = [
      (RangePreset.today, l10n.rangeToday),
      (RangePreset.yesterday, l10n.rangeYesterday),
      (RangePreset.thisWeek, l10n.rangeThisWeek),
      (RangePreset.thisMonth, l10n.rangeThisMonth),
    ];
    // Saturday-first weekday labels: 21 Nov 2026 is a Saturday.
    final weekdays = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale).format(DateTime(2026, 11, 21 + i)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.s20,
        AppSpace.s4,
        AppSpace.s20,
        AppSpace.s20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.rangeSheetTitle,
            style: context.type.title.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpace.s16),
          Row(
            children: [
              _MonthArrow(
                icon: AppIcon.back,
                label: l10n.prevMonth,
                onTap: () => setState(
                  () => _month = DateTime(_month.year, _month.month - 1),
                ),
              ),
              Expanded(
                child: Text(
                  digits(DateFormat.yMMMM(locale).format(_month)),
                  textAlign: TextAlign.center,
                  style: context.type.section.copyWith(fontSize: 15),
                ),
              ),
              _MonthArrow(
                icon: AppIcon.chevronRight,
                label: l10n.nextMonth,
                onTap: _canGoNext
                    ? () => setState(
                        () => _month = DateTime(_month.year, _month.month + 1),
                      )
                    : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s8),
          Row(
            children: [
              for (final w in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      locale.startsWith('en') ? w.substring(0, 2) : w,
                      style: context.type.label.copyWith(fontSize: 13),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.s4),
          for (var r = 0; r < cells.length ~/ 7; r++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: _DayCell(
                      day: cells[r * 7 + i],
                      today: today,
                      pick: _pick,
                      digits: digits,
                      notYet: l10n.rangeNotYet,
                      onTap: (d) => setState(() => _pick = _pick.tap(d)),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: AppSpace.s12),
          Text(
            _pick.isComplete ? l10n.rangePickStart : l10n.rangePickEnd,
            style: context.type.meta.copyWith(fontSize: 13),
          ),
          const SizedBox(height: AppSpace.s12),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final (p, label) in presets) ...[
                  _PresetChip(
                    label: label,
                    selected: presetRange(p, widget.now) == picked,
                    onTap: () =>
                        Navigator.of(context).pop(presetRange(p, widget.now)),
                  ),
                  const SizedBox(width: AppSpace.s8),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpace.s12),
          Semantics(
            button: true,
            label: l10n.rangeApply(
              digits(_short(DateFormat('d MMM', locale), picked)),
            ),
            excludeSemantics: true,
            child: Pressable(
              radius: 26,
              onTap: () => Navigator.of(context).pop(picked),
              child: Container(
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.primary,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Text(
                  l10n.rangeApply(
                    digits(_short(DateFormat('d MMM', locale), picked)),
                  ),
                  style: context.type.section.copyWith(
                    fontSize: 15,
                    color: c.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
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
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 22,
        effectColor: selected ? c.paper : null,
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected ? c.text : c.paper,
            borderRadius: BorderRadius.circular(22),
            border: selected ? null : Border.all(color: c.line, width: 1.5),
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: context.type.section.copyWith(
                fontSize: 15,
                color: selected ? c.paper : c.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthArrow extends StatelessWidget {
  const _MonthArrow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AppIcon icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        circle: true,
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: AppIconView(
              icon,
              size: AppIconSize.control,
              color: onTap == null ? c.edge : c.text,
              strokeWidth: 2.4,
            ),
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.today,
    required this.pick,
    required this.digits,
    required this.notYet,
    required this.onTap,
  });

  final DateTime? day;
  final DateTime today;
  final RangePick pick;
  final String Function(String) digits;
  final String Function(String) notYet;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final d = day;
    if (d == null) return const SizedBox(height: 44);
    final c = context.colors;
    final future = d.isAfter(today);
    final end = pick.end ?? pick.start;
    final isEdge = d == pick.start || d == end;
    final inBand =
        pick.end != null &&
        pick.start != pick.end &&
        !d.isBefore(pick.start) &&
        !d.isAfter(pick.end!);
    final bandRadius = !inBand
        ? BorderRadius.zero
        : BorderRadius.horizontal(
            left: Radius.circular(d == pick.start ? 20 : 0),
            right: Radius.circular(d == pick.end ? 20 : 0),
          );
    return Semantics(
      button: true,
      enabled: !future,
      selected: isEdge,
      label: future ? notYet('${d.day}') : '${d.day}',
      excludeSemantics: true,
      child: Opacity(
        opacity: future ? 0.35 : 1,
        child: Pressable(
          radius: 20,
          onTap: future ? null : () => onTap(d),
          child: Container(
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: inBand ? c.accentSoft : null,
              borderRadius: bandRadius,
            ),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isEdge ? c.primary : null,
                shape: BoxShape.circle,
                border: d == today && !isEdge
                    ? Border.all(color: c.primary, width: 1.5)
                    : null,
              ),
              child: Text(
                digits('${d.day}'),
                style: context.type.section.copyWith(
                  fontSize: 15,
                  fontWeight: isEdge ? FontWeight.w800 : FontWeight.w600,
                  color: isEdge ? c.onPrimary : c.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
