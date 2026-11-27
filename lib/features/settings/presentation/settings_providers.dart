import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final initial = const AppSettings();
    Future.microtask(() => _load(initial));
    return initial;
  }

  Future<void> _load(AppSettings initial) async {
    try {
      final saved = await ref.read(settingsStoreProvider).load();
      // Keep any change made while loading.
      if (ref.mounted && identical(state, initial)) state = saved;
    } on Object {
      // Defaults stay; settings are never worth crashing for.
    }
  }

  void update(AppSettings Function(AppSettings current) change) {
    state = change(state);
    ref.read(settingsStoreProvider).save(state).ignore();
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
