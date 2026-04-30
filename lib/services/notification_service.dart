import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mi_app_oraciones/app.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/readOracion.dart';
import 'package:permission_handler/permission_handler.dart'
    as ExternalAppSettings;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // 1. INICIALIZACIÓN
  static Future<void> init() async {
    tz.initializeTimeZones(); // Importante para zonedSchedule
    final TimezoneInfo timeZoneName = await FlutterTimezone.getLocalTimezone();
    String? zoneName = timeZoneName.identifier;
    print(timeZoneName.identifier);
    tz.setLocalLocation(tz.getLocation(zoneName));

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload;
        if (payload == null) return;

        if (payload.contains("tipo:oracion")) {
          // Navegar a la pantalla de lectura de oración
          final partes = payload.split('|');
          final titulo = partes[1].split(':');

          print("ide de encontrada ${titulo[1]}");
          // final orc = OracionProvider.instance.obtenerOracionid(titulo[1]);

// Le damos un respiro al sistema para que traiga la app al frente
          /*  Future.delayed(const Duration(milliseconds: 800), () {
            if (navigatorKey.currentState != null) {
              navigatorKey.currentState?.push(
                MaterialPageRoute(
                  builder: (_) => Readoracion(or: orc),
                ),
              );
            }
          });*/

          print("es oracion ");
        } else if (payload.contains("tipo:rosario")) {
          // Navegar a la pantalla del Rosario interactivo
          print("es rosario");
        }
      },
    );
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
  static Future<void> programarRosario(PreferencesViewModel prefs) async {
    // Cancelamos IDs del 100 al 102 por si acaso
    // final prefs = await SharedPreferences.getInstance();
    // Leemos el valor, si es null (primera vez) por defecto ponemos false
    bool activo =
        prefs.obtenerPreferencia('rosario_notifications_enabled') ?? true;

    // 1. Limpiamos IDs previos
    await _plugin.cancel(id: 100);
    await _plugin.cancel(id: 101);
    await _plugin.cancel(id: 102);
    await _plugin.cancel(id: 103);

    if (!activo) {
      print("Notificaciones desactivadas en Storage");
      return;
    }

    final horarios = ["9:00", "16:00", "20:00", "21:30"];

    for (int i = 0; i < horarios.length; i++) {
      final partes = horarios[i].split(':');
      final h = int.parse(partes[0]);
      final m = int.parse(partes[1]);

      await _plugin.zonedSchedule(
        id: 100 + i,
        title: 'Ya rezaste el Santo Rosario ?',
        body: horarios[i].contains("21:30")
            ? "No te vayas a dormir sin hacer tu Rosario de Hoy 🙏​"
            : 'No olvides rezar el Santo rosario 🙏​',
        scheduledDate: _nextInstance(h, m),
        payload: "tipo:rosario",
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'rosario_channel',
            'Recordatorios de Oración',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exact, // Requerido en v20

        matchDateTimeComponents: DateTimeComponents.time, // Repetición diaria
      );
    }
  }

  // 3. PROGRAMAR ROSARIO (Lógica de tu JSON)
  static Future<void> programarOraciones(
      PreferencesViewModel prefs, BuildContext c) async {
    // Cancelamos IDs del 100 al 102 por si acaso
    // final prefs = await SharedPreferences.getInstance();
    // Leemos el valor, si es null (primera vez) por defecto ponemos false
    bool activo =
        prefs.obtenerPreferencia('oraciones_notifications_enabled') ?? true;

    final provider3 = c.read<OracionProvider>();
    print("progamamndo oraciones bb ${provider3.oracionesconHoras.length}");
    if (provider3.oracionesconHoras.isNotEmpty) {
      for (int i = 0; i < provider3.oracionesconHoras.length; i++) {
        await _plugin.cancel(id: 200 + i);
      }
    }

    if (!activo) {
      print("Notificaciones desactivadas en Storage");
      return;
    }

    for (int i = 0; i < provider3.oracionesconHoras.length; i++) {
      final o = provider3.oracionesconHoras[i]; // Obtenemos la oración actual

      // Asumimos que o.horario es un String como "15:30"
      // Si o.horario es una lista, asegúrate de usar el índice correcto
      if (o.horario.isNotEmpty && o.horario.contains(':')) {
        final partes = o.horario.split(':');
        final h = int.parse(partes[0]);
        final m = int.parse(partes[1]);

        await _plugin.zonedSchedule(
          id: 200 + i,
          title: 'Tiempo de Oración 🙏',
          body: "Te invitamos a rezar : ${o.titulo} ​",
          scheduledDate: _nextInstance(h, m),
          payload: "tipo:oracion|id:${o.uid}|titulo:${o.titulo}",
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'oracion_channel',
              'Oración recomendada',
              importance: Importance.max,
              priority: Priority.high,
              fullScreenIntent: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exact, // Requerido en v20

          matchDateTimeComponents: DateTimeComponents.time, // Repetición diaria
        );
      }
    }
  }

  static Future<void> programarUso(PreferencesViewModel prefs) async {
    bool activo =
        prefs.obtenerPreferencia('desarrollador_notifications_enabled') ?? true;

    // 1. Limpiamos IDs previos (ampliado para cubrir todos los horarios)
    for (int i = 0; i < 10; i++) {
      await _plugin.cancel(id: 130 + i);
    }

    if (!activo) {
      print("Notificaciones de testing desactivadas");
      return;
    }

    // Estructura de mensajes que definimos
    final List<Map<String, String>> mensajesTesting = [
      {
        "titulo": "¡Un toque y listo! ☝️",
        "cuerpo": "Entra a Paz y bien un segundo para ayudarnos con los tests."
      },
      {
        "titulo": "¿Nos das un minuto? ⏱️",
        "cuerpo": "Tu testeo de hoy en Paz y bien es clave para nosotros."
      },
      {
        "titulo": "Check-in rápido ✅",
        "cuerpo": "Abre Paz y bien y ayúdanos a mejorar la experiencia."
      },
      {
        "titulo": "¡No nos olvides! 👋",
        "cuerpo": "Entra un momento a Paz y bien y mira qué tal va todo hoy."
      },
      {
        "titulo": "¿Todo en orden? 🤔",
        "cuerpo":
            "Entra a Paz y bien y confírmanos que todo carga correctamente."
      },
      {
        "titulo": "Misión: Abrir la app 🚩",
        "cuerpo": "Solo un clic en Paz y bien para verificar la estabilidad."
      },
      {
        "titulo": "¡Ponte el casco! 👷‍♂️",
        "cuerpo": "Entra a la zona de pruebas de Paz y bien un ratito."
      },
      {
        "titulo": "¿Notas algo raro? 👀",
        "cuerpo":
            "Danos una vuelta por Paz y bien y repórtanos cualquier detalle."
      },
      {
        "titulo": "¡Danos un empujoncito! ⚡",
        "cuerpo": "Usar Paz y bien un momento hoy nos ayuda muchísimo."
      },
      {
        "titulo": "¡Hola, Tester! 🌟",
        "cuerpo": "¿Entras un segundo a Paz y bien? Queremos ver tu feedback."
      },
      {
        "titulo": "Prueba del día 🎯",
        "cuerpo": "Solo queremos ver si Paz y bien fluye como debería."
      },
      {
        "titulo": "¡Te necesitamos! 🙌",
        "cuerpo": "Entra a Paz y bien y ayúdanos a que la app sea perfecta."
      },
    ];

    final horarios = ["11:30", "16:50", "17:35", "18:50", "21:19"];

    for (int i = 0; i < horarios.length; i++) {
      final partes = horarios[i].split(':');
      final h = int.parse(partes[0]);
      final m = int.parse(partes[1]);

      // Seleccionamos un mensaje del array usando el índice (i)
      // o de forma aleatoria para que no se repitan en el mismo orden siempre
      final mensaje = mensajesTesting[i % mensajesTesting.length];

      await _plugin.zonedSchedule(
        id: 130 + i,
        title: mensaje['titulo'],
        body: mensaje['cuerpo'],
        scheduledDate: _nextInstance(h, m),
        payload: "tipo:testing",
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'testing_channel',
            'Recordatorios de Testing',
            channelDescription: 'Notificaciones para testers de la app',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  static Future<void> solicitarPermisosYProgramarAlInicio(
      BuildContext c) async {
    final prefs = PreferencesViewModel();
    final options = c.read<FuenteProvider>();
    // 1. Verificamos si es la primera vez o si debe estar activo por defecto
    // Si no existe la llave, asumimos 'true' porque las quieres por defecto
    bool primeraVez =
        prefs.obtenerPreferencia('rosario_notifications_enabled') ?? true;
    bool primeraVezO =
        prefs.obtenerPreferencia('oraciones_notifications_enabled') ?? true;

    bool notif = prefs.obtenerPreferencia('notificacionInit') ?? false;

    if (primeraVez || primeraVezO && !notif) {
      // 2. Pedimos el permiso visualmente
      final plugin = FlutterLocalNotificationsPlugin();
      final android = plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      // Esto mostrará el cuadro de diálogo de Android

// Capturamos las respuestas
      final bool? notifGranted =
          await android?.requestNotificationsPermission();
      final bool? exactAlarmsGranted =
          await android?.requestExactAlarmsPermission();

      prefs.guardarPreferencia("notifGranted", notifGranted);
      prefs.guardarPreferencia("exactAlarmsGranted", exactAlarmsGranted);

      // 3. Guardamos que ya están activas y programamos
      if (notifGranted == true && exactAlarmsGranted == true) {
        print("programe alarmas primera vez");
        prefs.guardarPreferencia("notificacionInit", true);
        await NotificationService.programarRosario(prefs);
        await NotificationService.programarOraciones(prefs, c);
        await NotificationService.programarUso(prefs);
        options.notificarRosario(true);
        options.notificarOracion(true);
      } else {
        options.notificarRosario(false);
        options.notificarOracion(false);
        print("El usuario rechazó los permisos o no se pudieron obtener.");
        Fluttertoast.showToast(
            msg: "Necesitamos que actives las notificaciones ",
            toastLength: Toast.LENGTH_SHORT, // Duración (short o long)
            gravity: ToastGravity.BOTTOM, // Posición en la pantalla
            backgroundColor: const Color.fromARGB(
                184, 95, 95, 95), // ¡Usa el verde de tu logo!
            textColor: Colors.white,
            fontSize: 16.0);

        //await openAppSettings();
      }
    }
  }

  static Future<void> mostrarAvisoBateria(
      BuildContext context, bool bandera) async {
    final prefs = await SharedPreferences.getInstance();

    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              const Text(
                "⚠️ Advertencia ⚠️",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "Algunos fabricantes como Xiaomi o Samsung limitan las notificaciones para ahorrar batería.\n Para evitar que Android oculte las notificaciones, te recomendamos desactivar el ahorro de batería para esta app.\n En Xiaomi puedes buscar en Ahorro de batería -> Sin restricciones",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, color: Colors.black54),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ExternalAppSettings.openAppSettings();
                },
                style: ElevatedButton.styleFrom(
                  shape: StadiumBorder(),
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                ),
                child: const Text("Configurar ahora",
                    style: TextStyle(fontSize: 17)),
              ),
              TextButton(
                onPressed: () {
                  if (bandera == false) {
                    prefs.setBool("advert_visto", true);
                    print("se guiardo prefe");
                  }

                  Navigator.pop(context);
                },
                child: const Text("Lo haré luego",
                    style: TextStyle(color: Color.fromARGB(255, 71, 70, 70))),
              ),
            ],
          ),
        );
      },
    );
  }
}
