import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/constants.dart';

/// Notificaciones locales + push (FCM) con soporte de permisos de Android 13+.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    AppConstants.channelId,
    AppConstants.channelName,
    description: 'Alertas de Protección Civil, Seguridad Pública y avisos del Gobierno de Tala',
    importance: Importance.max,
  );

  Future<void> init() async {
    if (_initialized) return;
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _local.initialize(settings);

      final android = _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await android?.createNotificationChannel(_channel);
      // Android 13+ (POST_NOTIFICATIONS)
      await android?.requestNotificationsPermission();

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      await messaging.subscribeToTopic(AppConstants.topicAlertas);

      // Mensajes recibidos con la app en primer plano -> mostrar notificación local
      FirebaseMessaging.onMessage.listen((message) {
        final n = message.notification;
        if (n != null) {
          show(title: n.title ?? AppConstants.appName, body: n.body ?? '');
        }
      });
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService.init error: $e');
    }
  }

  Future<void> show({required String title, required String body, int? id}) async {
    try {
      await _local.show(
        id ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.max,
            priority: Priority.high,
            styleInformation: BigTextStyleInformation(body),
          ),
        ),
      );
    } catch (e) {
      debugPrint('NotificationService.show error: $e');
    }
  }
}
