import 'formatters.dart';

/// Textos y enlaces de los SMS. La app solo los prepara: la persona pulsa "Enviar".
abstract final class Sms {
  /// Abre la app de mensajes. Se codifica a mano para que los espacios no salgan como "+".
  static Uri uri(String texto, {String telefono = ''}) =>
      Uri(scheme: 'sms', path: telefono, query: 'body=${Uri.encodeComponent(texto)}');

  static String ubicacion(double lat, double lon) =>
      'Necesito ayuda. Estoy aquí: https://maps.google.com/?q='
      '${lat.toStringAsFixed(5)},${lon.toStringAsFixed(5)}';

  static String avisoSalida({
    required DateTime salida,
    String? sendero,
    String? provincia,
    int? duracionMin,
  }) {
    final lugar = sendero == null ? '(recorrido libre)' : 'en $sendero${provincia == null ? '' : ', $provincia'}';
    final duracion = duracionMin == null ? '' : ' Duración estimada: ${Fmt.duracionMin(duracionMin)}.';
    return 'Voy a hacer senderismo $lugar. Salgo a las ${Fmt.hora(salida)}.$duracion Te aviso cuando termine.';
  }
}
