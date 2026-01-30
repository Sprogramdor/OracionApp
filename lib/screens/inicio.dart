import 'package:flutter/material.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/providers/articulosprovider.dart';
import 'package:mi_app_oraciones/services/notification_service.dart';
import 'package:provider/provider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardCalendar.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardExplorar.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardOsugerida.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardRosarioNow.dart';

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
  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      // Asegúrate de que 'context' esté disponible y bien escrito
      final provider4 = context.read<Articulosprovider>();
      provider4.descaOraciones();
      // ... resto de tu lógica
      NotificationService.programarRosario();
    });
  }

  @override
  Widget build(BuildContext context) {
    final saludo = obtenerSaludo();

    return SingleChildScrollView(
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
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: 26,
              ),
              Text(
                "Oración sugerida",
                style: TextStyle(fontSize: 20),
              ),
              SizedBox(
                height: 20,
              ),
              Text(
                "descripcion de la oracion detallles",
                style: TextStyle(fontSize: 18),
              )
            ]),
            SizedBox(
              height: 25,
            ),
            Cardosugerida(),
            SizedBox(
              height: 45,
            ),
            Row(
              //mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Cardrosarionow(),
                SizedBox(width: 6),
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
                    if (provider.cargando) {
                      return Center(
                        child: LoadingAnimationWidget.hexagonDots(
                            color: AppColors.primaryColor, size: 45),
                      );
                    }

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
    );
  }
}
