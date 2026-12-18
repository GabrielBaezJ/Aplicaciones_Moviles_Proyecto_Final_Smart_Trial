import '../../domain/entities/contacto_emergencia.dart';
import '../../domain/repositories/emergencia_repository.dart';
import '../datasources/local/emergencia_local_datasource.dart';

class EmergenciaRepositoryImpl implements EmergenciaRepository {
  EmergenciaRepositoryImpl(this._local);
  final EmergenciaLocalDataSource _local;

  @override
  Future<List<ContactoEmergencia>> contactos(String uid) => _local.contactos(uid);
  @override
  Future<void> agregar(ContactoEmergencia c) => _local.insertar(c);
  @override
  Future<void> eliminar(String id) => _local.eliminar(id);
}
