import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('en', '');
  bool _isMalay = false;

  Locale get locale => _locale;
  bool get isMalay => _isMalay;

  static const String _languageKey = 'language_code';

  LanguageProvider() {
    _loadLanguageFromPrefs();
  }

  Future<void> _loadLanguageFromPrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString(_languageKey);

    if (langCode == 'ms') {
      _locale = const Locale('ms', '');
      _isMalay = true;
    } else {
      _locale = const Locale('en', '');
      _isMalay = false;
    }
    notifyListeners();
  }

  Future<void> setLocale(String languageCode) async {
    if (languageCode == 'ms') {
      _locale = const Locale('ms', '');
      _isMalay = true;
    } else {
      _locale = const Locale('en', '');
      _isMalay = false;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
    notifyListeners();
  }
}
