import '../entities/punto_geografico.dart';
import '../entities/sendero.dart';
import '../services/geo_calculator.dart';

class EvaluacionDesviacion {
  final double distanciaM;
  final bool fueraDeSendero;
  final PuntoGeografico puntoCercano;
  final double rumboHaciaSendero;
  const EvaluacionDesviacion({
    required this.distanciaM,
    required this.fueraDeSendero,
    required this.puntoCercano,
    required this.rumboHaciaSendero,
  });
}

/// Regla de negocio: ¿el excursionista se alejó más de [umbralM] del sendero?
class EvaluarDesviacion {
  EvaluacionDesviacion? call({
    required PuntoGeografico posicion,
    required Sendero sendero,
    required double umbralM,
  }) {
    final c = GeoCalculator.cercania(posicion, sendero.puntos);
    if (c == null) return null;
    return EvaluacionDesviacion(
      distanciaM: c.distanciaM,
      fueraDeSendero: c.distanciaM > umbralM,
      puntoCercano: c.puntoCercano,
      rumboHaciaSendero: GeoCalculator.rumbo(
        posicion.latitud,
        posicion.longitud,
        c.puntoCercano.latitud,
        c.puntoCercano.longitud,
      ),
    );
  }
}

class EstadisticasRecorrido {
  final double distanciaM;
  final double altitudMax;
  final double altitudMin;
  final double desnivelPositivo;
  const EstadisticasRecorrido(this.distanciaM, this.altitudMax, this.altitudMin, this.desnivelPositivo);
}

class CalcularEstadisticas {
  EstadisticasRecorrido call(List<PuntoGeografico> puntos) {
    final r = GeoCalculator.rangoAltitud(puntos);
    return EstadisticasRecorrido(
      GeoCalculator.distanciaTotal(puntos),
      r.max,
      r.min,
      GeoCalculator.desnivelPositivo(puntos),
    );
  }
}
