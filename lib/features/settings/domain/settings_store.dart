import 'package:pocket_flow/features/settings/domain/app_settings.dart';

/// Where settings live between launches.
abstract interface class SettingsStore {
  /// The saved settings, or defaults when nothing is saved or it is unreadable.
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}
