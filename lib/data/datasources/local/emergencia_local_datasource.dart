import 'package:sqflite/sqflite.dart';

import '../../../domain/entities/contacto_emergencia.dart';
import 'app_database.dart';

class EmergenciaLocalDataSource {
  EmergenciaLocalDataSource(this._db);
  final AppDatabase _db;

  Future<List<ContactoEmergencia>> contactos(String usuarioId) async {
    final db = await _db.database;
    final rows = await db.query('contactos_emergencia',
        where: 'usuario_id = ?', whereArgs: [usuarioId], orderBy: 'nombre ASC');
    return [
      for (final m in rows)
        ContactoEmergencia(
          id: m['id'] as String,
          usuarioId: m['usuario_id'] as String,
          nombre: m['nombre'] as String,
          telefono: m['telefono'] as String,
          descripcion: (m['descripcion'] as String?) ?? '',
        )
    ];
  }

  Future<void> insertar(ContactoEmergencia c) async {
    final db = await _db.database;
    await db.insert(
      'contactos_emergencia',
      {
        'id': c.id,
        'usuario_id': c.usuarioId,
        'nombre': c.nombre,
        'telefono': c.telefono,
        'descripcion': c.descripcion,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> eliminar(String id) async {
    final db = await _db.database;
    await db.delete('contactos_emergencia', where: 'id = ?', whereArgs: [id]);
  }
}
