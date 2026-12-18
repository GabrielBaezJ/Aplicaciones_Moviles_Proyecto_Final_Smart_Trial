import 'dart:io';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/alerta.dart';
import '../../domain/entities/fotografia.dart';
import '../../domain/entities/punto_geografico.dart';
import '../../domain/entities/recorrido.dart';
import '../../domain/repositories/recorrido_repository.dart';
import '../../domain/services/geo_calculator.dart';
import '../datasources/local/recorrido_local_datasource.dart';
import '../datasources/remote/recorrido_remote_datasource.dart';

class RecorridoRepositoryImpl implements RecorridoRepository {
  RecorridoRepositoryImpl(this._local, this._remote);
  final RecorridoLocalDataSource _local;
  final RecorridoRemoteDataSource _remote;

  @override
  Future<void> iniciar(Recorrido r) => _local.insertar(r, estado: 'en_curso');
  @override
  Future<void> agregarPuntos(String id, List<PuntoGeografico> p) => _local.agregarPuntos(id, p);
  @override
  Future<void> finalizar(Recorrido r) => _local.actualizar(r, estado: 'finalizado');
  @override
  Future<Recorrido?> enCurso(String uid) => _local.enCurso(uid);
  @override
  Future<List<Recorrido>> historial(String uid) => _local.historial(uid);
  @override
  Future<Recorrido?> detalle(String id) => _local.porId(id);

  @override
  Future<void> eliminar(String id) async {
    for (final f in await _local.fotos(id)) {
      try {
        final file = File(f.rutaLocal);
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
    await _local.eliminar(id);
  }

  @override
  Future<void> guardarAlerta(Alerta a) => _local.insertarAlerta(a);
  @override
  Future<List<Alerta>> alertas(String id) => _local.alertas(id);
  @override
  Future<void> guardarFoto(Fotografia f) => _local.insertarFoto(f);
  @override
  Future<List<Fotografia>> fotos(String id) => _local.fotos(id);

  @override
  Future<int> sincronizarPendientes(String usuarioId) async {
    var subidos = 0;
    for (final r in await _local.pendientes(usuarioId)) {
      try {
        final puntos = await _local.puntos(r.id);
        await _remote.subir(
          r,
          await _local.alertas(r.id),
          GeoCalculator.decimar(puntos, AppConstants.maxPointsSync),
        );
        await _local.marcarSincronizado(r.id);
        subidos++;
      } catch (_) {
        break; // probablemente sin conexión: se reintentará después
      }
    }
    return subidos;
  }
}
