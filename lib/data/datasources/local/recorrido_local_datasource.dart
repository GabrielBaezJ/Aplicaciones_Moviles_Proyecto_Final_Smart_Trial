import 'package:sqflite/sqflite.dart';

import '../../../domain/entities/alerta.dart';
import '../../../domain/entities/fotografia.dart';
import '../../../domain/entities/punto_geografico.dart';
import '../../../domain/entities/recorrido.dart';
import '../../models/recorrido_model.dart';
import 'app_database.dart';

class RecorridoLocalDataSource {
  RecorridoLocalDataSource(this._db);
  final AppDatabase _db;

  Future<void> insertar(Recorrido r, {required String estado}) async {
    final db = await _db.database;
    await db.insert('recorridos', RecorridoModel.toMap(r, estado: estado),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> actualizar(Recorrido r, {required String estado}) async {
    final db = await _db.database;
    await db.update('recorridos', RecorridoModel.toMap(r, estado: estado),
        where: 'id = ?', whereArgs: [r.id]);
  }

  Future<void> agregarPuntos(String id, List<PuntoGeografico> pts) async {
    if (pts.isEmpty) return;
    final db = await _db.database;
    final batch = db.batch();
    for (final p in pts) {
      batch.insert('puntos_recorrido', {
        'recorrido_id': id,
        'lat': p.latitud,
        'lon': p.longitud,
        'alt': p.altitud,
        'ts': p.tiempo?.millisecondsSinceEpoch,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<List<PuntoGeografico>> puntos(String id) async {
    final db = await _db.database;
    final rows = await db.query('puntos_recorrido',
        where: 'recorrido_id = ?', whereArgs: [id], orderBy: 'id ASC');
    return [
      for (final m in rows)
        PuntoGeografico(
          latitud: (m['lat'] as num).toDouble(),
          longitud: (m['lon'] as num).toDouble(),
          altitud: (m['alt'] as num?)?.toDouble() ?? 0,
          tiempo: m['ts'] == null ? null : DateTime.fromMillisecondsSinceEpoch(m['ts'] as int),
        )
    ];
  }

  Future<Recorrido?> enCurso(String usuarioId) async {
    final db = await _db.database;
    final rows = await db.query('recorridos',
        where: 'usuario_id = ? AND estado = ?', whereArgs: [usuarioId, 'en_curso'], limit: 1);
    return rows.isEmpty ? null : RecorridoModel.fromMap(rows.first);
  }

  Future<List<Recorrido>> historial(String usuarioId) async {
    final db = await _db.database;
    final rows = await db.query('recorridos',
        where: 'usuario_id = ? AND estado = ?',
        whereArgs: [usuarioId, 'finalizado'],
        orderBy: 'inicio DESC');
    return rows.map((m) => RecorridoModel.fromMap(m)).toList();
  }

  Future<List<Recorrido>> pendientes(String usuarioId) async {
    final db = await _db.database;
    final rows = await db.query('recorridos',
        where: 'usuario_id = ? AND estado = ? AND sincronizado = 0',
        whereArgs: [usuarioId, 'finalizado']);
    return rows.map((m) => RecorridoModel.fromMap(m)).toList();
  }

  Future<Recorrido?> porId(String id) async {
    final db = await _db.database;
    final rows = await db.query('recorridos', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return RecorridoModel.fromMap(rows.first, puntos: await puntos(id));
  }

  Future<void> marcarSincronizado(String id) async {
    final db = await _db.database;
    await db.update('recorridos', {'sincronizado': 1}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> eliminar(String id) async {
    final db = await _db.database;
    await db.delete('recorridos', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> insertarAlerta(Alerta a) async {
    final db = await _db.database;
    await db.insert('alertas', RecorridoModel.alertaToMap(a),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Alerta>> alertas(String recorridoId) async {
    final db = await _db.database;
    final rows = await db.query('alertas',
        where: 'recorrido_id = ?', whereArgs: [recorridoId], orderBy: 'fecha ASC');
    return rows.map(RecorridoModel.alertaFromMap).toList();
  }

  Future<void> insertarFoto(Fotografia f) async {
    final db = await _db.database;
    await db.insert('fotografias', RecorridoModel.fotoToMap(f),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Fotografia>> fotos(String recorridoId) async {
    final db = await _db.database;
    final rows = await db.query('fotografias',
        where: 'recorrido_id = ?', whereArgs: [recorridoId], orderBy: 'fecha ASC');
    return rows.map(RecorridoModel.fotoFromMap).toList();
  }
}
