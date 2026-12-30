import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/clima_actual.dart';
import '../../domain/repositories/clima_repository.dart';
import '../datasources/local/preferencias_datasource.dart';
import '../datasources/remote/clima_remote_datasource.dart';

class ClimaRepositoryImpl implements ClimaRepository {
  ClimaRepositoryImpl(this._remote, this._prefs);
  final ClimaRemoteDataSource _remote;
  final PreferenciasDataSource _prefs;

  /// Un dato guardado por lugar (~10 m), para no mostrar el clima de otro sendero.
  String _clave(double lat, double lon) =>
      '${AppConstants.prefLastWeather}_${lat.toStringAsFixed(4)}_${lon.toStringAsFixed(4)}';

  @override
  Future<ClimaActual?> obtener(double lat, double lon) async {
    try {
      final c = await _remote.obtener(lat, lon);
      await _prefs.guardarString(
        _clave(lat, lon),
        jsonEncode({
          't': c.temperaturaC,
          'v': c.vientoKmh,
          'p': c.precipitacionMm,
          'c': c.codigo,
          'f': c.consultadoEn.millisecondsSinceEpoch,
        }),
      );
      return c;
    } catch (_) {
      final raw = _prefs.leerString(_clave(lat, lon));
      if (raw == null) return null;
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return ClimaActual(
        temperaturaC: (m['t'] as num).toDouble(),
        vientoKmh: (m['v'] as num).toDouble(),
        precipitacionMm: (m['p'] as num).toDouble(),
        codigo: (m['c'] as num).toInt(),
        consultadoEn: DateTime.fromMillisecondsSinceEpoch(m['f'] as int),
        desdeCache: true,
      );
    }
  }
}
