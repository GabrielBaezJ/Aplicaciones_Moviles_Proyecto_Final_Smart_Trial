import 'package:flutter/foundation.dart';

import '../../core/errors/failures.dart';

/// Base MVVM: estado de carga/errores y notificación segura.
abstract class BaseViewModel extends ChangeNotifier {
  bool _disposed = false;
  bool cargando = false;
  String? error;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  String mensajeDe(Object e) =>
      e is Failure ? e.mensaje : 'Ocurrió un error inesperado. Intenta nuevamente.';

  Future<bool> ejecutar(Future<void> Function() accion) async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      await accion();
      return true;
    } catch (e) {
      error = mensajeDe(e);
      return false;
    } finally {
      cargando = false;
      notifyListeners();
    }
  }
}
