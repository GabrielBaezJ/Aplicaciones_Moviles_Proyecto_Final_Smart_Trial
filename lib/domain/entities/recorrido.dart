import 'punto_geografico.dart';

class Recorrido {
  final String id;
  final String usuarioId;
  final String? senderoId;
  final String senderoNombre;
  final DateTime inicio;
  final DateTime? fin;
  final double distanciaM;
  final int duracionSeg;
  final double altitudMax;
  final double altitudMin;
  final double desnivelPositivo;
  final List<PuntoGeografico> puntos;
  final bool sincronizado;

  const Recorrido({
    required this.id,
    required this.usuarioId,
    required this.senderoNombre,
    required this.inicio,
    this.senderoId,
    this.fin,
    this.distanciaM = 0,
    this.duracionSeg = 0,
    this.altitudMax = 0,
    this.altitudMin = 0,
    this.desnivelPositivo = 0,
    this.puntos = const [],
    this.sincronizado = false,
  });

  double get velocidadMediaKmh => duracionSeg > 0 ? distanciaM / duracionSeg * 3.6 : 0;

  Recorrido copyWith({List<PuntoGeografico>? puntos, bool? sincronizado}) => Recorrido(
        id: id,
        usuarioId: usuarioId,
        senderoId: senderoId,
        senderoNombre: senderoNombre,
        inicio: inicio,
        fin: fin,
        distanciaM: distanciaM,
        duracionSeg: duracionSeg,
        altitudMax: altitudMax,
        altitudMin: altitudMin,
        desnivelPositivo: desnivelPositivo,
        puntos: puntos ?? this.puntos,
        sincronizado: sincronizado ?? this.sincronizado,
      );
}
