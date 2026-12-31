import '../entities/usuario.dart';

abstract class AuthRepository {
  Stream<Usuario?> get cambios;
  Usuario? get actual;
  Future<Usuario> iniciarSesion(String email, String password);
  Future<Usuario> registrar(String nombre, String email, String password);
  Future<void> cerrarSesion();
  Future<void> recuperarContrasena(String email);
}
