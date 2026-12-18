import '../../domain/entities/clima_actual.dart';
import '../../domain/entities/sendero.dart';
import '../../domain/repositories/clima_repository.dart';
import '../../domain/repositories/sendero_repository.dart';
import '../../domain/usecases/sendero_usecases.dart';
import 'base_viewmodel.dart';

class SenderoDetalleViewModel extends BaseViewModel {
  SenderoDetalleViewModel(this._senderos, this._clima, this._descargar, this._eliminar);

  final SenderoRepository _senderos;
  final ClimaRepository _clima;
  final DescargarSendero _descargar;
  final EliminarDescarga _eliminar;

  Sendero? sendero;
  ClimaActual? clima;
  bool descargando = false;
  double progreso = 0;

  Future<void> cargar(String id) async {
    await ejecutar(() async => sendero = await _senderos.obtenerPorId(id));
    final s = sendero;
    if (s != null) {
      clima = await _clima.obtener(s.inicio.latitud, s.inicio.longitud);
      notifyListeners();
    }
  }

  Future<void> descargarOffline() async {
    final s = sendero;
    if (s == null || descargando) return;
    descargando = true;
    progreso = 0;
    error = null;
    notifyListeners();
    try {
      await _descargar(s, (p) {
        progreso = p;
        notifyListeners();
      });
      sendero = s.copyWith(descargado: true);
    } catch (e) {
      error = mensajeDe(e);
    } finally {
      descargando = false;
      notifyListeners();
    }
  }

  Future<void> quitarDescarga() async {
    final s = sendero;
    if (s == null) return;
    await ejecutar(() async {
      await _eliminar(s);
      sendero = s.copyWith(descargado: false);
    });
  }
}
