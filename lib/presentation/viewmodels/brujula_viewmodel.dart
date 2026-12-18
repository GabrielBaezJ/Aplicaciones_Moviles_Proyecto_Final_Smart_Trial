import 'dart:async';

import '../../domain/repositories/dispositivo_repositories.dart';
import 'base_viewmodel.dart';

class BrujulaViewModel extends BaseViewModel {
  BrujulaViewModel(this._sensores);
  final SensoresRepository _sensores;
  StreamSubscription<double>? _sub;

  double rumbo = 0;
  bool activa = false;

  void iniciar() {
    if (_sub != null) return;
    activa = true;
    _sub = _sensores.rumbo().listen((r) {
      rumbo = r;
      notifyListeners();
    }, onError: (_) {
      error = 'Este dispositivo no tiene magnetómetro disponible.';
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
