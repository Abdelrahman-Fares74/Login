import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Language choice: Arabic (RTL) by default, English (LTR) optional.
/// Persisted across launches.
class LocaleController extends ChangeNotifier {
  static const _key = 'wiki_burger_language';
  Locale _locale = const Locale('ar');
  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved == 'en' || saved == 'ar') {
      _locale = Locale(saved!);
      notifyListeners();
    }
  }

  Future<void> setLanguage(String code) async {
    if (code != 'ar' && code != 'en') return;
    _locale = Locale(code);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
  }

  Future<void> toggle() => setLanguage(isArabic ? 'en' : 'ar');
}
