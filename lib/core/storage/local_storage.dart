import 'package:shared_preferences/shared_preferences.dart';

/// Provides simple SharedPreferences value access.
class LocalStorage {
  final SharedPreferences _preferences;

  LocalStorage(this._preferences);

  String? getString(String key) => _preferences.getString(key);

  Future<bool> setString(String key, String value) {
    return _preferences.setString(key, value);
  }

  int? getInt(String key) => _preferences.getInt(key);

  Future<bool> setInt(String key, int value) {
    return _preferences.setInt(key, value);
  }

  double? getDouble(String key) => _preferences.getDouble(key);

  Future<bool> setDouble(String key, double value) {
    return _preferences.setDouble(key, value);
  }

  bool? getBool(String key) => _preferences.getBool(key);

  Future<bool> setBool(String key, bool value) {
    return _preferences.setBool(key, value);
  }

  Future<bool> remove(String key) {
    return _preferences.remove(key);
  }
}
