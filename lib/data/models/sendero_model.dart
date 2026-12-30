import '../../domain/entities/sendero.dart';
import 'puntos_codec.dart';

abstract final class SenderoModel {
  static Map<String, Object?> toMap(Sendero s, {bool? descargado}) => {
        'id': s.id,
        'nombre': s.nombre,
        'descripcion': s.descripcion,
        'provincia': s.provincia,
        'dificultad': s.dificultad.name,
        'distancia_km': s.distanciaKm,
        'desnivel_m': s.desnivelPositivoM,
        'altitud_max': s.altitudMaxM,
        'duracion_min': s.duracionEstimadaMin,
        'puntos': PuntosCodec.aJson(s.puntos),
        'descargado': (descargado ?? s.descargado) ? 1 : 0,
      };

  static Sendero fromMap(Map<String, Object?> m) => Sendero(
        id: m['id'] as String,
        nombre: m['nombre'] as String,
        descripcion: (m['descripcion'] as String?) ?? '',
        provincia: (m['provincia'] as String?) ?? '',
        dificultad: DificultadX.desde(m['dificultad'] as String?),
        distanciaKm: (m['distancia_km'] as num?)?.toDouble() ?? 0,
        desnivelPositivoM: (m['desnivel_m'] as num?)?.toDouble() ?? 0,
        altitudMaxM: (m['altitud_max'] as num?)?.toDouble() ?? 0,
        duracionEstimadaMin: (m['duracion_min'] as num?)?.toInt() ?? 0,
        puntos: PuntosCodec.desdeJson(m['puntos'] as String),
        descargado: (m['descargado'] as int? ?? 0) == 1,
      );

  static Map<String, dynamic> toFirestore(Sendero s) => {
        'nombre': s.nombre,
        'descripcion': s.descripcion,
        'provincia': s.provincia,
        'dificultad': s.dificultad.name,
        'distanciaKm': s.distanciaKm,
        'desnivelPositivoM': s.desnivelPositivoM,
        'altitudMaxM': s.altitudMaxM,
        'duracionEstimadaMin': s.duracionEstimadaMin,
        'puntos': PuntosCodec.aPlano(s.puntos),
        'tieneElevacion': s.puntos.isNotEmpty && s.puntos.every((p) => p.tieneAltitud),
      };

  static Sendero fromFirestore(String id, Map<String, dynamic> d) => Sendero(
        id: id,
        nombre: d['nombre'] as String? ?? id,
        descripcion: d['descripcion'] as String? ?? '',
        provincia: d['provincia'] as String? ?? '',
        dificultad: DificultadX.desde(d['dificultad'] as String?),
        distanciaKm: (d['distanciaKm'] as num?)?.toDouble() ?? 0,
        desnivelPositivoM: (d['desnivelPositivoM'] as num?)?.toDouble() ?? 0,
        altitudMaxM: (d['altitudMaxM'] as num?)?.toDouble() ?? 0,
        duracionEstimadaMin: (d['duracionEstimadaMin'] as num?)?.toInt() ?? 0,
        puntos: PuntosCodec.desdePlano(
          (d['puntos'] as List?) ?? const [],
          tieneAltitud: d['tieneElevacion'] as bool? ?? true,
        ),
      );
}
