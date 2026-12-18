import 'dart:async';

import '../../domain/repositories/ajustes_repository.dart';
import '../../domain/repositories/dispositivo_repositories.dart';
import '../../domain/repositories/recorrido_repository.dart';
import '../../domain/repositories/sendero_repository.dart';
import 'auth_viewmodel.dart';
import 'base_viewmodel.dart';

/// Estado de conectividad + sincronización automática cuando vuelve la señal.
class SyncViewModel extends BaseViewModel {
  SyncViewModel(this._conectividad, this._senderos, this._recorridos, this._ajustes, this._auth) {
    _conectividad.estaEnLinea().then((v) {
      enLinea = v;
      notifyListeners();
      if (v) sincronizar();
    });
    _sub = _conectividad.cambios.listen((v) {
      final recuperada = v && !enLinea;
      enLinea = v;
      notifyListeners();
      if (recuperada) sincronizar();
    });
  }

  final ConectividadRepository _conectividad;
  final SenderoRepository _senderos;
  final RecorridoRepository _recorridos;
  final AjustesRepository _ajustes;
  final AuthViewModel _auth;
  StreamSubscription<bool>? _sub;

  bool enLinea = true;
  bool sincronizando = false;
  String? mensaje;

  /// Se incrementa tras cada sincronización para que otras pantallas recarguen.
  int version = 0;

  DateTime? get ultimaSync => _ajustes.ultimaSincronizacion();

  Future<void> sincronizar() async {
    final uid = _auth.usuario?.uid;
    if (sincronizando || uid == null || !enLinea) return;
    sincronizando = true;
    mensaje = null;
    notifyListeners();
    try {
      final c = await _senderos.sincronizarCatalogo();
      final r = await _recorridos.sincronizarPendientes(uid);
      await _ajustes.guardarUltimaSincronizacion(DateTime.now());
      mensaje = 'Sincronizado: $c senderos actualizados, $r recorridos subidos.';
      version++;
    } catch (_) {
      mensaje = 'No se pudo sincronizar ahora. Se reintentará con conexión.';
    } finally {
      sincronizando = false;
      notifyListeners();
    }
  }

  Future<void> publicarCatalogo() async {
    try {
      await _senderos.publicarCatalogoLocal();
      mensaje = 'Catálogo publicado en Firestore.';
    } catch (_) {
      mensaje = 'No se pudo publicar (¿sin conexión o reglas de Firestore?).';
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
