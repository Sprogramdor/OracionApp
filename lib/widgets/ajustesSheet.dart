import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/services/notification_service.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Ajustessheet extends StatefulWidget {
  const Ajustessheet({super.key});

  @override
  State<Ajustessheet> createState() => _AjustessheetState();
}

late bool _miValorLocal;

class _AjustessheetState extends State<Ajustessheet> {
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.90, // Empieza al 60% de la pantalla
      minChildSize: 0.8, // Tamaño mínimo
      maxChildSize: 0.95, // Puede subir casi hasta el tope
      expand: false,
      builder: (context, scrollController) {
        return Container(
          //height: 320,
          padding: EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
                top: Radius.circular(25.0), bottom: Radius.circular(25.0)),
          ),
          child: Stack(
            // Stack para que el botón de compartir flote sobre el contenido

            children: [
              Column(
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

                  // Contenido principal con scroll propio
                  Expanded(
                    child: ListView(
                      controller:
                          scrollController, // Vinculamos el scroll de la hoja
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      children: [
                        // IMAGEN

                        const SizedBox(height: 20),

                        // TÍTULO
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.inactive,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            "Ajustes",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 24),
                          ),
                        ),

                        const SizedBox(height: 15),

                        Text("",
                            textAlign: TextAlign.justify,
                            style: TextStyle(
                              height: 1.6,
                              color: Colors.grey[800],
                              fontSize: 18,
                            )),
                        const SizedBox(height: 10),

                        SwitchListTile(
                          title: Text("Notificaciones"),
                          value:
                              _miValorLocal, // El valor que leas al iniciar la pantalla
                          onChanged: (bool value) async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setBool(
                                'rosario_notifications_enabled', value);

                            // Actualizamos las alarmas inmediatamente
                            await NotificationService.programarRosario();

                            setState(() {
                              _miValorLocal = value;
                            });
                          },
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                bottom: 20,
                right: 0,
                left: 0, // Lo hacemos ancho para que sea fácil de tocar
                child: Center(
                    child: SizedBox(
                  width: 200,
                  child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.ios_share_outlined,
                        color: Colors.white,
                        size: 25,
                      ),
                      label: const Text("Compartir",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        elevation: 5,
                      )),
                )),
              ),
            ],
          ),
        );
      },
    );
  }
}
