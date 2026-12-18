import 'dart:async';

import 'package:maplibre_gl/maplibre_gl.dart' as ml;

import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/sendero.dart';
import '../../domain/repositories/dispositivo_repositories.dart';
import '../../domain/services/geo_calculator.dart';

/// Descarga de mapas offline con MapLibre (región = caja del sendero + margen).
/// Todo el uso de maplibre_gl para descargas está aislado en esta clase.
class OfflineMapService implements MapaOfflineRepository {
  @override
  Future<void> descargarRegion(Sendero s, void Function(double) onProgreso) async {
    final l = GeoCalculator.limites(s.puntos);
    const margen = 0.01; // ~1.1 km
    final definicion = ml.OfflineRegionDefinition(
      bounds: ml.LatLngBounds(
        southwest: ml.LatLng(l.minLat - margen, l.minLon - margen),
        northeast: ml.LatLng(l.maxLat + margen, l.maxLon + margen),
      ),
      mapStyleUrl: AppConstants.mapStyleUrl,
      minZoom: AppConstants.offlineMinZoom,
      maxZoom: AppConstants.offlineMaxZoom,
    );

    final completer = Completer<void>();
    try {
      await ml.downloadOfflineRegion(
        definicion,
        metadata: {'senderoId': s.id, 'nombre': s.nombre},
        onEvent: (status) {
          if (status is ml.InProgress) {
            final p = status.progress;
            onProgreso((p > 1 ? p / 100 : p).clamp(0.0, 1.0).toDouble());
          } else if (status is ml.Success) {
            onProgreso(1);
            if (!completer.isCompleted) completer.complete();
          } else if (status is ml.Error) {
            if (!completer.isCompleted) {
              completer.completeError(
                  const SinConexionFailure('No se pudo descargar el mapa. Verifica tu conexión.'));
            }
          }
        },
      );
    } catch (_) {
      throw const SinConexionFailure('No se pudo iniciar la descarga del mapa. Verifica tu conexión.');
    }
    await completer.future.timeout(
      const Duration(minutes: 15),
      onTimeout: () => throw const SinConexionFailure('La descarga tardó demasiado. Intenta con mejor señal.'),
    );
  }

  @override
  Future<void> eliminarRegion(String senderoId) async {
    try {
      final regiones = await ml.getListOfRegions();
      for (final r in regiones) {
        if (r.metadata['senderoId'] == senderoId) await ml.deleteOfflineRegion(r.id);
      }
    } catch (_) {/* si no existe la región no pasa nada */}
  }
}
