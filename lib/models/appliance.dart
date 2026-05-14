import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

/// Categorie di elettrodomestici supportate.
///
/// Il nome visualizzato è gestito dall'i18n (`AppStrings.applianceCategory`),
/// così aggiungere una lingua non richiede modifiche all'enum.
/// Qui restano solo metadati che NON dipendono dalla locale.
enum ApplianceCategory {
  lavastoviglie(
    defaultWatts: 1800,
    typicalCycleHours: 2,
    svgName: 'lavastoviglie',
  ),
  lavatrice(defaultWatts: 2000, typicalCycleHours: 2, svgName: 'lavatrice'),
  forno(defaultWatts: 2200, typicalCycleHours: 1, svgName: 'forno'),
  condizionatore(
    defaultWatts: 1500,
    typicalCycleHours: 3,
    svgName: 'condizionatore',
  ),
  automobile(defaultWatts: 7400, typicalCycleHours: 4, svgName: 'automobile');

  final int defaultWatts;
  final int typicalCycleHours;
  final String? svgName;

  const ApplianceCategory({
    required this.defaultWatts,
    required this.typicalCycleHours,
    required this.svgName,
  });

  IconData get icon => switch (this) {
    ApplianceCategory.lavastoviglie => MdiIcons.dishwasher,
    ApplianceCategory.lavatrice => MdiIcons.washingMachine,
    ApplianceCategory.forno => MdiIcons.stove,
    ApplianceCategory.condizionatore => MdiIcons.airConditioner,
    ApplianceCategory.automobile => MdiIcons.carElectric,
  };

  /// Parsing tollerante: ritorna `null` se la stringa non corrisponde a
  /// nessun valore (es. categoria rimossa dal codice ma ancora nel DB).
  static ApplianceCategory? tryParse(String value) {
    for (final c in ApplianceCategory.values) {
      if (c.name == value) return c;
    }
    return null;
  }
}

@immutable
class Appliance {
  final int? id;
  final ApplianceCategory category;

  const Appliance({this.id, required this.category});

  Appliance copyWith({int? id, ApplianceCategory? category}) =>
      Appliance(id: id ?? this.id, category: category ?? this.category);

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'category': category.name,
  };

  /// Throws se la categoria nel DB non è (più) valida — il chiamante deve
  /// usare `ApplianceCategory.tryParse` se vuole gestire il caso.
  factory Appliance.fromMap(Map<String, dynamic> map) {
    final cat = ApplianceCategory.tryParse(map['category'] as String);
    if (cat == null) {
      throw ArgumentError.value(
        map['category'],
        'category',
        'Categoria sconosciuta',
      );
    }
    return Appliance(id: map['id'] as int?, category: cat);
  }
}
