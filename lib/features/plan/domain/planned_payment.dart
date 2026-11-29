import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

part 'planned_payment.freezed.dart';

enum RepeatRule { once, daily, weekly, monthly }

enum PlannedStatus { pending, paid, skipped }

@freezed
abstract class PlannedPayment with _$PlannedPayment {
  const factory PlannedPayment({
    required String id,
    required String title,
    required TransactionKind kind,
    required int amountMinor,
    @Default('BDT') String currencyCode,
    required String accountId,
    String? categoryId,
    required DateTime dueDate,
    @Default(RepeatRule.once) RepeatRule repeat,
    @Default(false) bool autoRecord,
    @Default(<int>[0, 1]) List<int> remindOffsets,
    @Default(PlannedStatus.pending) PlannedStatus status,
    DateTime? paidAt,
  }) = _PlannedPayment;

  const PlannedPayment._();

  Currency get currency => Currency.byCode(currencyCode);

  Money get amount => Money(amountMinor, currency);

  /// True when still pending and its due calendar day is before [now]'s day.
  bool isOverdue(DateTime now) {
    if (status != PlannedStatus.pending) return false;
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final today = DateTime(now.year, now.month, now.day);
    return dueDay.isBefore(today);
  }
}

/// Computes the next due date for [repeat], clamping day-of-month for monthly
/// schedules (e.g. Jan 31 -> Feb 28/29).
DateTime nextDueDate(DateTime current, RepeatRule repeat) {
  return switch (repeat) {
    RepeatRule.once => current,
    RepeatRule.daily => DateTime(
      current.year,
      current.month,
      current.day + 1,
      current.hour,
      current.minute,
      current.second,
      current.millisecond,
      current.microsecond,
    ),
    RepeatRule.weekly => DateTime(
      current.year,
      current.month,
      current.day + 7,
      current.hour,
      current.minute,
      current.second,
      current.millisecond,
      current.microsecond,
    ),
    RepeatRule.monthly => _addOneMonthClamped(current),
  };
}

DateTime _addOneMonthClamped(DateTime current) {
  var targetMonth = current.month + 1;
  var targetYear = current.year;
  if (targetMonth > 12) {
    targetMonth = 1;
    targetYear++;
  }
  final maxDay = DateTime(targetYear, targetMonth + 1, 0).day;
  final day = current.day <= maxDay ? current.day : maxDay;
  return DateTime(
    targetYear,
    targetMonth,
    day,
    current.hour,
    current.minute,
    current.second,
    current.millisecond,
    current.microsecond,
  );
}
