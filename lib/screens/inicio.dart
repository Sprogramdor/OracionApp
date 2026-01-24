import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/views/home_View/widget/cardCalendar.dart';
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
  Widget build(BuildContext context) {
    final saludo = obtenerSaludo();
    return Container(
      padding: EdgeInsets.only(left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 25,
          ),
          Text(
            saludo,
            style: TextStyle(fontSize: 26),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              height: 59,
            ),
            Text(
              "Oración sugerida",
              style: TextStyle(fontSize: 18),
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
            height: 50,
          ),
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 255, 255),
                borderRadius: BorderRadius.circular(16)),
          ),
          SizedBox(
            height: 50,
          ),
          Row(
            children: [
              Cardrosarionow(),
              Spacer(),
              Cardcalendar(),
            ],
          )
        ],
      ),
    );
  }
}
