import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/appliance.dart';

/// Single-source-of-truth per gli elettrodomestici posseduti dall'utente.
///
/// L'interfaccia è "booleana": una categoria è posseduta oppure no.
/// A livello DB manteniamo comunque la tabella `appliances`, ma il
/// repository garantisce **al massimo una riga per categoria** così le
/// checkbox di Settings hanno una semantica coerente.
class ApplianceRepository extends ChangeNotifier {
  final DatabaseHelper _db;

  ApplianceRepository(this._db);

  List<Appliance> _items = const [];

  /// Lista immutabile della cache corrente (1 elemento per categoria
  /// posseduta).
  List<Appliance> get items => List.unmodifiable(_items);

  /// Categorie attualmente possedute.
  List<ApplianceCategory> get ownedCategories =>
      _items.map((a) => a.category).toList(growable: false);

  bool isOwned(ApplianceCategory c) =>
      _items.any((a) => a.category == c);

  Future<void> load() async {
    final raw = await _db.getAllAppliances();
    // Deduplicate: per ogni categoria mantieni solo la prima riga; cancella
    // dal DB tutte le righe in eccesso così la cache resta consistente.
    final seen = <ApplianceCategory, Appliance>{};
    final extra = <Appliance>[];
    for (final a in raw) {
      if (seen.containsKey(a.category)) {
        extra.add(a);
      } else {
        seen[a.category] = a;
      }
    }
    for (final dup in extra) {
      if (dup.id != null) {
        await _db.deleteAppliance(dup.id!);
      }
    }
    _items = seen.values.toList(growable: false);
    notifyListeners();
  }

  /// Aggiunge o rimuove l'intera categoria — usato dalle checkbox in Settings.
  Future<void> setOwned(ApplianceCategory c, bool owned) async {
    if (owned == isOwned(c)) return;
    if (owned) {
      await _db.insertAppliance(Appliance(category: c));
    } else {
      for (final a in _items.where((a) => a.category == c)) {
        if (a.id != null) await _db.deleteAppliance(a.id!);
      }
    }
    await load();
  }

  /// Toggle ergonomico.
  Future<void> toggleOwned(ApplianceCategory c) =>
      setOwned(c, !isOwned(c));
}
