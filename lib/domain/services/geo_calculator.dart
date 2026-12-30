import 'dart:math' as math;

import '../entities/punto_geografico.dart';

class CercaniaSendero {
  final double distanciaM;
  final PuntoGeografico puntoCercano;
  const CercaniaSendero(this.distanciaM, this.puntoCercano);
}

class LimitesGeo {
  final double minLat, maxLat, minLon, maxLon;
  const LimitesGeo(this.minLat, this.maxLat, this.minLon, this.maxLon);
}

/// Cálculos geográficos puros (sin dependencias de Flutter).
abstract final class GeoCalculator {
  static const double radioTierraM = 6371008.8;
  static double _rad(double g) => g * math.pi / 180;
  static double _deg(double r) => r * 180 / math.pi;

  static double haversine(double lat1, double lon1, double lat2, double lon2) {
    final sLat = math.sin(_rad(lat2 - lat1) / 2);
    final sLon = math.sin(_rad(lon2 - lon1) / 2);
    final a = sLat * sLat + math.cos(_rad(lat1)) * math.cos(_rad(lat2)) * sLon * sLon;
    return 2 * radioTierraM * math.asin(math.sqrt(a).clamp(0.0, 1.0));
  }

  static double distancia(PuntoGeografico a, PuntoGeografico b) =>
      haversine(a.latitud, a.longitud, b.latitud, b.longitud);

  static double distanciaTotal(List<PuntoGeografico> p) {
    var total = 0.0;
    for (var i = 1; i < p.length; i++) {
      total += distancia(p[i - 1], p[i]);
    }
    return total;
  }

  /// Rumbo inicial (0..360°) entre dos coordenadas.
  static double rumbo(double lat1, double lon1, double lat2, double lon2) {
    final p1 = _rad(lat1), p2 = _rad(lat2), dl = _rad(lon2 - lon1);
    final y = math.sin(dl) * math.cos(p2);
    final x = math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl);
    return (_deg(math.atan2(y, x)) + 360) % 360;
  }

  /// Desnivel positivo acumulado con histéresis para filtrar el ruido del GPS.
  static double desnivelPositivo(List<PuntoGeografico> p, {double umbral = 3}) {
    if (p.isEmpty) return 0;
    var ref = p.first.altitud;
    var ganancia = 0.0;
    for (final pt in p.skip(1)) {
      final d = pt.altitud - ref;
      if (d > umbral) {
        ganancia += d;
        ref = pt.altitud;
      } else if (d < -umbral) {
        ref = pt.altitud;
      }
    }
    return ganancia;
  }

  /// Desnivel negativo acumulado con el mismo filtro de ruido que la subida.
  static double desnivelNegativo(List<PuntoGeografico> p, {double umbral = 3}) {
    if (p.isEmpty) return 0;
    var ref = p.first.altitud;
    var perdida = 0.0;
    for (final pt in p.skip(1)) {
      final d = pt.altitud - ref;
      if (d < -umbral) {
        perdida -= d;
        ref = pt.altitud;
      } else if (d > umbral) {
        ref = pt.altitud;
      }
    }
    return perdida;
  }

  static ({double max, double min}) rangoAltitud(List<PuntoGeografico> p) {
    if (p.isEmpty) return (max: 0, min: 0);
    var mx = p.first.altitud, mn = p.first.altitud;
    for (final pt in p) {
      mx = math.max(mx, pt.altitud);
      mn = math.min(mn, pt.altitud);
    }
    return (max: mx, min: mn);
  }

  /// Distancia mínima de un punto a una polilínea (proyección local equirrectangular).
  static CercaniaSendero? cercania(
    PuntoGeografico p,
    List<PuntoGeografico> linea,
  ) {
    if (linea.isEmpty) return null;
    final cosLat = math.cos(_rad(p.latitud));
    double ax(PuntoGeografico q) =>
        _rad(q.longitud - p.longitud) * cosLat * radioTierraM;
    double ay(PuntoGeografico q) => _rad(q.latitud - p.latitud) * radioTierraM;

    var mejor = double.infinity;
    var bx = 0.0, by = 0.0;
    if (linea.length == 1) {
      bx = ax(linea.first);
      by = ay(linea.first);
      mejor = math.sqrt(bx * bx + by * by);
    }
    for (var i = 0; i < linea.length - 1; i++) {
      final x1 = ax(linea[i]), y1 = ay(linea[i]);
      final x2 = ax(linea[i + 1]), y2 = ay(linea[i + 1]);
      final dx = x2 - x1, dy = y2 - y1;
      final len2 = dx * dx + dy * dy;
      var t = len2 == 0 ? 0.0 : (-(x1 * dx + y1 * dy)) / len2;
      t = t.clamp(0.0, 1.0).toDouble();
      final cx = x1 + t * dx, cy = y1 + t * dy;
      final d = math.sqrt(cx * cx + cy * cy);
      if (d < mejor) {
        mejor = d;
        bx = cx;
        by = cy;
      }
    }
    final lat = p.latitud + _deg(by / radioTierraM);
    final lon =
        p.longitud +
        _deg(bx / (radioTierraM * (cosLat.abs() < 1e-9 ? 1e-9 : cosLat)));
    return CercaniaSendero(
      mejor,
      PuntoGeografico(
        latitud: lat,
        longitud: lon,
        altitud: p.altitud,
        tieneAltitud: p.tieneAltitud,
      ),
    );
  }

  /// Reduce la cantidad de puntos conservando el primero y el último.
  static List<PuntoGeografico> decimar(List<PuntoGeografico> p, int maxPuntos) {
    if (p.length <= maxPuntos || maxPuntos < 2) return p;
    final paso = (p.length - 1) / (maxPuntos - 1);
    return [for (var i = 0; i < maxPuntos; i++) p[(i * paso).round()]];
  }

  static LimitesGeo limites(List<PuntoGeografico> p) {
    var minLat = p.first.latitud, maxLat = minLat;
    var minLon = p.first.longitud, maxLon = minLon;
    for (final pt in p) {
      minLat = math.min(minLat, pt.latitud);
      maxLat = math.max(maxLat, pt.latitud);
      minLon = math.min(minLon, pt.longitud);
      maxLon = math.max(maxLon, pt.longitud);
    }
    return LimitesGeo(minLat, maxLat, minLon, maxLon);
  }
}
