import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Base de datos SQLite (fuente de verdad de la app: Offline First).
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async => _db ??= await _abrir();

  Future<Database> _abrir() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      p.join(dir, 'smart_trails.db'),
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE senderos(
            id TEXT PRIMARY KEY, nombre TEXT NOT NULL, descripcion TEXT, provincia TEXT,
            dificultad TEXT NOT NULL, distancia_km REAL, desnivel_m REAL, altitud_max REAL,
            duracion_min INTEGER, puntos TEXT NOT NULL, descargado INTEGER NOT NULL DEFAULT 0
          )''');
        await db.execute('''
          CREATE TABLE recorridos(
            id TEXT PRIMARY KEY, usuario_id TEXT NOT NULL, sendero_id TEXT, sendero_nombre TEXT,
            inicio INTEGER NOT NULL, fin INTEGER, distancia_m REAL, duracion_s INTEGER,
            alt_max REAL, alt_min REAL, desnivel_pos REAL,
            estado TEXT NOT NULL, sincronizado INTEGER NOT NULL DEFAULT 0
          )''');
        await db.execute('''
          CREATE TABLE puntos_recorrido(
            id INTEGER PRIMARY KEY AUTOINCREMENT, recorrido_id TEXT NOT NULL,
            lat REAL NOT NULL, lon REAL NOT NULL, alt REAL, ts INTEGER,
            FOREIGN KEY(recorrido_id) REFERENCES recorridos(id) ON DELETE CASCADE
          )''');
        await db.execute('CREATE INDEX idx_puntos_rec ON puntos_recorrido(recorrido_id)');
        await db.execute('''
          CREATE TABLE alertas(
            id TEXT PRIMARY KEY, recorrido_id TEXT NOT NULL, tipo TEXT NOT NULL, mensaje TEXT,
            lat REAL, lon REAL, distancia_desvio REAL, fecha INTEGER NOT NULL,
            FOREIGN KEY(recorrido_id) REFERENCES recorridos(id) ON DELETE CASCADE
          )''');
        await db.execute('''
          CREATE TABLE fotografias(
            id TEXT PRIMARY KEY, recorrido_id TEXT NOT NULL, ruta_local TEXT NOT NULL,
            lat REAL, lon REAL, alt REAL, fecha INTEGER NOT NULL, nota TEXT,
            FOREIGN KEY(recorrido_id) REFERENCES recorridos(id) ON DELETE CASCADE
          )''');
        await db.execute('''
          CREATE TABLE contactos_emergencia(
            id TEXT PRIMARY KEY, usuario_id TEXT NOT NULL, nombre TEXT NOT NULL,
            telefono TEXT NOT NULL, descripcion TEXT
          )''');
      },
    );
  }
}
