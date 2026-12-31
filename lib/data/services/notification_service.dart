import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../domain/repositories/dispositivo_repositories.dart';

/// Alertas locales (no requieren Internet ni FCM).
class NotificationService implements NotificacionesRepository {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _listo = false;

  @override
  Future<void> inicializar() async {
    if (_listo) return;
    const init = InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher'));
    await _plugin.initialize(settings: init);
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    _listo = true;
  }

  @override
  Future<void> alerta({required int id, required String titulo, required String cuerpo}) async {
    await inicializar();
    const detalles = NotificationDetails(
      android: AndroidNotificationDetails(
        'alertas_sendero',
        'Alertas de sendero',
        channelDescription: 'Desviaciones del sendero e inactividad',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        category: AndroidNotificationCategory.alarm,
      ),
    );
    await _plugin.show(id: id, title: titulo, body: cuerpo, notificationDetails: detalles);
  }

  @override
  Future<void> recordatorio({required int id, required String titulo, required String cuerpo}) async {
    await inicializar();
    const detalles = NotificationDetails(
      android: AndroidNotificationDetails(
        'recordatorios',
        'Recordatorios',
        channelDescription: 'Descansar e hidratarse durante el recorrido',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.show(id: id, title: titulo, body: cuerpo, notificationDetails: detalles);
  }
}
