import '../entities/sendero.dart';
import '../repositories/dispositivo_repositories.dart';
import '../repositories/sendero_repository.dart';

class ObtenerSenderos {
  final SenderoRepository _repo;
  ObtenerSenderos(this._repo);
  Future<List<Sendero>> call() async {
    await _repo.inicializar();
    return _repo.obtenerTodos();
  }
}

/// Descarga el mapa base + guarda la ruta como archivo y marca el sendero como disponible offline.
class DescargarSendero {
  final SenderoRepository _senderos;
  final MapaOfflineRepository _mapa;
  final ArchivoRepository _archivos;
  DescargarSendero(this._senderos, this._mapa, this._archivos);

  Future<void> call(Sendero s, void Function(double) onProgreso) async {
    await _archivos.guardarRutaOffline(s);
    await _mapa.descargarRegion(s, onProgreso);
    await _senderos.marcarDescargado(s.id, true);
  }
}

class EliminarDescarga {
  final SenderoRepository _senderos;
  final MapaOfflineRepository _mapa;
  final ArchivoRepository _archivos;
  EliminarDescarga(this._senderos, this._mapa, this._archivos);

  Future<void> call(Sendero s) async {
    await _mapa.eliminarRegion(s.id);
    await _archivos.eliminarRutaOffline(s.id);
    await _senderos.marcarDescargado(s.id, false);
  }
}
