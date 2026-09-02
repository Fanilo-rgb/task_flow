import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _available = false;

  Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Etc/UTC'));

      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      final ok = await _plugin.initialize(settings);
      _available = ok ?? true;

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (_) {
      _available = false;
    }
  }

  bool get isAvailable => _available;

  int _idFor(String taskId) => taskId.hashCode & 0x7fffffff;

  Future<void> scheduleForTask({
    required String taskId,
    required String taskTitle,
    required DateTime dueDate,
  }) async {
    if (!_available) return;
    if (dueDate.isBefore(DateTime.now())) return;

    try {
      await _plugin.zonedSchedule(
        _idFor(taskId),
        'Échéance : $taskTitle',
        'Cette tâche arrive à échéance maintenant.',
        tz.TZDateTime.from(dueDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'taskflow_due_channel',
            'Échéances de tâches',
            channelDescription:
                'Rappel envoyé quand une tâche arrive à échéance',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
    }
  }

  Future<void> cancelForTask(String taskId) async {
    if (!_available) return;
    try {
      await _plugin.cancel(_idFor(taskId));
    } catch (_) {}
  }
}
