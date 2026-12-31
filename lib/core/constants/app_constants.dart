/// Constantes globales de Smart Trails.
abstract final class AppConstants {
  static const appName = 'Smart Trails';

  /// Estilo de mapa vectorial (MapLibre). Cámbialo por tu proveedor si lo prefieres
  /// (p. ej. MapTiler con tu API key). Respeta los términos de uso para descargas offline.
  static const mapStyleUrl = 'https://tiles.openfreemap.org/styles/liberty';
  static const offlineMinZoom = 10.0;
  static const offlineMaxZoom = 15.0;

  // Seguimiento GPS
  static const defaultDeviationThresholdM = 60.0;
  static const maxAccuracyM = 35.0; // descarta lecturas GPS imprecisas
  static const minPointDistanceM = 4.0; // filtro de ruido entre puntos
  static const alertCooldown = Duration(seconds: 90);
  static const inactivityLimit = Duration(minutes: 10);
  static const restReminderInterval = Duration(minutes: 30); // descansar e hidratarse
  static const flushEveryPoints = 15; // persistencia incremental (tolerancia a cierres)
  static const maxPointsSync = 1500;

  // SharedPreferences
  static const prefDeviation = 'pref_umbral_desvio';
  static const prefLastWeather = 'pref_ultimo_clima';
  static const prefLastSync = 'pref_ultima_sync';
  static const prefMedicalCard = 'pref_ficha_medica';

  // API REST (Open-Meteo, sin API key)
  static const weatherBaseUrl = 'https://api.open-meteo.com/v1/forecast';
}
