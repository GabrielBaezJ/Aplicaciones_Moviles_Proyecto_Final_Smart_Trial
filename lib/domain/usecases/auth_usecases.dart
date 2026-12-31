import '../entities/usuario.dart';
import '../repositories/auth_repository.dart';

class IniciarSesion {
  final AuthRepository _repo;
  IniciarSesion(this._repo);
  Future<Usuario> call(String email, String password) =>
      _repo.iniciarSesion(email.trim(), password);
}

class RegistrarUsuario {
  final AuthRepository _repo;
  RegistrarUsuario(this._repo);
  Future<Usuario> call(String nombre, String email, String password) =>
      _repo.registrar(nombre.trim(), email.trim(), password);
}

class RecuperarContrasena {
  final AuthRepository _repo;
  RecuperarContrasena(this._repo);
  Future<void> call(String email) => _repo.recuperarContrasena(email.trim());
}

class CerrarSesion {
  final AuthRepository _repo;
  CerrarSesion(this._repo);
  Future<void> call() => _repo.cerrarSesion();
}
