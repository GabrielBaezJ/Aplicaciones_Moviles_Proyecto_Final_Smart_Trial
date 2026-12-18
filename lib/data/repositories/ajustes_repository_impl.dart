import '../../core/constants/app_constants.dart';
import '../../domain/repositories/ajustes_repository.dart';
import '../datasources/local/preferencias_datasource.dart';

class AjustesRepositoryImpl implements AjustesRepository {
  AjustesRepositoryImpl(this._prefs);
  final PreferenciasDataSource _prefs;

  @override
  double umbralDesvioM() =>
      _prefs.leerDouble(AppConstants.prefDeviation) ?? AppConstants.defaultDeviationThresholdM;

  @override
  Future<void> guardarUmbralDesvio(double m) async => _prefs.guardarDouble(AppConstants.prefDeviation, m);

  @override
  DateTime? ultimaSincronizacion() {
    final ms = _prefs.leerInt(AppConstants.prefLastSync);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  Future<void> guardarUltimaSincronizacion(DateTime f) async =>
      _prefs.guardarInt(AppConstants.prefLastSync, f.millisecondsSinceEpoch);
}
