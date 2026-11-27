import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/features/today/domain/date_range.dart';

void main() {
  monthGridTests();
  rangePickTests();
  // Wednesday 25 November 2026, evening.
  final now = DateTime(2026, 11, 25, 20, 30);

  test('a range keeps whole days and both ends', () {
    final r = DateRange(DateTime(2026, 11, 21, 9), DateTime(2026, 11, 25, 23));
    expect(r.start, DateTime(2026, 11, 21));
    expect(r.end, DateTime(2026, 11, 25));
    expect(r.endExclusive, DateTime(2026, 11, 26));
    expect(r.isSingleDay, isFalse);
    expect(r.containsDay(DateTime(2026, 11, 25, 23, 59)), isTrue);
    expect(r.containsDay(DateTime(2026, 11, 26)), isFalse);
    expect(r.daysNewestFirst.length, 5);
    expect(r.daysNewestFirst.first, DateTime(2026, 11, 25));
  });

  test('end before start is rejected', () {
    expect(
      () => DateRange(DateTime(2026, 11, 25), DateTime(2026, 11, 24)),
      throwsArgumentError,
    );
  });

  test('presets match the design: 25 Nov 2026', () {
    expect(presetRange(RangePreset.today, now), DateRange.day(now));
    expect(
      presetRange(RangePreset.yesterday, now),
      DateRange.day(DateTime(2026, 11, 24)),
    );
    // The week starts on Saturday 21 November.
    expect(
      presetRange(RangePreset.thisWeek, now),
      DateRange(DateTime(2026, 11, 21), DateTime(2026, 11, 25)),
    );
    expect(
      presetRange(RangePreset.thisMonth, now),
      DateRange(DateTime(2026, 11, 1), DateTime(2026, 11, 25)),
    );
  });

  test('on a Saturday the week is just that day', () {
    final sat = DateTime(2026, 11, 28);
    expect(presetRange(RangePreset.thisWeek, sat), DateRange.day(sat));
  });

  test('presetOf finds the preset or null for a custom range', () {
    expect(presetOf(DateRange.day(now), now), RangePreset.today);
    expect(
      presetOf(DateRange(DateTime(2026, 11, 3), DateTime(2026, 11, 9)), now),
      isNull,
    );
  });

  test('isToday only for the single current day', () {
    expect(DateRange.day(now).isToday(now), isTrue);
    expect(DateRange.day(DateTime(2026, 11, 24)).isToday(now), isFalse);
    expect(
      DateRange(DateTime(2026, 11, 24), DateTime(2026, 11, 25)).isToday(now),
      isFalse,
    );
  });
}

void monthGridTests() {
  test('November 2026 starts on a Sunday: one blank after Saturday', () {
    final cells = monthGrid(DateTime(2026, 11, 17));
    expect(cells.length % 7, 0);
    expect(cells.take(2).toList(), [null, DateTime(2026, 11, 1)]);
    expect(cells.whereType<DateTime>().length, 30);
    expect(cells.whereType<DateTime>().last, DateTime(2026, 11, 30));
  });

  test('a month starting on Saturday has no leading blanks', () {
    // 1 August 2026 is a Saturday.
    final cells = monthGrid(DateTime(2026, 8, 10));
    expect(cells.first, DateTime(2026, 8, 1));
  });
}

void rangePickTests() {
  final d = DateTime(2026, 11, 10);
  test('first tap picks the start, second the end', () {
    final p = RangePick(d).tap(DateTime(2026, 11, 14));
    expect(p.toRange(), DateRange(d, DateTime(2026, 11, 14)));
    expect(p.isComplete, isTrue);
  });
  test('a tap before the start swaps the ends', () {
    final p = RangePick(d).tap(DateTime(2026, 11, 3));
    expect(p.toRange(), DateRange(DateTime(2026, 11, 3), d));
  });
  test('after a finished pick the next tap starts over', () {
    final p = RangePick.from(DateRange(d, DateTime(2026, 11, 14)))
        .tap(DateTime(2026, 11, 20));
    expect(p.end, isNull);
    expect(p.toRange(), DateRange.day(DateTime(2026, 11, 20)));
  });
}
