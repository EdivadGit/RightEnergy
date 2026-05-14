import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/appliance.dart';

/// Singleton wrapper su SQLite. Espone una piccola API tipizzata sopra
/// il database locale `ems_cer.db`.
///
/// Non gestisce notifiche di cambiamento: per quello esiste
/// `ApplianceRepository` che mantiene una cache in memoria e notifica
/// i listener.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'ems_cer.db';
  static const _dbVersion = 2;
  static const _tblAppliances = 'appliances';

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, _) => _createSchema(db),
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute('DROP TABLE IF EXISTS $_tblAppliances');
        await _createSchema(db);
      },
    );
  }

  Future<void> _createSchema(Database db) => db.execute('''
        CREATE TABLE $_tblAppliances (
          id       INTEGER PRIMARY KEY AUTOINCREMENT,
          category TEXT    NOT NULL
        )
      ''');

  Future<int> insertAppliance(Appliance a) async {
    final db = await database;
    return db.insert(_tblAppliances, a.toMap());
  }

  Future<List<Appliance>> getAllAppliances() async {
    final db = await database;
    final rows = await db.query(_tblAppliances, orderBy: 'category ASC');
    final result = <Appliance>[];
    for (final row in rows) {
      final cat = ApplianceCategory.tryParse(row['category'] as String);
      if (cat == null) continue; // categoria rimossa: skip silenzioso
      result.add(Appliance(id: row['id'] as int?, category: cat));
    }
    return result;
  }

  Future<int> deleteAppliance(int id) async {
    final db = await database;
    return db.delete(_tblAppliances, where: 'id = ?', whereArgs: [id]);
  }
}
