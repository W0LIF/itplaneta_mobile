import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDark = true; // По умолчанию темная тема

  bool get isDark => _isDark;

  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }

  void setTheme(bool isDark) {
    if (_isDark != isDark) {
      _isDark = isDark;
      notifyListeners();
    }
  }

  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;
}