import 'dart:convert';

import '../../domain/entities/punto_geografico.dart';

/// Serialización compacta con disponibilidad de altitud en JSON y Firestore.
abstract final class PuntosCodec {
  static String aJson(List<PuntoGeografico> pts) =>
      jsonEncode([for (final p in pts) [p.latitud, p.longitud, p.altitud, p.tieneAltitud]]);

  static List<PuntoGeografico> desdeJson(String raw) => [
        for (final e in (jsonDecode(raw) as List))
          PuntoGeografico(
            latitud: (e[0] as num).toDouble(),
            longitud: (e[1] as num).toDouble(),
            altitud: (e[2] as num).toDouble(),
            tieneAltitud: e.length > 3 ? e[3] as bool : true,
          )
      ];

  static List<double> aPlano(List<PuntoGeografico> pts) =>
      [for (final p in pts) ...[p.latitud, p.longitud, p.altitud]];

  static List<PuntoGeografico> desdePlano(
    List<dynamic> flat, {
    bool tieneAltitud = true,
  }) =>
      [
        for (var i = 0; i + 2 < flat.length; i += 3)
          PuntoGeografico(
            latitud: (flat[i] as num).toDouble(),
            longitud: (flat[i + 1] as num).toDouble(),
            altitud: (flat[i + 2] as num).toDouble(),
            tieneAltitud: tieneAltitud,
          )
      ];
}
