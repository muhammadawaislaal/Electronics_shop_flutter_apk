import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Customer-facing display settings, persisted to SharedPreferences.
/// Currently just the "show Urdu product names" toggle (Profile screen).
class DisplayPreferencesProvider extends ChangeNotifier {
  static const _showUrduNamesKey = 'showUrduNames';

  bool _showUrduNames = false;

  bool get showUrduNames => _showUrduNames;

  DisplayPreferencesProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _showUrduNames = prefs.getBool(_showUrduNamesKey) ?? false;
    notifyListeners();
  }

  Future<void> setShowUrduNames(bool value) async {
    _showUrduNames = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showUrduNamesKey, value);
  }
}
