import '../../domain/entities/ficha_medica.dart';
import '../../domain/repositories/ficha_medica_repository.dart';
import 'base_viewmodel.dart';

class FichaMedicaViewModel extends BaseViewModel {
  FichaMedicaViewModel(this._repo);
  final FichaMedicaRepository _repo;

  FichaMedica leer(String uid) => _repo.leer(uid);

  Future<void> guardar(String uid, FichaMedica ficha) async {
    await _repo.guardar(uid, ficha);
    notifyListeners();
  }
}
