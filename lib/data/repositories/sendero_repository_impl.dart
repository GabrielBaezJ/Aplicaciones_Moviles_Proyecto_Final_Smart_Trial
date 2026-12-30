import '../../domain/entities/sendero.dart';
import '../../domain/repositories/sendero_repository.dart';
import '../datasources/assets/sendero_asset_datasource.dart';
import '../datasources/local/sendero_local_datasource.dart';
import '../datasources/remote/sendero_remote_datasource.dart';

/// Offline First: la UI siempre lee de SQLite; Firestore solo actualiza el caché local.
class SenderoRepositoryImpl implements SenderoRepository {
  SenderoRepositoryImpl(this._local, this._assets, this._remote);
  final SenderoLocalDataSource _local;
  final SenderoAssetDataSource _assets;
  final SenderoRemoteDataSource _remote;

  @override
  Future<void> inicializar() async {
    // Agrega los senderos incluidos en la app que falten en el teléfono, para que
    // los nuevos también aparezcan al actualizar una instalación anterior.
    final guardados = {for (final s in await _local.todos()) s.id};
    for (final s in await _assets.cargar()) {
      if (!guardados.contains(s.id)) await _local.upsertConservandoDescarga(s);
    }
  }

  @override
  Future<List<Sendero>> obtenerTodos() => _local.todos();

  @override
  Future<Sendero?> obtenerPorId(String id) => _local.porId(id);

  @override
  Future<void> marcarDescargado(String id, bool valor) => _local.marcarDescargado(id, valor);

  @override
  Future<int> sincronizarCatalogo() async {
    final remotos = await _remote.obtenerCatalogo();
    for (final s in remotos) {
      await _local.upsertConservandoDescarga(s);
    }
    return remotos.length;
  }

  @override
  Future<void> publicarCatalogoLocal() async => _remote.publicar(await _local.todos());
}
