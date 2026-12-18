import '../../domain/entities/alerta.dart';
import '../../domain/entities/fotografia.dart';
import '../../domain/entities/punto_geografico.dart';
import '../../domain/entities/recorrido.dart';
import 'puntos_codec.dart';

abstract final class RecorridoModel {
  static Map<String, Object?> toMap(Recorrido r, {required String estado}) => {
        'id': r.id,
        'usuario_id': r.usuarioId,
        'sendero_id': r.senderoId,
        'sendero_nombre': r.senderoNombre,
        'inicio': r.inicio.millisecondsSinceEpoch,
        'fin': r.fin?.millisecondsSinceEpoch,
        'distancia_m': r.distanciaM,
        'duracion_s': r.duracionSeg,
        'alt_max': r.altitudMax,
        'alt_min': r.altitudMin,
        'desnivel_pos': r.desnivelPositivo,
        'estado': estado,
        'sincronizado': r.sincronizado ? 1 : 0,
      };

  static Recorrido fromMap(Map<String, Object?> m, {List<PuntoGeografico> puntos = const []}) =>
      Recorrido(
        id: m['id'] as String,
        usuarioId: m['usuario_id'] as String,
        senderoId: m['sendero_id'] as String?,
        senderoNombre: (m['sendero_nombre'] as String?) ?? 'Recorrido libre',
        inicio: DateTime.fromMillisecondsSinceEpoch(m['inicio'] as int),
        fin: m['fin'] == null ? null : DateTime.fromMillisecondsSinceEpoch(m['fin'] as int),
        distanciaM: (m['distancia_m'] as num?)?.toDouble() ?? 0,
        duracionSeg: (m['duracion_s'] as num?)?.toInt() ?? 0,
        altitudMax: (m['alt_max'] as num?)?.toDouble() ?? 0,
        altitudMin: (m['alt_min'] as num?)?.toDouble() ?? 0,
        desnivelPositivo: (m['desnivel_pos'] as num?)?.toDouble() ?? 0,
        sincronizado: (m['sincronizado'] as int? ?? 0) == 1,
        puntos: puntos,
      );

  static Map<String, Object?> alertaToMap(Alerta a) => {
        'id': a.id,
        'recorrido_id': a.recorridoId,
        'tipo': a.tipo.name,
        'mensaje': a.mensaje,
        'lat': a.latitud,
        'lon': a.longitud,
        'distancia_desvio': a.distanciaDesvioM,
        'fecha': a.fecha.millisecondsSinceEpoch,
      };

  static Alerta alertaFromMap(Map<String, Object?> m) => Alerta(
        id: m['id'] as String,
        recorridoId: m['recorrido_id'] as String,
        tipo: TipoAlerta.values.firstWhere((t) => t.name == m['tipo'], orElse: () => TipoAlerta.desviacion),
        mensaje: (m['mensaje'] as String?) ?? '',
        latitud: (m['lat'] as num?)?.toDouble(),
        longitud: (m['lon'] as num?)?.toDouble(),
        distanciaDesvioM: (m['distancia_desvio'] as num?)?.toDouble() ?? 0,
        fecha: DateTime.fromMillisecondsSinceEpoch(m['fecha'] as int),
      );

  static Map<String, Object?> fotoToMap(Fotografia f) => {
        'id': f.id,
        'recorrido_id': f.recorridoId,
        'ruta_local': f.rutaLocal,
        'lat': f.latitud,
        'lon': f.longitud,
        'alt': f.altitud,
        'fecha': f.fecha.millisecondsSinceEpoch,
        'nota': f.nota,
      };

  static Fotografia fotoFromMap(Map<String, Object?> m) => Fotografia(
        id: m['id'] as String,
        recorridoId: m['recorrido_id'] as String,
        rutaLocal: m['ruta_local'] as String,
        latitud: (m['lat'] as num?)?.toDouble(),
        longitud: (m['lon'] as num?)?.toDouble(),
        altitud: (m['alt'] as num?)?.toDouble(),
        fecha: DateTime.fromMillisecondsSinceEpoch(m['fecha'] as int),
        nota: (m['nota'] as String?) ?? '',
      );

  static Map<String, dynamic> toFirestore(Recorrido r, List<Alerta> alertas, List<PuntoGeografico> puntos) => {
        'id': r.id,
        'usuarioId': r.usuarioId,
        'senderoId': r.senderoId,
        'senderoNombre': r.senderoNombre,
        'inicio': r.inicio.millisecondsSinceEpoch,
        'fin': r.fin?.millisecondsSinceEpoch,
        'distanciaM': r.distanciaM,
        'duracionSeg': r.duracionSeg,
        'altitudMax': r.altitudMax,
        'altitudMin': r.altitudMin,
        'desnivelPositivo': r.desnivelPositivo,
        'puntos': PuntosCodec.aPlano(puntos),
        'alertas': [
          for (final a in alertas)
            {
              'tipo': a.tipo.name,
              'mensaje': a.mensaje,
              'lat': a.latitud,
              'lon': a.longitud,
              'fecha': a.fecha.millisecondsSinceEpoch,
            }
        ],
      };
}
