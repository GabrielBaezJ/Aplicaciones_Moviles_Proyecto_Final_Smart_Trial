import 'package:uuid/uuid.dart';

import '../../domain/entities/contacto_emergencia.dart';
import '../../domain/entities/punto_geografico.dart';
import '../../domain/repositories/dispositivo_repositories.dart';
import '../../domain/repositories/emergencia_repository.dart';
import 'base_viewmodel.dart';

class EmergenciaViewModel extends BaseViewModel {
  EmergenciaViewModel(this._repo, this._ubicacion);
  final EmergenciaRepository _repo;
  final UbicacionRepository _ubicacion;

  List<ContactoEmergencia> contactos = [];
  PuntoGeografico? ubicacion;
  bool buscandoUbicacion = false;

  Future<void> cargar(String uid) async {
    await ejecutar(() async => contactos = await _repo.contactos(uid));
    refrescarUbicacion();
  }

  Future<void> refrescarUbicacion() async {
    buscandoUbicacion = true;
    notifyListeners();
    try {
      if (await _ubicacion.asegurarPermisos()) ubicacion = await _ubicacion.actual() ?? ubicacion;
    } catch (_) {}
    buscandoUbicacion = false;
    notifyListeners();
  }

  Future<void> agregar(String uid, String nombre, String telefono, String descripcion) async {
    await _repo.agregar(ContactoEmergencia(
      id: const Uuid().v4(),
      usuarioId: uid,
      nombre: nombre.trim(),
      telefono: telefono.trim(),
      descripcion: descripcion.trim(),
    ));
    contactos = await _repo.contactos(uid);
    notifyListeners();
  }

  Future<void> eliminar(String uid, String id) async {
    await _repo.eliminar(id);
    contactos = await _repo.contactos(uid);
    notifyListeners();
  }
}
