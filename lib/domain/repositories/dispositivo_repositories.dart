import '../entities/posicion_gps.dart';
import '../entities/punto_geografico.dart';
import '../entities/sendero.dart';
import '../entities/recorrido.dart';
import '../entities/fotografia.dart';

/// GPS (Geolocator).
abstract class UbicacionRepository {
  /// Lanza [Failure] si el GPS está apagado o el permiso fue denegado.
  Future<bool> asegurarPermisos();
  Stream<PosicionGps> seguir();
  Future<PuntoGeografico?> actual();
}

/// Sensores inerciales (sensors_plus).
abstract class SensoresRepository {
  /// Rumbo magnético 0..360° (acelerómetro + magnetómetro, compensado por inclinación).
  Stream<double> rumbo();
  Stream<MuestraMovimiento> movimiento();
}

abstract class NotificacionesRepository {
  Future<void> inicializar();
  Future<void> alerta({required int id, required String titulo, required String cuerpo});
  /// Aviso amable, sin tono de alarma.
  Future<void> recordatorio({required int id, required String titulo, required String cuerpo});
}

abstract class MapaOfflineRepository {
  /// Descarga los tiles del área del sendero. [onProgreso] recibe 0..1.
  Future<void> descargarRegion(Sendero sendero, void Function(double) onProgreso);
  Future<void> eliminarRegion(String senderoId);
}

abstract class ConectividadRepository {
  Stream<bool> get cambios;
  Future<bool> estaEnLinea();
}

abstract class ArchivoRepository {
  /// Abre la cámara y guarda la foto en el almacenamiento de la app. null si se cancela.
  Future<String?> tomarFoto(String recorridoId);
  /// Guarda el GeoJSON del sendero para uso offline.
  Future<String> guardarRutaOffline(Sendero sendero);
  Future<void> eliminarRutaOffline(String senderoId);
  /// Exporta el recorrido en formato GPX. Devuelve la ruta del archivo.
  Future<String> exportarGpx(Recorrido recorrido, List<Fotografia> fotos);
}
