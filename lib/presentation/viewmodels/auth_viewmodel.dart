import 'dart:async';

import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'base_viewmodel.dart';

class AuthViewModel extends BaseViewModel {
  AuthViewModel(this._iniciar, this._registrar, this._cerrar, this._recuperar, AuthRepository repo) {
    _usuario = repo.actual;
    _sub = repo.cambios.listen((u) {
      _usuario = u;
      notifyListeners();
    });
  }

  final IniciarSesion _iniciar;
  final RegistrarUsuario _registrar;
  final CerrarSesion _cerrar;
  final RecuperarContrasena _recuperar;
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

  /// Devuelve null si el correo se envió, o el mensaje de error.
  /// No toca [error] para que el aviso salga solo en la ventana de recuperación.
  Future<String?> recuperarContrasena(String email) async {
    try {
      await _recuperar(email);
      return null;
    } catch (e) {
      return mensajeDe(e);
    }
  }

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
