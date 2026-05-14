import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Flag persistente "notifiche abilitate".
///
/// Esposto in AppScope; le schermate lo ascoltano via AnimatedBuilder.
/// Lo `Scheduler` lo consulta per decidere se programmare o annullare.
class NotificationsController extends ChangeNotifier {
  static const _prefsKey = 'notifications_enabled';

  bool _enabled = false;
  bool get enabled => _enabled;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getBool(_prefsKey) ?? false;
    if (v != _enabled) {
      _enabled = v;
      notifyListeners();
    }
  }

  Future<void> setEnabled(bool v) async {
    if (v == _enabled) return;
    _enabled = v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsKey, v);
  }
}
