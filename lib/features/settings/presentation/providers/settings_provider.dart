import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/settings_service.dart';
import '../../domain/models/settings_models.dart';

final settingsServiceProvider = Provider((ref) => SettingsService());

/// Loads all settings from the API.
final settingsListProvider =
    FutureProvider.autoDispose<List<SettingResponse>>((ref) async {
  final service = ref.read(settingsServiceProvider);
  return service.listSettings();
});

/// Loads all settings as a key-value map for easy lookup.
final settingsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final service = ref.read(settingsServiceProvider);
  final list = await service.listSettings();
  return {for (final s in list) s.key: s.value};
});

/// Helper to get a setting value with a default fallback.
T settingValue<T>(Map<String, dynamic> settings, String key, T defaultValue) {
  final val = settings[key];
  if (val is T) return val;
  return defaultValue;
}
