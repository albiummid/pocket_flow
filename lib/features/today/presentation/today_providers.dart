import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/today/domain/today_summary.dart';
import 'package:pocket_flow/features/transactions/presentation/transaction_providers.dart';

class SelectedDayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => ref.watch(clockProvider).now().startOfDay;

  void select(DateTime day) => state = day.startOfDay;
}

final selectedDayProvider = NotifierProvider<SelectedDayNotifier, DateTime>(
  SelectedDayNotifier.new,
);

final todaySummaryProvider = Provider.autoDispose<AsyncValue<TodaySummary>>((
  ref,
) {
  final now = ref.watch(clockProvider).now();
  final day = ref.watch(selectedDayProvider);
  final balances = ref.watch(balancesProvider);
  final selected = ref.watch(ledgerProvider(day));
  final today = ref.watch(ledgerProvider(now.startOfDay));
  for (final v in [balances, selected, today]) {
    if (v.hasError) return AsyncError(v.error!, v.stackTrace!);
  }
  final b = balances.value;
  final s = selected.value;
  final t = today.value;
  if (b == null || s == null || t == null) return const AsyncLoading();
  return AsyncData(
    buildTodaySummary(
      balances: b,
      selectedDay: s,
      today: t,
      base: ref.watch(baseCurrencyProvider),
      now: now,
    ),
  );
});
