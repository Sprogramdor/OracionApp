import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/services/notification_service.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Ajustessheet extends StatefulWidget {
  const Ajustessheet({super.key});

  @override
  State<Ajustessheet> createState() => _AjustessheetState();
}

final pref = PreferencesViewModel();

void _mostrarPopup(BuildContext context, String titulo, String mensaje) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: AppColors.whiteColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cerrar"),
          ),
        ],
      );
    },
  );
}

class _AjustessheetState extends State<Ajustessheet> {
  @override
  Widget build(BuildContext context) {
    final options = context.watch<FuenteProvider>();
    final nvp = context.watch<NavigationProvider>();

    bool rosarioN = PreferencesViewModel()
            .obtenerPreferencia("rosario_notifications_enabled") ??
        options.rosarioDiario;
    bool oracionN = PreferencesViewModel()
            .obtenerPreferencia("oraciones_notifications_enabled") ??
        options.oracionDiario;

    bool recom =
        !(PreferencesViewModel().obtenerPreferencia("recomendacionV") ??
            nvp.currentVa);

    bool? p1 = PreferencesViewModel().obtenerPreferencia("exactAlarmsGranted");
    bool? p2 = PreferencesViewModel().obtenerPreferencia("notifGranted");

    bool modoDark = false;

    return DraggableScrollableSheet(
      initialChildSize: 0.90, // Empieza al 60% de la pantalla
      minChildSize: 0.8, // Tamaño mínimo
      maxChildSize: 0.95, // Puede subir casi hasta el tope
      expand: false,
      builder: (context, scrollController) {
        return Container(
          //height: 320,
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
                top: Radius.circular(25.0), bottom: Radius.circular(25.0)),
          ),
          child: Stack(
            // Stack para que el botón de compartir flote sobre el contenido

            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Barra pequeña para indicar que se puede arrastrar

                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 10),
                      height: 5,
                      width: 40,
                      decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),

                  // Botón cerrar alineado a la derecha

                  Padding(
                      padding: EdgeInsetsGeometry.only(top: 6, right: 10),
                      child: Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      )),
                  const Text(
                    "Ajustes",
                    textAlign: TextAlign.left,
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 30),
                  ),
                  // Contenido principal con scroll propio
                  Expanded(
                    child: ListView(
                      controller:
                          scrollController, // Vinculamos el scroll de la hoja
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      children: [
                        const SizedBox(height: 30),
                        /* const Row(
                          children: [
                            Padding(
                              padding: EdgeInsetsGeometry.only(top: 5),
                              child: Icon(
                                color: Color.fromARGB(255, 97, 96, 96),
                                Icons.brightness_medium,
                                size: 20,
                              ),
                            ),
                            SizedBox(
                              width: 16,
                            ),
                            Text("Apariencia",
                                textAlign: TextAlign.justify,
                                style: TextStyle(
                                  height: 1.6,
                                  color: Color.fromARGB(255, 97, 96, 96),
                                  fontSize: 18,
                                )),
                          ],
                        ),
                        const SizedBox(height: 15),
                        SwitchListTile(
                          // 1. Espaciado interno para que no esté pegado a los bordes
                          contentPadding: const EdgeInsets.only(top: 5),

                          // 2. Estilo de colores (puedes usar los colores de tu app)
                          activeColor:
                              Colors.blueAccent, // Color de la "bolita" activa
                          activeTrackColor: Colors.blueAccent
                              .withOpacity(0.4), // Color de la barra
                          inactiveThumbColor: Colors.grey[400],
                          inactiveTrackColor: Colors.grey[300],
                          secondary: CircleAvatar(
                            backgroundColor:
                                modoDark ? Colors.blue[50] : Colors.grey[100],
                            child: Icon(
                              Icons.dark_mode, // o Icons.church para el Rosario
                              color: modoDark ? Colors.blueAccent : Colors.grey,
                            ),
                          ),
                          title: const Padding(
                            // 3. Espacio extra solo para el título si lo sientes pegado
                            padding: EdgeInsets.only(bottom: 9),
                            child: Text(
                              "Modo Oscuro",
                              style: TextStyle(
                                height:
                                    1.2, // Ajustado para que no ocupe tanto espacio vertical innecesario
                                color: Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight
                                    .bold, // Un poco de peso para resaltar
                              ),
                            ),
                          ),

                          value:
                              modoDark, // El valor que leas al iniciar la pantalla
                          onChanged: (bool value) async {
                            final prefs = await SharedPreferences.getInstance();
                            // await prefs.setBool( 'rosario_notifications_enabled', value);

                            // Actualizamos las alarmas inmediatamente
                            ///  await NotificationService.programarRosario(prefs);

                            Fluttertoast.showToast(
                                msg: value
                                    ? "Modo Oscuro Activado"
                                    : "Modo Oscuro Desactivado",
                                toastLength: Toast
                                    .LENGTH_SHORT, // Duración (short o long)
                                gravity: ToastGravity
                                    .BOTTOM, // Posición en la pantalla
                                backgroundColor: const Color.fromARGB(184, 95,
                                    95, 95), // ¡Usa el verde de tu logo!
                                textColor: Colors.white,
                                fontSize: 16.0);
                          },
                        ),*/
                        const SizedBox(height: 35),
                        const Row(
                          children: [
                            Padding(
                              padding: EdgeInsetsGeometry.only(top: 5),
                              child: Icon(
                                color: Color.fromARGB(255, 97, 96, 96),
                                Icons.notifications,
                                size: 20,
                              ),
                            ),
                            SizedBox(
                              width: 16,
                            ),
                            Text("Notificaciones",
                                textAlign: TextAlign.justify,
                                style: TextStyle(
                                  height: 1.6,
                                  color: Color.fromARGB(255, 97, 96, 96),
                                  fontSize: 18,
                                )),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          // 1. Espaciado interno para que no esté pegado a los bordes
                          contentPadding: const EdgeInsets.only(top: 5),

                          // 2. Estilo de colores (puedes usar los colores de tu app)
                          activeColor:
                              Colors.blueAccent, // Color de la "bolita" activa
                          activeTrackColor: Colors.blueAccent
                              .withOpacity(0.4), // Color de la barra
                          inactiveThumbColor: Colors.grey[400],
                          inactiveTrackColor: Colors.grey[300],

                          title: const Padding(
                            // 3. Espacio extra solo para el título si lo sientes pegado
                            padding: EdgeInsets.only(bottom: 9),
                            child: Text(
                              "Rezar Rosario Diariamente",
                              style: TextStyle(
                                height:
                                    1.2, // Ajustado para que no ocupe tanto espacio vertical innecesario
                                color: Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight
                                    .bold, // Un poco de peso para resaltar
                              ),
                            ),
                          ),

                          subtitle: Text(
                            "Se te notificará para que no olvides rezar el Rosario",
                            textAlign: TextAlign.justify,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize:
                                  15, // Un pelín más pequeño para contraste
                              height: 1.4,
                            ),
                          ),
                          value:
                              rosarioN, // El valor que leas al iniciar la pantalla
                          onChanged: (bool value) async {
                            //options.notificarRosario(value);
                            if (p2 == true && p1 == true) {
                              options.notificarRosario(true);
                              pref.guardarPreferencia(
                                  'rosario_notifications_enabled', value);

                              // Actualizamos las alarmas inmediatamente
                              await NotificationService.programarRosario(pref);

                              Fluttertoast.showToast(
                                  msg: value
                                      ? "Recordatorio Activado"
                                      : "Recordatorio Desactivado",
                                  toastLength: Toast
                                      .LENGTH_SHORT, // Duración (short o long)
                                  gravity: ToastGravity
                                      .BOTTOM, // Posición en la pantalla
                                  backgroundColor: const Color.fromARGB(184, 95,
                                      95, 95), // ¡Usa el verde de tu logo!
                                  textColor: Colors.white,
                                  fontSize: 16.0);
                            } else {
                              options.notificarRosario(false);
                              NotificationService
                                  .solicitarPermisosYProgramarAlInicio(context);
                            }
                          },
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        SwitchListTile(
                          // 1. Espaciado interno para que no esté pegado a los bordes
                          contentPadding: const EdgeInsets.only(top: 5),

                          // 2. Estilo de colores (puedes usar los colores de tu app)
                          activeColor:
                              Colors.blueAccent, // Color de la "bolita" activa
                          activeTrackColor: Colors.blueAccent
                              .withOpacity(0.4), // Color de la barra
                          inactiveThumbColor: Colors.grey[400],
                          inactiveTrackColor: Colors.grey[300],

                          title: const Padding(
                            // 3. Espacio extra solo para el título si lo sientes pegado
                            padding: EdgeInsets.only(bottom: 9),
                            child: Text(
                              "Oración Recomendada ",
                              style: TextStyle(
                                height:
                                    1.2, // Ajustado para que no ocupe tanto espacio vertical innecesario
                                color: Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight
                                    .bold, // Un poco de peso para resaltar
                              ),
                            ),
                          ),

                          subtitle: Text(
                            "Mostrar las oraciones que se rezan en ciertas horas del dia",
                            textAlign: TextAlign.justify,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize:
                                  15, // Un pelín más pequeño para contraste
                              height: 1.4,
                            ),
                          ),
                          value:
                              oracionN, // El valor que leas al iniciar la pantalla
                          onChanged: (bool value) async {
                            if (p2 == true && p1 == true) {
                              options.notificarOracion(true);
                              pref.guardarPreferencia(
                                  'oraciones_notifications_enabled', value);

                              // Actualizamos las alarmas inmediatamente
                              await NotificationService.programarOraciones(
                                  pref, context);

                              Fluttertoast.showToast(
                                  msg: value
                                      ? "Recordatorio Activado"
                                      : "Recordatorio Desactivado",
                                  toastLength: Toast
                                      .LENGTH_SHORT, // Duración (short o long)
                                  gravity: ToastGravity
                                      .BOTTOM, // Posición en la pantalla
                                  backgroundColor: const Color.fromARGB(184, 95,
                                      95, 95), // ¡Usa el verde de tu logo!
                                  textColor: Colors.white,
                                  fontSize: 16.0);
                            } else {
                              options.notificarOracion(false);
                              NotificationService
                                  .solicitarPermisosYProgramarAlInicio(context);
                            }
                          },
                        ),
                        const SizedBox(
                          height: 35,
                        ),
                        const Row(
                          children: [
                            Padding(
                              padding: EdgeInsetsGeometry.only(top: 5),
                              child: Icon(
                                color: Color.fromARGB(255, 97, 96, 96),
                                Icons.more_rounded,
                                size: 17,
                              ),
                            ),
                            SizedBox(
                              width: 16,
                            ),
                            Text("Adicionales",
                                textAlign: TextAlign.justify,
                                style: TextStyle(
                                  height: 1.6,
                                  color: Color.fromARGB(255, 97, 96, 96),
                                  fontSize: 18,
                                )),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          // 1. Espaciado interno para que no esté pegado a los bordes
                          contentPadding: const EdgeInsets.only(top: 5),

                          // 2. Estilo de colores (puedes usar los colores de tu app)
                          activeColor:
                              Colors.blueAccent, // Color de la "bolita" activa
                          activeTrackColor: Colors.blueAccent
                              .withOpacity(0.4), // Color de la barra
                          inactiveThumbColor: Colors.grey[400],
                          inactiveTrackColor: Colors.grey[300],

                          title: const Padding(
                            // 3. Espacio extra solo para el título si lo sientes pegado
                            padding: EdgeInsets.only(bottom: 9),
                            child: Text(
                              "Recomendaciones",
                              style: TextStyle(
                                height:
                                    1.2, // Ajustado para que no ocupe tanto espacio vertical innecesario
                                color: Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight
                                    .bold, // Un poco de peso para resaltar
                              ),
                            ),
                          ),

                          subtitle: Text(
                            "Mostrar recomendaciones durante el Rosario",
                            textAlign: TextAlign.justify,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize:
                                  15, // Un pelín más pequeño para contraste
                              height: 1.4,
                            ),
                          ),
                          value:
                              recom, // El valor que leas al iniciar la pantalla
                          onChanged: (bool value) async {
                            //options.notificarRosario(value);

                            nvp.changeVa(!value);

                            pref.guardarPreferencia("recomendacionV", !value);
                            // Actualizamos las alarmas inmediatamente

                            Fluttertoast.showToast(
                                msg: value
                                    ? "Recomendaciones Activadas"
                                    : "Recomendaciones Desactivadas",
                                toastLength: Toast
                                    .LENGTH_SHORT, // Duración (short o long)
                                gravity: ToastGravity
                                    .BOTTOM, // Posición en la pantalla
                                backgroundColor: const Color.fromARGB(184, 95,
                                    95, 95), // ¡Usa el verde de tu logo!
                                textColor: Colors.white,
                                fontSize: 16.0);
                          },
                        ),
                        const SizedBox(height: 15),
                        const Row(
                          children: [
                            Padding(
                              padding: EdgeInsetsGeometry.only(top: 5),
                              child: Icon(
                                color: Color.fromARGB(255, 97, 96, 96),
                                Icons.info_rounded,
                                size: 20,
                              ),
                            ),
                            SizedBox(
                              width: 16,
                            ),
                            Text("Preguntas Frecuentes",
                                textAlign: TextAlign.justify,
                                style: TextStyle(
                                  height: 1.6,
                                  color: Color.fromARGB(255, 97, 96, 96),
                                  fontSize: 18,
                                )),
                          ],
                        ),
                        ListTile(
                          trailing: Icon(
                            Icons.question_answer,
                            color: AppColors.inactivedColor,
                          ),
                          title: Text("¿No recibes las notificaciones?"),
                          onTap: () {
                            NotificationService.mostrarAvisoBateria(
                                context, true);
                          },
                        ),
                        const SizedBox(height: 15),
                        const Row(
                          children: [
                            Padding(
                              padding: EdgeInsetsGeometry.only(top: 2),
                              child: Icon(
                                color: Color.fromARGB(255, 97, 96, 96),
                                Icons.android,
                                size: 25,
                              ),
                            ),
                            SizedBox(
                              width: 16,
                            ),
                            Text("Sobre la Aplicación",
                                textAlign: TextAlign.justify,
                                style: TextStyle(
                                  height: 1.6,
                                  color: Color.fromARGB(255, 97, 96, 96),
                                  fontSize: 18,
                                )),
                          ],
                        ),
                        const SizedBox(
                          height: 15,
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            _buildOpcion(context, Icons.info_outline,
                                "Versión 2.0", "Información de la versión..."),
                            const Divider(
                                color: AppColors.borderToWhitecard,
                                height: 1,
                                indent: 20), // Línea divisora sutil
                            _buildOpcion(
                                context,
                                Icons.apps,
                                "Ver más aplicaciones",
                                "Visita nuestra tienda..."),
                            const Divider(
                              height: 1,
                              indent: 20,
                              color: AppColors.borderToWhitecard,
                            ),
                            _buildOpcion(
                                context,
                                Icons.star_border,
                                "Califica la Aplicación",
                                "Danos tu opinión..."),
                          ],
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // Una función pequeña para no repetir código:
  Widget _buildOpcion(
      BuildContext context, IconData icon, String titulo, String desc) {
    return ListTile(
      leading: Icon(icon, color: Colors.blueAccent),
      title: Text(titulo),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
      onTap: () => _mostrarPopup(context, titulo, desc),
    );
  }
}
