import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // 1. INICIALIZACIÓN
  static Future<void> init() async {
    tz.initializeTimeZones(); // Importante para zonedSchedule

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings: initSettings);

    // Solicitar permisos para Android 13+
    final androidImplementation = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.requestNotificationsPermission();
    await androidImplementation?.requestExactAlarmsPermission();
  }

  // 2. FUNCIÓN PARA CALCULAR LA PRÓXIMA HORA
  static tz.TZDateTime _nextInstance(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  // 3. PROGRAMAR ROSARIO (Lógica de tu JSON)
  static Future<void> programarRosario() async {
    // Cancelamos IDs del 100 al 102 por si acaso
    final prefs = await SharedPreferences.getInstance();
    // Leemos el valor, si es null (primera vez) por defecto ponemos false
    bool activo = prefs.getBool('rosario_notifications_enabled') ?? false;

    // 1. Limpiamos IDs previos
    await _plugin.cancel(id: 100);
    await _plugin.cancel(id: 101);
    await _plugin.cancel(id: 102);

    if (!activo) {
      print("Notificaciones desactivadas en Storage");
      return;
    }

    final horarios = ["07:00", "07:05", "07:10"];

    for (int i = 0; i < horarios.length; i++) {
      final partes = horarios[i].split(':');
      final h = int.parse(partes[0]);
      final m = int.parse(partes[1]);

      await _plugin.zonedSchedule(
        id: 100 + i,
        title: 'Hora del Santo Rosario',
        body: 'no olvides rezar el rosario :D',
        scheduledDate: _nextInstance(h, m),

        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'rosario_channel',
            'Recordatorios de Oración',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode:
            AndroidScheduleMode.exactAllowWhileIdle, // Requerido en v20

        matchDateTimeComponents: DateTimeComponents.time, // Repetición diaria
      );
    }
  }
}
