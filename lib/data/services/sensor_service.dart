import 'dart:async';
import 'dart:math' as math;

import 'package:sensors_plus/sensors_plus.dart';

import '../../domain/entities/posicion_gps.dart';
import '../../domain/repositories/dispositivo_repositories.dart';

/// Brújula digital (magnetómetro + acelerómetro) y detector de movimiento.
class SensorService implements SensoresRepository {
  @override
  Stream<double> rumbo() {
    final ctrl = StreamController<double>();
    StreamSubscription<AccelerometerEvent>? sa;
    StreamSubscription<MagnetometerEvent>? sm;
    AccelerometerEvent? a;
    double sinS = 0, cosS = 0;
    var inicial = true;

    ctrl.onListen = () {
      sa = accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen((e) => a = e);
      sm = magnetometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen((m) {
        final g = a;
        if (g == null) return;
        // Compensación por inclinación (equivalente a SensorManager.getRotationMatrix).
        final hx = m.y * g.z - m.z * g.y;
        final hy = m.z * g.x - m.x * g.z;
        final hz = m.x * g.y - m.y * g.x;
        final normH = math.sqrt(hx * hx + hy * hy + hz * hz);
        final normA = math.sqrt(g.x * g.x + g.y * g.y + g.z * g.z);
        if (normH < 0.1 || normA == 0) return;
        final hxn = hx / normH, hyn = hy / normH, hzn = hz / normH;
        final ax = g.x / normA, az = g.z / normA;
        final my = az * hxn - ax * hzn;
        final az0 = math.atan2(hyn, my); // azimut en radianes
        // Filtro paso bajo sobre seno/coseno para evitar saltos en 0°/360°.
        if (inicial) {
          sinS = math.sin(az0);
          cosS = math.cos(az0);
          inicial = false;
        } else {
          sinS += 0.15 * (math.sin(az0) - sinS);
          cosS += 0.15 * (math.cos(az0) - cosS);
        }
        ctrl.add(((math.atan2(sinS, cosS) * 180 / math.pi) + 360) % 360);
      });
    };
    ctrl.onCancel = () async {
      await sa?.cancel();
      await sm?.cancel();
    };
    return ctrl.stream;
  }

  @override
  Stream<MuestraMovimiento> movimiento() async* {
    var pasos = 0;
    var alto = false;
    var ultimoPaso = DateTime.fromMillisecondsSinceEpoch(0);
    var ultimoMov = DateTime.now();
    var ultimaEmision = DateTime.fromMillisecondsSinceEpoch(0);

    await for (final e in accelerometerEventStream(samplingPeriod: SensorInterval.normalInterval)) {
      final ahora = DateTime.now();
      final m = math.sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
      if (m > 11.0 && !alto && ahora.difference(ultimoPaso).inMilliseconds > 300) {
        pasos++;
        ultimoPaso = ahora;
        alto = true;
      } else if (m < 10.2) {
        alto = false;
      }
      if ((m - 9.81).abs() > 0.9) ultimoMov = ahora;
      if (ahora.difference(ultimaEmision).inSeconds >= 1) {
        ultimaEmision = ahora;
        yield MuestraMovimiento(
          enMovimiento: ahora.difference(ultimoMov).inSeconds < 5,
          pasos: pasos,
        );
      }
    }
  }
}
