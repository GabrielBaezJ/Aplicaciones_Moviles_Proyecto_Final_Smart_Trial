class PuntoGeografico {
  final double latitud;
  final double longitud;
  final double altitud;
  final DateTime? tiempo;
  const PuntoGeografico({
    required this.latitud,
    required this.longitud,
    this.altitud = 0,
    this.tiempo,
  });
}
