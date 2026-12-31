import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pry_smartrial/data/models/puntos_codec.dart';
import 'package:pry_smartrial/data/models/sendero_model.dart';
import 'package:pry_smartrial/data/services/geo_format_service.dart';
import 'package:pry_smartrial/domain/entities/punto_geografico.dart';
import 'package:pry_smartrial/domain/services/geo_calculator.dart';
import 'package:pry_smartrial/presentation/widgets/organisms/elevation_profile.dart';

void main() {
  test('calcula el descenso acumulado con el filtro de ruido', () {
    const puntos = [
      PuntoGeografico(latitud: 0, longitud: 0, altitud: 100),
      PuntoGeografico(latitud: 0, longitud: 0.001, altitud: 110),
      PuntoGeografico(latitud: 0, longitud: 0.002, altitud: 90),
      PuntoGeografico(latitud: 0, longitud: 0.003, altitud: 94),
      PuntoGeografico(latitud: 0, longitud: 0.004, altitud: 70),
    ];

    expect(GeoCalculator.desnivelNegativo(puntos), 44);
  });

  test('marca como ausente la altitud faltante en GeoJSON', () {
    const geoJson = '''
      {
        "type": "FeatureCollection",
        "features": [{
          "type": "Feature",
          "properties": {
            "id": "sin-altitud",
            "nombre": "Sendero sin altitud"
          },
          "geometry": {
            "type": "LineString",
            "coordinates": [[-78.5, -0.2], [-78.4, -0.1]]
          }
        }]
      }
    ''';

    final sendero = GeoFormatService.senderosDesdeGeoJson(geoJson).single;

    expect(sendero.puntos.every((p) => !p.tieneAltitud), isTrue);
    expect(sendero.puntos.every((p) => p.altitud == 0), isTrue);
    final recuperado = GeoFormatService.senderosDesdeGeoJson(
      GeoFormatService.senderoAGeoJson(sendero),
    ).single;
    expect(recuperado.puntos.every((p) => !p.tieneAltitud), isTrue);
  });

  test('conserva disponibilidad y soporta el formato de puntos previo', () {
    const puntoSinAltitud = PuntoGeografico(
      latitud: -0.2,
      longitud: -78.5,
      tieneAltitud: false,
    );
    final codificados = PuntosCodec.desdeJson(
      PuntosCodec.aJson(const [puntoSinAltitud]),
    );
    final formatoPrevio = PuntosCodec.desdeJson('[[-0.2,-78.5,0]]');

    expect(codificados.single.tieneAltitud, isFalse);
    expect(formatoPrevio.single.tieneAltitud, isTrue);
  });

  test('conserva la ausencia de altitud al serializar un sendero remoto', () {
    final sendero = GeoFormatService.senderosDesdeGeoJson('''
      {
        "type": "FeatureCollection",
        "features": [{
          "type": "Feature",
          "properties": {"id": "sin-altitud", "nombre": "Sendero"},
          "geometry": {
            "type": "LineString",
            "coordinates": [[-78.5, -0.2], [-78.4, -0.1]]
          }
        }]
      }
    ''').single;

    final recuperado = SenderoModel.fromFirestore(
      sendero.id,
      SenderoModel.toFirestore(sendero),
    );

    expect(recuperado.puntos.every((p) => !p.tieneAltitud), isTrue);
  });

  testWidgets('muestra el estado vacío cuando el sendero no tiene altitud', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ElevationProfile(
            puntos: [
              PuntoGeografico(
                latitud: -0.2,
                longitud: -78.5,
                tieneAltitud: false,
              ),
              PuntoGeografico(
                latitud: -0.1,
                longitud: -78.4,
                tieneAltitud: false,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Sin datos de elevación'), findsOneWidget);
  });

  testWidgets('dibuja el perfil dentro de una lista desplazable', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: const [
              ElevationProfile(
                puntos: [
                  PuntoGeografico(latitud: -0.2, longitud: -78.5, altitud: 2900),
                  PuntoGeografico(latitud: -0.1, longitud: -78.4, altitud: 3100),
                ],
              ),
              Text('Contenido siguiente'),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Contenido siguiente'), findsOneWidget);
  });
}
