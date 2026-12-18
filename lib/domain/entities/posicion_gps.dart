import 'punto_geografico.dart';

/// Lectura del GPS con su calidad.
class PosicionGps {
  final PuntoGeografico punto;
  final double precisionM;
  final double velocidadMs;
  const PosicionGps({required this.punto, required this.precisionM, required this.velocidadMs});
}

/// Muestra del detector de movimiento (acelerómetro).
class MuestraMovimiento {
  final bool enMovimiento;
  final int pasos;
  const MuestraMovimiento({required this.enMovimiento, required this.pasos});
}
