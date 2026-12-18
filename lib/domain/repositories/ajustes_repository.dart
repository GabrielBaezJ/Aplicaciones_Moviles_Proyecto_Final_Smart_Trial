abstract class AjustesRepository {
  double umbralDesvioM();
  Future<void> guardarUmbralDesvio(double metros);
  DateTime? ultimaSincronizacion();
  Future<void> guardarUltimaSincronizacion(DateTime fecha);
}
