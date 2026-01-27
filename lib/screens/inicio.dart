import 'package:flutter/material.dart';
import 'package:http/http.dart' as context;
import 'package:mi_app_oraciones/providers/articulosprovider.dart';
import 'package:mi_app_oraciones/providers/santosprovider.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardCalendar.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardExplorar.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardOsugerida.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardRosarioNow.dart';
import 'package:provider/provider.dart';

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
      //final provider = context.read<Articulosprovider>(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final saludo = obtenerSaludo();

    final lsp = context.watch<Articulosprovider>();

    return SingleChildScrollView(
      // 👈 1. Cambiamos Container por esto
      child: Padding(
          // 👈 2. Usamos Padding para los márgenes que tenías
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Cardrosarionow(),
                  SizedBox(width: 3),
                  Cardcalendar(),
                ],
              ),
              SizedBox(
                height: 40,
              ),
              Text(
                "Explorar",
                style: TextStyle(fontSize: 20),
              ),
              SizedBox(
                height: 15,
              ),
              Container(
                  margin: EdgeInsets.only(bottom: 35),
                  height: 150,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Cardexplorar(),
                      SizedBox(width: 5),
                      Cardexplorar(),
                      SizedBox(width: 5),
                      Cardexplorar(),
                    ],
                  )),
            ],
          )),
    );
  }
}
