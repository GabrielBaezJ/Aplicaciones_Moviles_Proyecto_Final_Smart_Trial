import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/remote/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);
  final AuthRemoteDataSource _remote;

  @override
  Stream<Usuario?> get cambios => _remote.cambios;
  @override
  Usuario? get actual => _remote.actual;
  @override
  Future<Usuario> iniciarSesion(String email, String password) => _remote.iniciarSesion(email, password);
  @override
  Future<Usuario> registrar(String nombre, String email, String password) =>
      _remote.registrar(nombre, email, password);
  @override
  Future<void> cerrarSesion() => _remote.cerrarSesion();
  @override
  Future<void> recuperarContrasena(String email) => _remote.recuperarContrasena(email);
}
