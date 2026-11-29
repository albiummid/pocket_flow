import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';

export 'package:pocket_flow/features/settings/presentation/currency_sheet.dart'
    show showCurrencyPickerSheet;

/// Loads the saved settings once, then applies changes in order.
///
/// Every change waits for the load to finish first, so a change made during
/// startup is applied on top of the saved values instead of being lost.
class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() => ref.read(settingsStoreProvider).load();

  /// Applies [edit] in memory at once, then saves it. A failed save does not
  /// throw: the in-memory value stays applied and the failure is counted in
  /// [settingsSaveFailuresProvider], which the app turns into a message.
  Future<void> change(AppSettings Function(AppSettings current) edit) async {
    final current = await _loaded();
    final next = edit(current);
    state = AsyncData(next);
    try {
      await ref.read(settingsStoreProvider).save(next);
    } on Object {
      ref.read(settingsSaveFailuresProvider.notifier).report();
    }
  }

  Future<AppSettings> _loaded() async {
    try {
      return await future;
    } on Object {
      // A failed load leaves the defaults in place.
      return const AppSettings();
    }
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// Counts failed saves. The app listens to it and shows a message each time
/// it goes up.
class SaveFailuresNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void report() => state = state + 1;
}

final settingsSaveFailuresProvider =
    NotifierProvider<SaveFailuresNotifier, int>(SaveFailuresNotifier.new);

/// The settings for synchronous readers. Defaults until the first load
/// completes, so the first frame always renders.
final currentSettingsProvider = Provider<AppSettings>(
  (ref) => ref.watch(settingsProvider).value ?? const AppSettings(),
);

final amountFormatProvider = Provider<AmountFormat>((ref) {
  final s = ref.watch(currentSettingsProvider);
  return AmountFormat(
    style: s.numberStyle,
    minor: s.minorDisplay,
    bangla: s.languageCode == 'bn',
  );
});

final baseCurrencyProvider = Provider<Currency>(
  (ref) => Currency.byCode(ref.watch(currentSettingsProvider).baseCurrencyCode),
);
