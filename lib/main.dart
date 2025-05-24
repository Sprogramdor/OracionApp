import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mi_app_oraciones/screens/config.dart';
import 'package:mi_app_oraciones/screens/evangelio.dart';
import 'package:mi_app_oraciones/screens/eventos.dart';
import 'package:mi_app_oraciones/screens/home.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';

void main() async {
  // Asegura que todo esté inicializado antes de que comience la aplicación
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting(
      'es', null); // Inicializa la localización para español
  await PreferencesViewModel().init();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int pagindex = 0;

  List<Widget> _pags = [Home(), Evangelio(), Eventos(), Config()];
  List<String> titulos = ['Oraciones', 'Evangelio', 'Eventos', 'Configuración'];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Material App',
      home: Scaffold(
        backgroundColor: pagindex == 1
            ? const Color.fromARGB(255, 255, 253, 235)
            : Colors.white,
        appBar: AppBar(
          surfaceTintColor: Colors.white,
          backgroundColor: pagindex == 1
              ? const Color.fromARGB(255, 255, 249, 232)
              : Colors.white,
          title: Text(titulos[pagindex]),
          titleTextStyle: TextStyle(
              fontSize: 26, color: Colors.black, fontWeight: FontWeight.bold),
        ),
        body: _pags[pagindex],
        bottomNavigationBar: BottomNavigationBar(
            backgroundColor: Colors.white, // o el color que tú uses
            selectedItemColor: Color(0xFFB96A00), // color cuando está activo
            unselectedItemColor: Colors.grey, // color cuando no está activo
            onTap: (index) {
              setState(() {
                pagindex = index;
              });
            },
            currentIndex: pagindex,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
            unselectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.normal),
            items: [
              const BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.book_fill), label: "Oraciones"),
              BottomNavigationBarItem(
                  icon: Image.asset(
                    'assets/icons/bible_unselected.png',
                    width: 26,
                    height: 26,
                  ),
                  activeIcon: Image.asset(
                    'assets/icons/bible_selected.png',
                    width: 26,
                    height: 26,
                  ),
                  label: "Evangelio"),
              BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.calendar_today), label: "Eventos"),
              BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.gear_alt_fill),
                  label: "Configuración")
            ]),
      ),
    );
  }
}
