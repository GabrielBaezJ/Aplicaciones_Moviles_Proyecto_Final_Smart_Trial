import '../../domain/repositories/ajustes_repository.dart';
import 'base_viewmodel.dart';

class AjustesViewModel extends BaseViewModel {
  AjustesViewModel(this._repo) : umbralDesvioM = _repo.umbralDesvioM();
  final AjustesRepository _repo;
  double umbralDesvioM;

  Future<void> cambiarUmbral(double m) async {
    umbralDesvioM = m;
    notifyListeners();
    await _repo.guardarUmbralDesvio(m);
  }
}
