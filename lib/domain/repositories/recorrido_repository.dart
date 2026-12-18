import '../entities/alerta.dart';
import '../entities/fotografia.dart';
import '../entities/punto_geografico.dart';
import '../entities/recorrido.dart';

abstract class RecorridoRepository {
  Future<void> iniciar(Recorrido r);
  Future<void> agregarPuntos(String recorridoId, List<PuntoGeografico> puntos);
  Future<void> finalizar(Recorrido r);
  Future<Recorrido?> enCurso(String usuarioId);
  Future<List<Recorrido>> historial(String usuarioId);
  Future<Recorrido?> detalle(String id);
  Future<void> eliminar(String id);
  Future<void> guardarAlerta(Alerta a);
  Future<List<Alerta>> alertas(String recorridoId);
  Future<void> guardarFoto(Fotografia f);
  Future<List<Fotografia>> fotos(String recorridoId);

  /// Sube a Firestore los recorridos pendientes. Devuelve cuántos subió.
  Future<int> sincronizarPendientes(String usuarioId);
}
