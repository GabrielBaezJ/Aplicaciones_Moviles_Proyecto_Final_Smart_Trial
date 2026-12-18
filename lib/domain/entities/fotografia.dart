class Fotografia {
  final String id;
  final String recorridoId;
  final String rutaLocal;
  final double? latitud;
  final double? longitud;
  final double? altitud;
  final DateTime fecha;
  final String nota;
  const Fotografia({
    required this.id,
    required this.recorridoId,
    required this.rutaLocal,
    required this.fecha,
    this.latitud,
    this.longitud,
    this.altitud,
    this.nota = '',
  });
}
