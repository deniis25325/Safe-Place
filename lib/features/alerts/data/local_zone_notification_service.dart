import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:safe_place/features/home/domain/models/crime_zone.dart';

class LocalZoneNotificationService {
  LocalZoneNotificationService();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _notificationsPlugin.initialize(settings: initializationSettings);

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    _isInitialized = true;
  }

  Future<void> showZoneAlert({
    required CrimeZone zone,
    required double distanceMeters,
  }) async {
    await initialize();

    await _notificationsPlugin.show(
      id: zone.id.hashCode & 0x7fffffff,
      title: 'Alerta de zona ${zone.riskLevel.label.toLowerCase()}',
      body:
          'Estas a ${distanceMeters.round()} m de ${zone.title}. Mantente atento.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'safe_place_zone_alerts',
          'Alertas de zona',
          channelDescription:
              'Notificaciones cuando entras a una zona de riesgo monitoreada.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
