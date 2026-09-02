import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Service d'infra pour les notifications locales (échéances des tâches).
/// Suit le même principe que HiveService : c'est la SEULE classe qui parle
/// au plugin `flutter_local_notifications`. Les ViewModels l'utilisent via
/// `notificationServiceProvider`, jamais directement le plugin.
///
/// IMPORTANT : ce service est volontairement défensif. `flutter_local_
/// notifications` n'est pas supporté sur Windows desktop. Comme tu
/// développes/testes sur PC Windows sans appareil/émulateur Android,
/// TOUTES les méthodes sont enveloppées dans des try/catch : si
/// l'initialisation échoue (plateforme non supportée), le service se met
/// en mode "silencieux" et le reste de l'app (CRUD, Hive, etc.) continue
/// de fonctionner normalement. Sur un vrai appareil Android/iOS, tout
/// s'active automatiquement sans rien changer au code.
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
      // On force UTC comme "location" de référence pour le package timezone.
      // Ça ne change rien à l'heure réelle de déclenchement : TZDateTime.from()
      // convertit un instant précis (basé sur l'heure locale de l'appareil),
      // pas une heure "affichée". Ça évite de dépendre d'un plugin
      // supplémentaire pour détecter le fuseau horaire du téléphone.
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

      // Demande la permission (Android 13+ / iOS). Ignoré silencieusement
      // si non applicable sur la plateforme courante.
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (_) {
      // Plateforme non supportée (Windows desktop en dev, par ex.) ou
      // permission refusée : on désactive juste les notifications.
      _available = false;
    }
  }

  bool get isAvailable => _available;

  /// Id stable et positif dérivé de l'id (String, uuid) de la tâche.
  int _idFor(String taskId) => taskId.hashCode & 0x7fffffff;

  /// Programme une notification au moment de l'échéance de la tâche.
  /// Ne fait rien si : service indisponible, pas d'échéance, ou échéance
  /// déjà passée.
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
        // "inexact" : pas besoin de la permission Android 12+
        // SCHEDULE_EXACT_ALARM, largement suffisant pour un rappel.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      // On ne bloque jamais le CRUD à cause d'un souci de notification.
    }
  }

  Future<void> cancelForTask(String taskId) async {
    if (!_available) return;
    try {
      await _plugin.cancel(_idFor(taskId));
    } catch (_) {}
  }
}
