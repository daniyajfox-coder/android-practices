import 'package:shared_preferences/shared_preferences.dart';

abstract interface class LegacyPreferences {
  Future<bool> isDarkModeEnabled();

  Future<void> setDarkModeEnabled(bool value);
}

abstract interface class PreferencesBackend {
  Future<bool?> getBool(String key);

  Future<void> setBool(String key, bool value);
}

class SharedPreferencesBackend implements PreferencesBackend {
  SharedPreferencesBackend({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  Future<bool?> getBool(String key) => _preferences.getBool(key);

  @override
  Future<void> setBool(String key, bool value) {
    return _preferences.setBool(key, value);
  }
}

class PreferencesStore implements LegacyPreferences {
  PreferencesStore({PreferencesBackend? backend})
    : _backend = backend ?? SharedPreferencesBackend();

  static const _darkModeKey = 'dark_mode_enabled';
  final PreferencesBackend _backend;

  @override
  Future<bool> isDarkModeEnabled() async {
    return await _backend.getBool(_darkModeKey) ?? false;
  }

  @override
  Future<void> setDarkModeEnabled(bool value) {
    return _backend.setBool(_darkModeKey, value);
  }
}
