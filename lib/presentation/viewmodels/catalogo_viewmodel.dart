import '../../domain/entities/sendero.dart';
import '../../domain/usecases/sendero_usecases.dart';
import 'base_viewmodel.dart';
import 'sync_viewmodel.dart';

class CatalogoViewModel extends BaseViewModel {
  CatalogoViewModel(this._obtener, this._sync) {
    _versionVista = _sync.version;
    _sync.addListener(_alCambiarSync);
    cargar();
  }

  final ObtenerSenderos _obtener;
  final SyncViewModel _sync;
  late int _versionVista;

  List<Sendero> _todos = [];
  Dificultad? filtro;
  String texto = '';

  List<Sendero> get senderos => _todos.where((s) {
        final okDif = filtro == null || s.dificultad == filtro;
        final q = texto.trim().toLowerCase();
        final okTxt = q.isEmpty ||
            s.nombre.toLowerCase().contains(q) ||
            s.provincia.toLowerCase().contains(q);
        return okDif && okTxt;
      }).toList();

  Future<void> cargar() => ejecutar(() async => _todos = await _obtener());

  void _alCambiarSync() {
    if (_sync.version != _versionVista) {
      _versionVista = _sync.version;
      cargar();
    }
  }

  void filtrar(Dificultad? d) {
    filtro = d;
    notifyListeners();
  }

  void buscar(String t) {
    texto = t;
    notifyListeners();
  }

  @override
  void dispose() {
    _sync.removeListener(_alCambiarSync);
    super.dispose();
  }
}
