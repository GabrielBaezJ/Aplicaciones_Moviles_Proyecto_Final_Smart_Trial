import 'punto_geografico.dart';

enum Dificultad { facil, moderado, dificil }

extension DificultadX on Dificultad {
  String get etiqueta => switch (this) {
        Dificultad.facil => 'Fácil',
        Dificultad.moderado => 'Moderado',
        Dificultad.dificil => 'Difícil',
      };

  static Dificultad desde(String? v) =>
      Dificultad.values.firstWhere((d) => d.name == v, orElse: () => Dificultad.moderado);
}

class Sendero {
  final String id;
  final String nombre;
  final String descripcion;
  final String provincia;
  final Dificultad dificultad;
  final double distanciaKm;
  final double desnivelPositivoM;
  final double altitudMaxM;
  final int duracionEstimadaMin;
  final List<PuntoGeografico> puntos;
  final bool descargado;

  const Sendero({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.provincia,
    required this.dificultad,
    required this.distanciaKm,
    required this.desnivelPositivoM,
    required this.altitudMaxM,
    required this.duracionEstimadaMin,
    required this.puntos,
    this.descargado = false,
  });

  PuntoGeografico get inicio => puntos.first;

  PuntoGeografico get centro {
    final lat = puntos.map((p) => p.latitud).reduce((a, b) => a + b) / puntos.length;
    final lon = puntos.map((p) => p.longitud).reduce((a, b) => a + b) / puntos.length;
    return PuntoGeografico(latitud: lat, longitud: lon, tieneAltitud: false);
  }

  Sendero copyWith({bool? descargado}) => Sendero(
        id: id,
        nombre: nombre,
        descripcion: descripcion,
        provincia: provincia,
        dificultad: dificultad,
        distanciaKm: distanciaKm,
        desnivelPositivoM: desnivelPositivoM,
        altitudMaxM: altitudMaxM,
        duracionEstimadaMin: duracionEstimadaMin,
        puntos: puntos,
        descargado: descargado ?? this.descargado,
      );
}
