import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/app.dart';
import 'package:mi_app_oraciones/providers/articulosprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/services/notification_service.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/readOracion.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardExplorar_skeleton.dart';
import 'package:provider/provider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardCalendar.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardExplorar.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardOsugerida.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardRosarioNow.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

String obtenerSaludo() {
  final hora = DateTime.now().hour;

  if (hora >= 6 && hora < 12) {
    return "¡Buenos días!  ☀️";
  } else if (hora >= 12 && hora < 20) {
    return "¡Buenas tardes!  🌤️";
  } else {
    // Entre las 8 PM y las 5:59 AM
    return "¡Buenas noches!  🌙";
  }
}

class _HomeState extends State<Home> {
  bool _estaCargando = false; // Estado local

  void _manejarCarga(bool valor) {
    print("valor del cargando : ${valor}");

    setState(() {
      _estaCargando = valor;
    });
  }

  @override
  void initState() {
    super.initState();
// Ejecutamos esto después de que se dibuje el primer frame

    Future.delayed(const Duration(milliseconds: 50), () async {
      final providerArticulo = context.read<Articulosprovider>();
      providerArticulo.descaOraciones();
    });

// Esto se ejecuta justo después de que se muestra la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await solicitarPermisosYProgramarAlInicio(context);
      _revisarSiVengoDeNotificacion();
    });
  }

  Future<void> _revisarSiVengoDeNotificacion() async {
    final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    // Esta es la clave: revisa si el inicio fue provocado por un clic
    final NotificationAppLaunchDetails? launchDetails =
        await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();

    if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
      final payload = launchDetails.notificationResponse?.payload;

      if (payload != null) {
        if (payload.contains("tipo:oracion")) {
          // Navegar a la pantalla de lectura de oración
          final partes = payload.split('|');
          final titulo = partes[1].split(':');

          print("ide de encontrada ${titulo[1]}");
          final orc = OracionProvider.instance.obtenerOracionid(titulo[1]);
          print(
              "¡Bingo! La app se abrió desde una notificación con payload: $payload");
// 1. Activar carga
          _manejarCarga(true);
// 2. Delay para que el Xiaomi procese la UI
          await Future.delayed(const Duration(milliseconds: 600));

          // Navegamos con un pequeño delay para que el Xiaomi no se ponga negro
          Future.delayed(const Duration(milliseconds: 300), () {
            if (navigatorKey.currentState != null) {
              navigatorKey.currentState?.push(
                MaterialPageRoute(
                  builder: (_) => Readoracion(or: orc),
                ),
              );
            }
          });

          // 4. Quitar carga
          _manejarCarga(false);
        }
      }
    }
  }

  Future<void> solicitarPermisosYProgramarAlInicio(BuildContext c) async {
    final prefs = PreferencesViewModel();

    // 1. Verificamos si es la primera vez o si debe estar activo por defecto
    // Si no existe la llave, asumimos 'true' porque las quieres por defecto
    bool primeraVez =
        prefs.obtenerPreferencia('rosario_notifications_enabled') ?? true;
    bool primeraVezO =
        prefs.obtenerPreferencia('oraciones_notifications_enabled') ?? true;

    bool notif = prefs.obtenerPreferencia('notificacionInit') ?? false;

    if (primeraVez || primeraVezO) {
      // 2. Pedimos el permiso visualmente
      final plugin = FlutterLocalNotificationsPlugin();
      final android = plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      // Esto mostrará el cuadro de diálogo de Android
      await android?.requestNotificationsPermission();
      await android?.requestExactAlarmsPermission();

      // 3. Guardamos que ya están activas y programamos
      if (!notif) {
        print("programe alarmas primera vez");
        prefs.guardarPreferencia("notificacionInit", true);
        await NotificationService.programarRosario(prefs);
        await NotificationService.programarOraciones(prefs, c);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final saludo = obtenerSaludo();
    final provider = Provider.of<OracionProvider>(context);
    final oracion = provider.oracionSugerida;
    bool check = provider.oracionSugerida != null;

    print("or inicio : ${oracion?.titulo}");

    return Stack(children: [
      SingleChildScrollView(
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: 25,
              ),
              Text(
                saludo,
                style: TextStyle(fontSize: 24),
              ),
              SizedBox(
                height: 26,
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  height: 26,
                ),
                Text(
                  check ? "Oración del Día" : " Frase del Día",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 20,
                ),
                SizedBox(
                  height: 25,
                ),
                if (oracion != null)
                  Cardosugerida(
                    or: oracion,
                  ),
                SizedBox(
                  height: 45,
                ),
              ]),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Cardrosarionow(),
                  SizedBox(width: 4),
                  Cardcalendar(),
                ],
              ),
              SizedBox(
                height: 40,
              ),
              Text(
                "Explorar",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(
                height: 15,
              ),
              Container(
                  margin: EdgeInsets.only(bottom: 35),
                  height: 150,
                  child: Consumer<Articulosprovider>(
                    builder: (_, provider, __) {
                      // ESTADO 1 → cargando
                      /* if (provider.cargando) {
                        return Center(
                          child: LoadingAnimationWidget.hexagonDots(
                              color: AppColors.primaryColor, size: 45),
                        );
                      }*/
// ESTADO 1 → CARGANDO (Aquí metemos el Skeleton)
                      if (provider.cargando ||
                          provider.oracionesFiltradas.isEmpty) {
                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount:
                              5, // Mostramos 5 tarjetas "fantasma" mientras carga
                          itemBuilder: (_, __) => const ArticuloSkeleton(),
                        );
                      }

                      // ESTADO 2 → SIN RESULTADOS (Opcional: puedes manejar una lista vacía aquí)
                      /*  if (!provider.cargando &&
                          provider.cargado &&
                          provider.oracionesFiltradas.isEmpty) {
                        return Center(
                            child: Column(
                          children: [
                            Image.asset(
                              'assets/delet.png',
                              width: 60,
                              height: 60,
                              fit: BoxFit.contain,
                            ),
                            
                            
                            Text(
                              "Nada que Explorar",
                              style: TextStyle(
                                  color: AppColors.textTipColor, fontSize: 16),
                            )
                          ],
                        ));
                      }*/
                      // ESTADO 3 → hay resultados

                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: provider.oracionesFiltradas.length,
                        //shrinkWrap: true, // <--- SOLUCIÓN CLAVE
                        //  physics: const NeverScrollableScrollPhysics(),
                        //controller: _scrollController,
                        itemBuilder: (_, i) {
                          final o = provider.oracionesFiltradas[i];
                          return Cardexplorar(
                            art: o,
                          );
                        },
                      );
                    },
                  )),
            ])),
      ),
      if (_estaCargando)
        Positioned.fill(
          // Ocupa toda la pantalla
          child: Container(
            width: 450,
            height: 500,
            color: const Color.fromARGB(137, 1, 77, 132)
                .withOpacity(0.8), // Fondo oscuro
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: LoadingAnimationWidget.hexagonDots(
                      color: AppColors.whiteColor, size: 45),
                ),
                SizedBox(height: 20),
                Text(
                  "Buscando oración...",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
    ]);
  }
}
