import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/failures.dart';
import '../../../domain/entities/usuario.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._auth, this._firestore);
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Usuario? _mapear(User? u) => u == null
      ? null
      : Usuario(
          uid: u.uid,
          nombre: u.displayName ?? (u.email ?? 'Excursionista').split('@').first,
          email: u.email ?? '',
        );

  Stream<Usuario?> get cambios => _auth.authStateChanges().map(_mapear);
  Usuario? get actual => _mapear(_auth.currentUser);

  Future<Usuario> iniciarSesion(String email, String password) async {
    try {
      final c = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return _mapear(c.user)!;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mensaje(e.code));
    }
  }

  Future<Usuario> registrar(String nombre, String email, String password) async {
    try {
      final c = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await c.user!.updateDisplayName(nombre);
      try {
        await _firestore.collection('usuarios').doc(c.user!.uid).set({
          'nombre': nombre,
          'email': email,
          'creado': FieldValue.serverTimestamp(),
        });
      } catch (_) {/* perfil remoto opcional */}
      return Usuario(uid: c.user!.uid, nombre: nombre, email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mensaje(e.code));
    }
  }

  Future<void> cerrarSesion() => _auth.signOut();

  /// Envía por correo el enlace para crear una contraseña nueva.
  Future<void> recuperarContrasena(String email) async {
    try {
      await _auth.setLanguageCode('es');
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Misma respuesta exista o no la cuenta, para no revelar quién está registrado.
      if (e.code == 'user-not-found') return;
      throw AuthFailure(e.code == 'network-request-failed'
          ? 'Sin conexión. Para recuperar la contraseña necesitas Internet.'
          : _mensaje(e.code));
    }
  }

  String _mensaje(String code) => switch (code) {
        'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Correo o contraseña incorrectos.',
        'invalid-email' => 'El correo no es válido.',
        'email-already-in-use' => 'Ese correo ya está registrado.',
        'weak-password' => 'La contraseña es muy débil (mínimo 6 caracteres).',
        'network-request-failed' => 'Sin conexión. El primer inicio de sesión requiere Internet.',
        'too-many-requests' => 'Demasiados intentos. Espera unos minutos.',
        'user-disabled' => 'Tu cuenta está deshabilitada.',
        _ => 'No se pudo completar la autenticación ($code).',
      };
}
