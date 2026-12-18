import 'dart:async';

import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'base_viewmodel.dart';

class AuthViewModel extends BaseViewModel {
  AuthViewModel(this._iniciar, this._registrar, this._cerrar, AuthRepository repo) {
    _usuario = repo.actual;
    _sub = repo.cambios.listen((u) {
      _usuario = u;
      notifyListeners();
    });
  }

  final IniciarSesion _iniciar;
  final RegistrarUsuario _registrar;
  final CerrarSesion _cerrar;
  StreamSubscription<Usuario?>? _sub;
  Usuario? _usuario;

  Usuario? get usuario => _usuario;
  bool get autenticado => _usuario != null;

  Future<bool> iniciarSesion(String email, String pass) =>
      ejecutar(() async => _usuario = await _iniciar(email, pass));

  Future<bool> registrar(String nombre, String email, String pass) =>
      ejecutar(() async => _usuario = await _registrar(nombre, email, pass));

  Future<void> cerrarSesion() => ejecutar(() async {
        await _cerrar();
        _usuario = null;
      });

  void limpiarError() {
    error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
