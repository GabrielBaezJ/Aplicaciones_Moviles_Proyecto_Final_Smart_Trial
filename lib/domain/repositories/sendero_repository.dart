import '../entities/sendero.dart';

abstract class SenderoRepository {
  /// Carga el catálogo inicial embebido (GeoJSON) si la BD local está vacía.
  Future<void> inicializar();
  Future<List<Sendero>> obtenerTodos();
  Future<Sendero?> obtenerPorId(String id);
  Future<void> marcarDescargado(String id, bool valor);

  /// Descarga el catálogo desde Firestore (si hay Internet). Devuelve cuántos senderos actualizó.
  Future<int> sincronizarCatalogo();

  /// Publica el catálogo local en Firestore (carga inicial de datos).
  Future<void> publicarCatalogoLocal();
}
