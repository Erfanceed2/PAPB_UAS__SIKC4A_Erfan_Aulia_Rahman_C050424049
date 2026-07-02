import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  // Singleton pattern
  LocalStorage._internal();
  static final LocalStorage instance = LocalStorage._internal();

  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static const String _keyToiletsCache = 'toilets_cache';
  static const String _keyBaseUrlOverride = 'api_base_url_override';

  Future<void> cacheToilets(List<dynamic> jsonList) async {
    await _prefs.setString(_keyToiletsCache, jsonEncode(jsonList));
  }

  List<dynamic>? getCachedToilets() {
    final cacheStr = _prefs.getString(_keyToiletsCache);
    if (cacheStr != null) {
      try {
        return jsonDecode(cacheStr) as List<dynamic>;
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Future<void> saveBaseUrlOverride(String url) async {
    await _prefs.setString(_keyBaseUrlOverride, url);
  }

  String? getBaseUrlOverride() {
    return _prefs.getString(_keyBaseUrlOverride);
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
