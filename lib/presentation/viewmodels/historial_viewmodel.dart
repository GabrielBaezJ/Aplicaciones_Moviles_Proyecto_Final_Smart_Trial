import '../../domain/entities/alerta.dart';
import '../../domain/entities/fotografia.dart';
import '../../domain/entities/recorrido.dart';
import '../../domain/repositories/dispositivo_repositories.dart';
import '../../domain/repositories/recorrido_repository.dart';
import 'base_viewmodel.dart';
import 'sync_viewmodel.dart';

class HistorialViewModel extends BaseViewModel {
  HistorialViewModel(this._repo, this._sync) {
    _version = _sync.version;
    _sync.addListener(_alSync);
  }
  final RecorridoRepository _repo;
  final SyncViewModel _sync;
  late int _version;
  String? _uid;

  List<Recorrido> recorridos = [];

  double get distanciaTotalM => recorridos.fold(0, (a, r) => a + r.distanciaM);
  int get tiempoTotalSeg => recorridos.fold(0, (a, r) => a + r.duracionSeg);

  Future<void> cargar(String usuarioId) {
    _uid = usuarioId;
    return ejecutar(() async => recorridos = await _repo.historial(usuarioId));
  }

  void _alSync() {
    if (_sync.version != _version) {
      _version = _sync.version;
      if (_uid != null) cargar(_uid!);
    }
  }

  Future<void> eliminar(String id) async {
    await _repo.eliminar(id);
    recorridos = recorridos.where((r) => r.id != id).toList();
    notifyListeners();
  }

  @override
  void dispose() {
    _sync.removeListener(_alSync);
    super.dispose();
  }
}

class RecorridoDetalleViewModel extends BaseViewModel {
  RecorridoDetalleViewModel(this._repo, this._archivos);
  final RecorridoRepository _repo;
  final ArchivoRepository _archivos;

  Recorrido? recorrido;
  List<Alerta> alertas = [];
  List<Fotografia> fotos = [];
  String? rutaExportada;

  Future<void> cargar(String id) => ejecutar(() async {
        recorrido = await _repo.detalle(id);
        alertas = await _repo.alertas(id);
        fotos = await _repo.fotos(id);
      });

  Future<void> exportarGpx() async {
    final r = recorrido;
    if (r == null) return;
    await ejecutar(() async => rutaExportada = await _archivos.exportarGpx(r, fotos));
  }
}
