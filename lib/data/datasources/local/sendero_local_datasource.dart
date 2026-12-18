import 'package:sqflite/sqflite.dart';

import '../../../domain/entities/sendero.dart';
import '../../models/sendero_model.dart';
import 'app_database.dart';

class SenderoLocalDataSource {
  SenderoLocalDataSource(this._db);
  final AppDatabase _db;

  Future<int> contar() async {
    final db = await _db.database;
    final r = await db.rawQuery('SELECT COUNT(*) AS n FROM senderos');
    return (r.first['n'] as int?) ?? 0;
  }

  Future<List<Sendero>> todos() async {
    final db = await _db.database;
    final rows = await db.query('senderos', orderBy: 'nombre ASC');
    return rows.map(SenderoModel.fromMap).toList();
  }

  Future<Sendero?> porId(String id) async {
    final db = await _db.database;
    final rows = await db.query('senderos', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : SenderoModel.fromMap(rows.first);
  }

  /// Inserta/actualiza conservando el estado de descarga local.
  Future<void> upsertConservandoDescarga(Sendero s) async {
    final db = await _db.database;
    final previo = await porId(s.id);
    await db.insert(
      'senderos',
      SenderoModel.toMap(s, descargado: previo?.descargado ?? s.descargado),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> marcarDescargado(String id, bool valor) async {
    final db = await _db.database;
    await db.update('senderos', {'descargado': valor ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
  }
}
