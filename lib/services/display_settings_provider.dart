import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DisplaySettingsProvider with ChangeNotifier {
  static const _keyWeekStartMonday = 'week_start_monday';

  bool _weekStartMonday = true;

  bool get weekStartMonday => _weekStartMonday;

  DisplaySettingsProvider() {
    _loadFromPrefs(); // load khi provider khởi tạo
  }

  void setWeekStartMonday(bool value) {
    _weekStartMonday = value;
    _saveToPrefs();
    notifyListeners();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _weekStartMonday = prefs.getBool(_keyWeekStartMonday) ?? true;
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyWeekStartMonday, _weekStartMonday);
  }
}
