import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/today/domain/date_range.dart';
import 'package:pocket_flow/features/today/domain/today_summary.dart';
import 'package:pocket_flow/features/transactions/presentation/transaction_providers.dart';

/// The days Today is showing; starts as today only.
class SelectedRangeNotifier extends Notifier<DateRange> {
  @override
  DateRange build() => DateRange.day(ref.watch(clockProvider).now());

  void select(DateRange range) => state = range;
}

final selectedRangeProvider =
    NotifierProvider<SelectedRangeNotifier, DateRange>(
      SelectedRangeNotifier.new,
    );

/// Which hidden cards the user has tapped open. Only matters while
/// `hideAmounts` is on; it is deliberately not saved, so every launch starts
/// fully hidden.
class RevealedCardsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String id) {
    state = state.contains(id) ? ({...state}..remove(id)) : {...state, id};
  }
}

final revealedCardsProvider =
    NotifierProvider<RevealedCardsNotifier, Set<String>>(
      RevealedCardsNotifier.new,
    );

/// Rows per page of the Today ledger.
const todayLedgerPageSize = 100;

/// How many ledger rows the Today screen asks for. Grows by one page on each
/// "show more"; resets when the Today screen is left.
class LedgerLimitNotifier extends Notifier<int> {
  @override
  int build() => todayLedgerPageSize;

  void showMore() => state = state + todayLedgerPageSize;
}

final ledgerLimitProvider =
    NotifierProvider.autoDispose<LedgerLimitNotifier, int>(
      LedgerLimitNotifier.new,
    );

/// Whether the card [id] shows its figures right now.
final amountVisibleProvider = Provider.family<bool, String>((ref, id) {
  final hide = ref.watch(currentSettingsProvider.select((s) => s.hideAmounts));
  return !hide || ref.watch(revealedCardsProvider).contains(id);
});

/// Hero and cards. Income, expenses and today's spending come from whole-range
/// sums, so the ledger page size never changes them.
final todaySummaryProvider = Provider.autoDispose<AsyncValue<TodaySummary>>((
  ref,
) {
  final now = ref.watch(clockProvider).now();
  final range = ref.watch(selectedRangeProvider);
  final balances = ref.watch(balancesProvider);
  final selected = ref.watch(
    rangeTotalsProvider((start: range.start, end: range.end)),
  );
  final today = ref.watch(
    rangeTotalsProvider((start: now.startOfDay, end: now.startOfDay)),
  );
  for (final v in [balances, selected, today]) {
    if (v.hasError) return AsyncError(v.error!, v.stackTrace!);
  }
  final b = balances.value;
  final s = selected.value;
  final t = today.value;
  if (b == null || s == null || t == null) return const AsyncLoading();
  return AsyncData(
    ref.watch(getTodaySummaryProvider)(
      balances: b,
      range: s,
      spentToday: t.expense,
      isToday: range.isToday(now),
      base: ref.watch(baseCurrencyProvider),
    ),
  );
});
