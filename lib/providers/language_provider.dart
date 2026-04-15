import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';

// ============================================================
// LANGUAGE PROVIDER
// Manages app language. Saves preference to SharedPreferences.
// When locale changes, MaterialApp rebuilds with new locale
// and AppStrings.of(context) returns the correct language.
// ============================================================

class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('en', '');

  Locale get locale => _locale;
  bool get isSinhala => _locale.languageCode == 'si';
  bool get isEnglish => _locale.languageCode == 'en';

  // Load saved language on app startup
  Future<void> loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(AppConstants.prefLanguage) ?? 'en';
      _locale = Locale(saved, '');
      notifyListeners();
    } catch (e) {
      _locale = const Locale('en', '');
    }
  }

  // Set language and save preference
  Future<void> setLanguage(String languageCode) async {
    _locale = Locale(languageCode, '');
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.prefLanguage, languageCode);
    } catch (e) {
      // Fail silently
    }
  }

  // Toggle between English and Sinhala
  Future<void> toggleLanguage() async {
    if (isSinhala) {
      await setLanguage('en');
    } else {
      await setLanguage('si');
    }
  }
}