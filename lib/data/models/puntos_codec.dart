import 'dart:convert';
import '../../domain/entities/punto_geografico.dart';

/// Serialización compacta de puntos: [[lat,lon,alt],...] (JSON) o lista plana (Firestore).
abstract final class PuntosCodec {
  static String aJson(List<PuntoGeografico> pts) =>
      jsonEncode([for (final p in pts) [p.latitud, p.longitud, p.altitud]]);

  static List<PuntoGeografico> desdeJson(String raw) => [
        for (final e in (jsonDecode(raw) as List))
          PuntoGeografico(
            latitud: (e[0] as num).toDouble(),
            longitud: (e[1] as num).toDouble(),
            altitud: (e[2] as num).toDouble(),
          )
      ];

  static List<double> aPlano(List<PuntoGeografico> pts) =>
      [for (final p in pts) ...[p.latitud, p.longitud, p.altitud]];

  static List<PuntoGeografico> desdePlano(List<dynamic> flat) => [
        for (var i = 0; i + 2 < flat.length; i += 3)
          PuntoGeografico(
            latitud: (flat[i] as num).toDouble(),
            longitud: (flat[i + 1] as num).toDouble(),
            altitud: (flat[i + 2] as num).toDouble(),
          )
      ];
}
