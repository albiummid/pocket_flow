/// Time source. Inject this instead of calling `DateTime.now()` so "today",
/// "overdue" and recurring due dates are testable.
abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

final class FixedClock implements Clock {
  const FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

extension DateOnly on DateTime {
  /// Midnight at the start of this day, in the same time zone.
  DateTime get startOfDay => DateTime(year, month, day);
}
