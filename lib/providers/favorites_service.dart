import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class FavoritesService {
  static Database? _database;
  static bool _initFailed = false;

  static Future<Database?> get database async {
    if (_initFailed) return null;
    if (_database != null) return _database!;
    try {
      _database = await _initDb();
      return _database!;
    } catch (e) {
      _initFailed = true;
      return null;
    }
  }

  static Future<Database> _initDb() async {
    final path = p.join(await getDatabasesPath(), 'dexlog.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites (
            pokemon_id INTEGER PRIMARY KEY,
            pokemon_name TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'seen',
            note TEXT,
            added_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Agregar a favoritos (visto o capturado)
  static Future<void> addFavorite(int id, String name, {String status = 'seen', String? note}) async {
    final db = await database;
    if (db == null) return;
    await db.insert(
      'favorites',
      {
        'pokemon_id': id,
        'pokemon_name': name,
        'status': status,
        'note': note,
        'added_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Eliminar de favoritos
  static Future<void> removeFavorite(int id) async {
    final db = await database;
    if (db == null) return;
    await db.delete('favorites', where: 'pokemon_id = ?', whereArgs: [id]);
  }

  // Verificar si está en favoritos
  static Future<bool> isFavorite(int id) async {
    final db = await database;
    if (db == null) return false;
    final result = await db.query('favorites', where: 'pokemon_id = ?', whereArgs: [id]);
    return result.isNotEmpty;
  }

  // Obtener estado (seen/caught)
  static Future<String?> getStatus(int id) async {
    final db = await database;
    if (db == null) return null;
    final result = await db.query('favorites', where: 'pokemon_id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return result.first['status'] as String;
  }

  // Actualizar estado
  static Future<void> updateStatus(int id, String status) async {
    final db = await database;
    if (db == null) return;
    await db.update('favorites', {'status': status}, where: 'pokemon_id = ?', whereArgs: [id]);
  }

  // Actualizar nota
  static Future<void> updateNote(int id, String note) async {
    final db = await database;
    if (db == null) return;
    await db.update('favorites', {'note': note}, where: 'pokemon_id = ?', whereArgs: [id]);
  }

  // Obtener nota
  static Future<String?> getNote(int id) async {
    final db = await database;
    if (db == null) return null;
    final result = await db.query('favorites', where: 'pokemon_id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return result.first['note'] as String?;
  }

  // Obtener todos los favoritos
  static Future<List<Map<String, dynamic>>> getAllFavorites() async {
    final db = await database;
    if (db == null) return [];
    return db.query('favorites', orderBy: 'pokemon_id ASC');
  }

  // Obtener solo capturados
  static Future<List<Map<String, dynamic>>> getCaughtPokemon() async {
    final db = await database;
    if (db == null) return [];
    return db.query('favorites', where: 'status = ?', whereArgs: ['caught'], orderBy: 'pokemon_id ASC');
  }

  // Obtener solo vistos
  static Future<List<Map<String, dynamic>>> getSeenPokemon() async {
    final db = await database;
    if (db == null) return [];
    return db.query('favorites', where: 'status = ?', whereArgs: ['seen'], orderBy: 'pokemon_id ASC');
  }

  // Contar favoritos
  static Future<int> countFavorites() async {
    final db = await database;
    if (db == null) return 0;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM favorites');
    return result.first['count'] as int;
  }

  // Contar capturados
  static Future<int> countCaught() async {
    final db = await database;
    if (db == null) return 0;
    final result = await db.rawQuery("SELECT COUNT(*) as count FROM favorites WHERE status = 'caught'");
    return result.first['count'] as int;
  }
}
