import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorageService {
  static const _secureStorage = FlutterSecureStorage();
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> setItem(String key, String value) async {
    try {
      if (kIsWeb) {
        _prefs ??= await SharedPreferences.getInstance();
        await _prefs?.setString(key, value);
      } else {
        await _secureStorage.write(key: key, value: value);
      }
    } catch (e) {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs?.setString(key, value);
    }
  }

  static Future<String?> getItem(String key) async {
    try {
      if (kIsWeb) {
        _prefs ??= await SharedPreferences.getInstance();
        return _prefs?.getString(key);
      } else {
        final val = await _secureStorage.read(key: key);
        if (val != null) return val;
        _prefs ??= await SharedPreferences.getInstance();
        return _prefs?.getString(key);
      }
    } catch (e) {
      _prefs ??= await SharedPreferences.getInstance();
      return _prefs?.getString(key);
    }
  }

  static Future<void> deleteItem(String key) async {
    try {
      if (kIsWeb) {
        _prefs ??= await SharedPreferences.getInstance();
        await _prefs?.remove(key);
      } else {
        await _secureStorage.delete(key: key);
        _prefs ??= await SharedPreferences.getInstance();
        await _prefs?.remove(key);
      }
    } catch (e) {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs?.remove(key);
    }
  }

  static Future<void> clearAll() async {
    try {
      await _secureStorage.deleteAll();
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs?.clear();
    } catch (e) {
      debugPrint('Error clearing storage: $e');
    }
  }
}
