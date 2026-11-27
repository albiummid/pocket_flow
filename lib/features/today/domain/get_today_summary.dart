import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/today/domain/today_summary.dart';
import 'package:pocket_flow/features/transactions/domain/flow_totals.dart';

/// Builds the Today hero and cards. Callable without any state library, so the
/// summary logic is testable with a [FixedClock] alone.
final class GetTodaySummary {
  const GetTodaySummary({required this.clock});

  final Clock clock;

  TodaySummary call({
    required List<AccountWithBalance> balances,
    required FlowTotals range,
    required Money spentToday,
    required bool isToday,
    required Currency base,
  }) => buildTodaySummary(
    balances: balances,
    range: range,
    spentToday: spentToday,
    isToday: isToday,
    base: base,
    now: clock.now(),
  );
}
