/// Validaciones de formularios.
abstract final class Validators {
  static final _email = RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$');

  static String? email(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Ingresa tu correo';
    if (!_email.hasMatch(t)) return 'Correo no válido';
    return null;
  }

  static String? password(String? v) {
    final t = v ?? '';
    if (t.isEmpty) return 'Ingresa tu contraseña';
    if (t.length < 6) return 'Mínimo 6 caracteres';
    return null;
  }

  static String? confirmar(String? v, String original) {
    if (v == null || v.isEmpty) return 'Confirma tu contraseña';
    if (v != original) return 'Las contraseñas no coinciden';
    return null;
  }

  static String? nombre(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Ingresa tu nombre';
    if (t.length < 3) return 'Mínimo 3 caracteres';
    return null;
  }

  static String? telefono(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Ingresa un teléfono';
    if (!RegExp(r'^\+?\d{3,15}$').hasMatch(t)) return 'Solo dígitos (3 a 15)';
    return null;
  }

  static String? requerido(String? v, [String campo = 'Este campo']) =>
      (v == null || v.trim().isEmpty) ? '$campo es obligatorio' : null;
}
