import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gestisce la lingua corrente dell'app e ne persiste la scelta.
///
/// Esposto via `AppScope.of(context).locale`; il MaterialApp lo ascolta e
/// passa [locale]/[supportedLocales] alle Localizations.
class LocaleController extends ChangeNotifier {
  static const _prefsKey = 'app_locale';

  /// Locali attivamente supportate dall'UI.
  static const List<Locale> supportedLocales = [Locale('it'), Locale('en')];

  Locale _locale;
  Locale get locale => _locale;

  LocaleController([Locale initial = const Locale('it')]) : _locale = initial;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) return;
    final loaded = Locale(raw);
    if (loaded == _locale) return;
    if (!supportedLocales.contains(loaded)) return;
    _locale = loaded;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (locale == _locale) return;
    if (!supportedLocales.contains(locale)) return;
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, locale.languageCode);
  }
}
