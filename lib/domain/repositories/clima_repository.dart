import '../entities/clima_actual.dart';

abstract class ClimaRepository {
  /// Consulta la API REST; si no hay red devuelve el último dato en caché (o null).
  Future<ClimaActual?> obtener(double lat, double lon);
}
