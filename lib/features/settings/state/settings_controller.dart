import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../diary/models/reading_status.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs);

  static const String _darkModeKey = 'dark_mode';
  static const String _filterKey = 'default_filter';
  static const String _photoKey = 'photo_path';

  final SharedPreferences _prefs;

  bool get darkMode => _prefs.getBool(_darkModeKey) ?? false;

  ThemeMode get themeMode => darkMode ? ThemeMode.dark : ThemeMode.light;

  ReadingStatus? get defaultFilter {
    final name = _prefs.getString(_filterKey);
    for (final status in ReadingStatus.values) {
      if (status.name == name) return status;
    }
    return null;
  }

  String? get photoPath => _prefs.getString(_photoKey);

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(_darkModeKey, value);
    notifyListeners();
  }

  Future<void> setDefaultFilter(ReadingStatus? value) async {
    if (value == null) {
      await _prefs.remove(_filterKey);
    } else {
      await _prefs.setString(_filterKey, value.name);
    }
    notifyListeners();
  }

  Future<void> setPhotoPath(String path) async {
    await _prefs.setString(_photoKey, path);
    notifyListeners();
  }
}
