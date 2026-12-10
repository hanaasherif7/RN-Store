import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends ChangeNotifier {
  static final SettingsController instance = SettingsController._internal();
  SettingsController._internal();

  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('en');

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get isDark => _themeMode == ThemeMode.dark;

  // تحميل الإعدادات المحفوظة عند فتح التطبيق
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final isDarkSaved = prefs.getBool('is_dark') ?? false;
    final langCode = prefs.getString('lang_code') ?? 'en';

    _themeMode = isDarkSaved ? ThemeMode.dark : ThemeMode.light;
    _locale = Locale(langCode);
    notifyListeners();
  }

  // تغيير وحفظ Dark / Light Mode
  Future<void> toggleTheme(bool dark) async {
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark', dark);
  }

  // تغيير وحفظ اللغة
  Future<void> setLanguage(String langCode) async {
    _locale = Locale(langCode);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang_code', langCode);
  }
}