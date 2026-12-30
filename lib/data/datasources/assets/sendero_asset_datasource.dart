import 'package:flutter/services.dart' show rootBundle;

import '../../../domain/entities/sendero.dart';
import '../../services/geo_format_service.dart';

/// Catálogo inicial embebido en la APK (GeoJSON) para funcionar desde el primer uso sin Internet.
class SenderoAssetDataSource {
  static const archivos = [
    'assets/senderos/limpiopungo.geojson',
    'assets/senderos/pasochoa.geojson',
    'assets/senderos/rucu_pichincha.geojson',
    'assets/senderos/chaupitena.geojson',
    'assets/senderos/chaquinan.geojson',
    'assets/senderos/ilalo.geojson',
    'assets/senderos/ruminahui.geojson',
  ];

  Future<List<Sendero>> cargar() async {
    final lista = <Sendero>[];
    for (final a in archivos) {
      lista.addAll(GeoFormatService.senderosDesdeGeoJson(await rootBundle.loadString(a)));
    }
    return lista;
  }
}
