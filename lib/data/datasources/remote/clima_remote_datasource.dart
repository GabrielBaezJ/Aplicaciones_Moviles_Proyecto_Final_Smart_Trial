import 'package:dio/dio.dart';

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/clima_actual.dart';

/// Consumo de API REST (Open-Meteo, gratuita y sin API key).
class ClimaRemoteDataSource {
  ClimaRemoteDataSource(this._dio);
  final Dio _dio;

  Future<ClimaActual> obtener(double lat, double lon) async {
    final r = await _dio.get<Map<String, dynamic>>(
      AppConstants.weatherBaseUrl,
      queryParameters: {
        'latitude': lat,
        'longitude': lon,
        'current': 'temperature_2m,precipitation,weather_code,wind_speed_10m',
        'timezone': 'auto',
      },
      options: Options(receiveTimeout: const Duration(seconds: 8), sendTimeout: const Duration(seconds: 8)),
    );
    final c = r.data!['current'] as Map<String, dynamic>;
    return ClimaActual(
      temperaturaC: (c['temperature_2m'] as num).toDouble(),
      vientoKmh: (c['wind_speed_10m'] as num).toDouble(),
      precipitacionMm: (c['precipitation'] as num).toDouble(),
      codigo: (c['weather_code'] as num).toInt(),
      consultadoEn: DateTime.now(),
    );
  }
}
