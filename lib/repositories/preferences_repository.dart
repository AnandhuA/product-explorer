import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Serializes preference writes so rapid UI changes reach storage in order.
class PreferencesRepository {
  PreferencesRepository(this._preferences);

  final SharedPreferences? _preferences;
  Future<void> _pendingWrite = Future.value();

  static Future<SharedPreferences?> open() async {
    try {
      return await SharedPreferences.getInstance();
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  String? readString(String key) {
    final value = _preferences?.get(key);
    return value is String ? value : null;
  }

  List<String> readStringList(String key) {
    final value = _preferences?.get(key);
    return value is List<String> ? value : const [];
  }

  Future<bool> writeString(String key, String value) =>
      _write((preferences) => preferences.setString(key, value));

  Future<bool> writeStringList(String key, List<String> value) =>
      _write((preferences) => preferences.setStringList(key, value));

  Future<bool> _write(
    Future<bool> Function(SharedPreferences preferences) save,
  ) {
    final preferences = _preferences;
    if (preferences == null) return Future.value(false);

    final result = _pendingWrite.then((_) async {
      try {
        return await save(preferences);
      } on PlatformException {
        return false;
      } on MissingPluginException {
        return false;
      }
    });
    // A failed operation should not prevent subsequent writes.
    _pendingWrite = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }
}
