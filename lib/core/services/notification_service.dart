import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _dailyReminderId = 9001;

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iOSSettings = DarwinInitializationSettings();

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iOSSettings),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    await _plugin.cancel(_dailyReminderId);

    final now = DateTime.now();
    final nextDateTime =
        DateTime(now.year, now.month, now.day, hour, minute).isAfter(now)
        ? DateTime(now.year, now.month, now.day, hour, minute)
        : DateTime(now.year, now.month, now.day + 1, hour, minute);

    final scheduled = tz.TZDateTime.from(nextDateTime, tz.local);

    await _plugin.zonedSchedule(
      _dailyReminderId,
      'Бүгінгі шығынды белгілеңіз',
      'Қосымшаны ашып, бүгінгі кіріс не шығысты енгізіңіз.',
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'budget_tracker_daily',
          'Күнделікті еске салғыштар',
          channelDescription:
              'Шығынды уақытылы енгізуге арналған күнделікті еске салғыш.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyReminder() async {
    await _plugin.cancel(_dailyReminderId);
  }
}
