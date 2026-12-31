import 'package:intl/intl.dart';

/// Formateo de magnitudes para la interfaz.
abstract final class Fmt {
  static String distancia(double m) =>
      m < 1000 ? '${m.round()} m' : '${(m / 1000).toStringAsFixed(2)} km';

  static String km(double km) => '${km.toStringAsFixed(1)} km';

  static String duracion(int seg) {
    final h = seg ~/ 3600;
    final m = (seg % 3600) ~/ 60;
    final s = seg % 60;
    String d(int n) => n.toString().padLeft(2, '0');
    return h > 0 ? '${d(h)}:${d(m)}:${d(s)}' : '${d(m)}:${d(s)}';
  }

  static String duracionMin(int min) =>
      min >= 60 ? '${min ~/ 60} h ${min % 60} min' : '$min min';

  static String fecha(DateTime d) => DateFormat('dd/MM/yyyy HH:mm').format(d);

  static String hora(DateTime d) => DateFormat('HH:mm').format(d);

  static String altitud(double? m) => m == null ? '--' : '${m.round()} m';

  static String velocidad(double kmh) => '${kmh.toStringAsFixed(1)} km/h';

  static String coordenadas(double lat, double lon) =>
      '${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)}';

  static String cardinal(double grados) {
    const p = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
    return p[((grados % 360) / 45).round() % 8];
  }

  /// Igual que [cardinal] pero en palabras, para indicaciones: "noreste".
  static String direccion(double grados) {
    const p = ['norte', 'noreste', 'este', 'sureste', 'sur', 'suroeste', 'oeste', 'noroeste'];
    return p[((grados % 360) / 45).round() % 8];
  }
}
