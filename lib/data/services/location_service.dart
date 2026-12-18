import 'package:geolocator/geolocator.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/posicion_gps.dart';
import '../../domain/entities/punto_geografico.dart';
import '../../domain/repositories/dispositivo_repositories.dart';

/// GPS mediante Geolocator (funciona sin Internet).
class LocationService implements UbicacionRepository {
  @override
  Future<bool> asegurarPermisos() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const PermisoFailure('El GPS está desactivado. Actívalo para continuar.');
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.deniedForever) {
      throw const PermisoFailure(
          'El permiso de ubicación está bloqueado. Habilítalo en Ajustes > Aplicaciones > Smart Trails.');
    }
    return p == LocationPermission.whileInUse || p == LocationPermission.always;
  }

  @override
  Stream<PosicionGps> seguir() {
    final settings = AndroidSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 3,
      intervalDuration: const Duration(seconds: 2),
      // Servicio en primer plano: sigue grabando con la pantalla apagada.
      foregroundNotificationConfig: const ForegroundNotificationConfig(
        notificationTitle: 'Smart Trails',
        notificationText: 'Registrando tu recorrido…',
        enableWakeLock: true,
        setOngoing: true,
      ),
    );
    return Geolocator.getPositionStream(locationSettings: settings).map(_aPosicion);
  }

  PosicionGps _aPosicion(Position p) => PosicionGps(
        punto: PuntoGeografico(
          latitud: p.latitude,
          longitud: p.longitude,
          altitud: p.altitude,
          tiempo: p.timestamp,
        ),
        precisionM: p.accuracy,
        velocidadMs: p.speed < 0 ? 0 : p.speed,
      );

  @override
  Future<PuntoGeografico?> actual() async {
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return _aPosicion(p).punto;
    } catch (_) {
      try {
        final p = await Geolocator.getLastKnownPosition();
        return p == null ? null : _aPosicion(p).punto;
      } catch (_) {
        return null;
      }
    }
  }
}
