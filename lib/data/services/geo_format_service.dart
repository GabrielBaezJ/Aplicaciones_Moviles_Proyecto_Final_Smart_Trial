import 'dart:convert';

import '../../domain/entities/fotografia.dart';
import '../../domain/entities/punto_geografico.dart';
import '../../domain/entities/recorrido.dart';
import '../../domain/entities/sendero.dart';
import '../../domain/services/geo_calculator.dart';

/// Lectura/escritura de formatos geográficos estándar: GeoJSON y GPX.
abstract final class GeoFormatService {
  // ---------- GeoJSON ----------
  static List<Sendero> senderosDesdeGeoJson(String raw) {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final features = (data['features'] as List).cast<Map<String, dynamic>>();
    return features.map(_featureASendero).toList();
  }

  static Sendero _featureASendero(Map<String, dynamic> f) {
    final props = (f['properties'] as Map).cast<String, dynamic>();
    final coords = (f['geometry'] as Map)['coordinates'] as List;
    final puntos = [for (final c in coords) _puntoDesdeGeoJson(c as List)];
    final rango = GeoCalculator.rangoAltitud(puntos);
    return Sendero(
      id: props['id'] as String,
      nombre: props['nombre'] as String,
      descripcion: (props['descripcion'] as String?) ?? '',
      provincia: (props['provincia'] as String?) ?? '',
      dificultad: DificultadX.desde(props['dificultad'] as String?),
      distanciaKm: GeoCalculator.distanciaTotal(puntos) / 1000,
      desnivelPositivoM: GeoCalculator.desnivelPositivo(puntos),
      altitudMaxM: rango.max,
      duracionEstimadaMin: (props['duracion_min'] as num?)?.toInt() ?? 60,
      puntos: puntos,
    );
  }

  static PuntoGeografico _puntoDesdeGeoJson(List coordenada) {
    final tieneAltitud = coordenada.length > 2 && coordenada[2] is num;
    return PuntoGeografico(
      longitud: (coordenada[0] as num).toDouble(),
      latitud: (coordenada[1] as num).toDouble(),
      altitud: tieneAltitud ? (coordenada[2] as num).toDouble() : 0,
      tieneAltitud: tieneAltitud,
    );
  }

  static String senderoAGeoJson(Sendero s) => jsonEncode({
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'properties': {
              'id': s.id,
              'nombre': s.nombre,
              'descripcion': s.descripcion,
              'provincia': s.provincia,
              'dificultad': s.dificultad.name,
              'duracion_min': s.duracionEstimadaMin,
            },
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                for (final p in s.puntos)
                  p.tieneAltitud
                      ? [p.longitud, p.latitud, p.altitud]
                      : [p.longitud, p.latitud],
              ],
            },
          }
        ],
      });

  // ---------- GPX ----------
  static String _esc(String t) => t
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  static String recorridoAGpx(Recorrido r, List<Fotografia> fotos) {
    final b = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln('<gpx version="1.1" creator="Smart Trails" xmlns="http://www.topografix.com/GPX/1/1">');
    for (final f in fotos.where((f) => f.latitud != null && f.longitud != null)) {
      b.writeln('  <wpt lat="${f.latitud}" lon="${f.longitud}">'
          '<ele>${f.altitud ?? 0}</ele><name>Foto</name><desc>${_esc(f.nota)}</desc></wpt>');
    }
    b
      ..writeln('  <trk><name>${_esc(r.senderoNombre)}</name><trkseg>');
    for (final p in r.puntos) {
      final t = p.tiempo == null ? '' : '<time>${p.tiempo!.toUtc().toIso8601String()}</time>';
      b.writeln('    <trkpt lat="${p.latitud}" lon="${p.longitud}"><ele>${p.altitud}</ele>$t</trkpt>');
    }
    b
      ..writeln('  </trkseg></trk>')
      ..writeln('</gpx>');
    return b.toString();
  }
}
