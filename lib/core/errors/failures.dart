/// Error de negocio con mensaje listo para mostrar al usuario.
class Failure implements Exception {
  final String mensaje;
  const Failure(this.mensaje);
  @override
  String toString() => mensaje;
}

class AuthFailure extends Failure {
  const AuthFailure(super.mensaje);
}

class SinConexionFailure extends Failure {
  const SinConexionFailure([super.mensaje = 'Sin conexión a Internet. Intenta cuando tengas señal.']);
}

class PermisoFailure extends Failure {
  const PermisoFailure(super.mensaje);
}
