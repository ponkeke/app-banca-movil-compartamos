import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class OfflineService {
  static Database? _db;
  static const _dbName = 'banca_movil_cache.db';

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final path = p.join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE solicitudes_pendientes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tipo TEXT NOT NULL,
            payload TEXT NOT NULL,
            created_at TEXT NOT NULL,
            estado TEXT DEFAULT 'pendiente'
          )
        ''');
        await db.execute('''
          CREATE TABLE cache_consultas (
            key TEXT PRIMARY KEY,
            data TEXT NOT NULL,
            expires_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  static Future<void> encolarSolicitud(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert('solicitudes_pendientes', {
      'tipo': 'solicitud_credito',
      'payload': jsonEncode(data),
      'created_at': DateTime.now().toIso8601String(),
      'estado': 'pendiente',
    });
  }

  static Future<List<Map<String, dynamic>>> obtenerPendientes() async {
    final db = await database;
    return db.query('solicitudes_pendientes',
      where: 'estado = ?', whereArgs: ['pendiente'],
      orderBy: 'created_at ASC',
    );
  }

  static Future<void> marcarEnviado(int id) async {
    final db = await database;
    await db.update('solicitudes_pendientes',
      {'estado': 'enviado'},
      where: 'id = ?', whereArgs: [id],
    );
  }

  static Future<void> limpiarEnviados() async {
    final db = await database;
    await db.delete('solicitudes_pendientes',
      where: 'estado = ?', whereArgs: ['enviado'],
    );
  }

  static Future<void> guardarCache(String key, dynamic data) async {
    final db = await database;
    final expires = DateTime.now().add(const Duration(minutes: 5));
    await db.insert('cache_consultas', {
      'key': key,
      'data': jsonEncode(data),
      'expires_at': expires.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<dynamic> leerCache(String key) async {
    final db = await database;
    final rows = await db.query('cache_consultas',
      where: 'key = ? AND expires_at > ?',
      whereArgs: [key, DateTime.now().toIso8601String()],
    );
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['data'] as String);
  }
}
