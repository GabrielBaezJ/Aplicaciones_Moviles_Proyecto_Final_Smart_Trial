import '../entities/ficha_medica.dart';

/// La ficha se guarda solo en el teléfono, separada por usuario.
abstract class FichaMedicaRepository {
  FichaMedica leer(String usuarioId);
  Future<void> guardar(String usuarioId, FichaMedica ficha);
}
