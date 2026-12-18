class ClimaActual {
  final double temperaturaC;
  final double vientoKmh;
  final double precipitacionMm;
  final int codigo;
  final DateTime consultadoEn;
  final bool desdeCache;
  const ClimaActual({
    required this.temperaturaC,
    required this.vientoKmh,
    required this.precipitacionMm,
    required this.codigo,
    required this.consultadoEn,
    this.desdeCache = false,
  });

  /// Códigos WMO simplificados.
  String get descripcion {
    if (codigo == 0) return 'Despejado';
    if (codigo <= 3) return 'Parcialmente nublado';
    if (codigo <= 48) return 'Niebla';
    if (codigo <= 67) return 'Lluvia';
    if (codigo <= 77) return 'Nieve';
    if (codigo <= 82) return 'Chubascos';
    return 'Tormenta';
  }

  ClimaActual comoCache() => ClimaActual(
        temperaturaC: temperaturaC,
        vientoKmh: vientoKmh,
        precipitacionMm: precipitacionMm,
        codigo: codigo,
        consultadoEn: consultadoEn,
        desdeCache: true,
      );
}
