import 'package:pocket_flow/core/clock.dart';

/// A span of whole calendar days, both ends inclusive.
final class DateRange {
  DateRange(DateTime start, DateTime end)
    : start = start.startOfDay,
      end = end.startOfDay {
    if (this.end.isBefore(this.start)) {
      throw ArgumentError('end is before start');
    }
  }

  DateRange.day(DateTime day) : this(day, day);

  final DateTime start;
  final DateTime end;

  bool get isSingleDay => start == end;

  /// The instant just after the last day: use as an exclusive upper bound.
  DateTime get endExclusive => DateTime(end.year, end.month, end.day + 1);

  bool containsDay(DateTime day) {
    final d = day.startOfDay;
    return !d.isBefore(start) && !d.isAfter(end);
  }

  bool isToday(DateTime now) => isSingleDay && start == now.startOfDay;

  /// Every day from [end] back to [start], newest first.
  List<DateTime> get daysNewestFirst {
    final days = <DateTime>[];
    for (
      var d = end;
      !d.isBefore(start);
      d = DateTime(d.year, d.month, d.day - 1)
    ) {
      days.add(d);
    }
    return days;
  }

  @override
  bool operator ==(Object other) =>
      other is DateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'DateRange($start..$end)';
}

enum RangePreset { today, yesterday, thisWeek, thisMonth }

/// The ranges offered as one-tap presets. The week starts on Saturday, as in
/// Bangladesh, and runs to today.
DateRange presetRange(RangePreset preset, DateTime now) {
  final today = now.startOfDay;
  switch (preset) {
    case RangePreset.today:
      return DateRange.day(today);
    case RangePreset.yesterday:
      return DateRange.day(DateTime(today.year, today.month, today.day - 1));
    case RangePreset.thisWeek:
      // DateTime.saturday == 6; days since the most recent Saturday.
      final back = (today.weekday - DateTime.saturday + 7) % 7;
      return DateRange(
        DateTime(today.year, today.month, today.day - back),
        today,
      );
    case RangePreset.thisMonth:
      return DateRange(DateTime(today.year, today.month, 1), today);
  }
}

/// The preset that equals [range], or null for a custom range.
RangePreset? presetOf(DateRange range, DateTime now) {
  for (final p in RangePreset.values) {
    if (presetRange(p, now) == range) return p;
  }
  return null;
}

/// The cells of a month calendar whose weeks start on Saturday: null for the
/// blanks before the 1st and after the last day, so the list always fills
/// whole weeks.
List<DateTime?> monthGrid(DateTime month) {
  final first = DateTime(month.year, month.month, 1);
  final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
  final lead = (first.weekday - DateTime.saturday + 7) % 7;
  final cells = <DateTime?>[
    for (var i = 0; i < lead; i++) null,
    for (var d = 1; d <= daysInMonth; d++) DateTime(month.year, month.month, d),
  ];
  while (cells.length % 7 != 0) {
    cells.add(null);
  }
  return cells;
}

/// The two taps of the range picker: first the start, then the end. A tap
/// before the start swaps them; a tap after a finished pick starts over.
final class RangePick {
  factory RangePick.from(DateRange r) => RangePick(r.start, r.end);

  const RangePick(this.start, [this.end]);

  final DateTime start;

  /// Null while only the first day is chosen.
  final DateTime? end;

  bool get isComplete => end != null;

  RangePick tap(DateTime day) {
    final d = day.startOfDay;
    if (end != null) return RangePick(d);
    if (d.isBefore(start)) return RangePick(d, start);
    return RangePick(start, d);
  }

  DateRange toRange() => DateRange(start, end ?? start);
}
