import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';

class SettingsNotifier extends Notifier<AppSettings> {
  // TODO(persist): load and save through a SettingsRepository (drift or
  // shared_preferences). In-memory only for now.
  @override
  AppSettings build() => const AppSettings();

  void update(AppSettings Function(AppSettings current) change) {
    state = change(state);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

final amountFormatProvider = Provider<AmountFormat>((ref) {
  final s = ref.watch(settingsProvider);
  return AmountFormat(
    style: s.numberStyle,
    minor: s.minorDisplay,
    bangla: s.languageCode == 'bn',
  );
});

final baseCurrencyProvider = Provider<Currency>(
  (ref) => Currency.byCode(ref.watch(settingsProvider).baseCurrencyCode),
);
