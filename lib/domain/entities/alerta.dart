enum TipoAlerta { desviacion, inactividad }

class Alerta {
  final String id;
  final String recorridoId;
  final TipoAlerta tipo;
  final String mensaje;
  final double? latitud;
  final double? longitud;
  final double distanciaDesvioM;
  final DateTime fecha;
  const Alerta({
    required this.id,
    required this.recorridoId,
    required this.tipo,
    required this.mensaje,
    required this.fecha,
    this.latitud,
    this.longitud,
    this.distanciaDesvioM = 0,
  });
}
