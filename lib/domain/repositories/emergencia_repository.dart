import '../entities/contacto_emergencia.dart';

abstract class EmergenciaRepository {
  Future<List<ContactoEmergencia>> contactos(String usuarioId);
  Future<void> agregar(ContactoEmergencia c);
  Future<void> eliminar(String id);
}
