enum PlanTone { blue, violet, green, gold, orange, red }

enum PlanTagKind { overdue, bill, list, goal }

enum PlanIconKind { phone, bolt, cart, jar, flame }

enum PlanMetaKind { alarm, repeat }

final class PlanItem {
  const PlanItem({
    required this.id,
    required this.title,
    this.countLabel = '',
    required this.tagKind,
    required this.tone,
    this.tagTone,
    required this.metaText,
    required this.metaKind,
    required this.amountMinor,
    required this.iconKind,
    this.overdue = false,
    this.done = false,
    this.upcomingWhen,
    this.dayOffset = 0,
  });

  final String id;
  final String title;
  final String countLabel;
  final PlanTagKind tagKind;
  final PlanTone tone;
  final PlanTone? tagTone;
  final String metaText;
  final PlanMetaKind metaKind;
  final int amountMinor;
  final PlanIconKind iconKind;
  final bool overdue;
  final bool done;
  final String? upcomingWhen;
  final int dayOffset;

  PlanItem copyWith({bool? done}) => PlanItem(
    id: id,
    title: title,
    countLabel: countLabel,
    tagKind: tagKind,
    tone: tone,
    tagTone: tagTone,
    metaText: metaText,
    metaKind: metaKind,
    amountMinor: amountMinor,
    iconKind: iconKind,
    overdue: overdue,
    done: done ?? this.done,
    upcomingWhen: upcomingWhen,
    dayOffset: dayOffset,
  );
}
