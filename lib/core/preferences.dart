import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences extends ChangeNotifier {
  AppPreferences(
    this._storage, {
    this.theme = ThemeMode.system,
    this.language = 'en',
  });

  final SharedPreferencesAsync? _storage;
  ThemeMode theme;
  String language;

  static Future<AppPreferences> load() async {
    final storage = SharedPreferencesAsync();
    try {
      final theme = await storage.getString('appearance');
      final language = await storage.getString('language');
      return AppPreferences(
        storage,
        theme:
            ThemeMode.values.where((mode) => mode.name == theme).firstOrNull ??
            ThemeMode.system,
        language: language == 'tr' ? 'tr' : 'en',
      );
    } on Exception {
      return AppPreferences(storage);
    }
  }

  Future<bool> setTheme(ThemeMode value) async {
    try {
      await _storage?.setString('appearance', value.name);
      theme = value;
      notifyListeners();
      return true;
    } on Exception {
      return false;
    }
  }

  Future<bool> setLanguage(String value) async {
    if (value != 'en' && value != 'tr') return false;
    try {
      await _storage?.setString('language', value);
      language = value;
      notifyListeners();
      return true;
    } on Exception {
      return false;
    }
  }
}
