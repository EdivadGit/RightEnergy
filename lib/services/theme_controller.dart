import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gestisce la modalità tema (chiaro/scuro/sistema) e ne persiste la scelta.
///
/// Esposto via `AppScope.of(context).theme` e ascoltato dal MaterialApp:
/// modificando [mode] tutto l'albero si rifa il build con il tema giusto.
class ThemeController extends ChangeNotifier {
  static const _prefsKey = 'theme_mode';

  ThemeMode _mode;
  ThemeMode get mode => _mode;

  ThemeController([ThemeMode initial = ThemeMode.system]) : _mode = initial;

  /// Carica la modalità persistita; va chiamato una volta all'avvio.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    final loaded = _modeFromString(raw);
    if (loaded != _mode) {
      _mode = loaded;
      notifyListeners();
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, _modeToString(mode));
  }

  /// Toggle rapido tra chiaro e scuro (ignora "system").
  Future<void> toggle() => setMode(
        _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
      );

  static String _modeToString(ThemeMode m) => switch (m) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };

  static ThemeMode _modeFromString(String? v) => switch (v) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
}
