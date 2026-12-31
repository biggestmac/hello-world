import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as database;

class NotificationService {
  static bool get supported =>
      !kIsWeb &&
      [
        TargetPlatform.android,
        TargetPlatform.iOS,
      ].contains(defaultTargetPlatform);
  final plugin = FlutterLocalNotificationsPlugin();

  Future<bool> configure(bool enabled) async {
    if (!supported) return false;
    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('ic_reminder'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    if (!enabled) {
      await plugin.cancelAll();
      return false;
    }
    final granted = defaultTargetPlatform == TargetPlatform.iOS
        ? await plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true)
        : await plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission();
    if (granted != true) return false;
    database.initializeTimeZones();
    tz.setLocalLocation(
      tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier),
    );
    final now = tz.TZDateTime.now(tz.local);
    await plugin.cancelAll();
    try {
      for (final hour in [9, 21]) {
        final date = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day + (now.hour >= hour ? 1 : 0),
          hour,
        );
        await plugin.zonedSchedule(
          hour,
          'Sidequest',
          hour == 9
              ? 'Assalamu alaykum. Your daily quests are ready.'
              : 'A moment to reflect. Add a finished quest to your journal.',
          date,
          const NotificationDetails(
            iOS: DarwinNotificationDetails(),
            android: AndroidNotificationDetails(
              'quest_reminders',
              'Quest reminders',
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } catch (_) {
      await plugin.cancelAll();
      rethrow;
    }
    return true;
  }
}
