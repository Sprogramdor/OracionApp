import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/providers/ttsprovider.dart';
import 'package:mi_app_oraciones/screens/evangelio.dart';
import 'package:mi_app_oraciones/utils/funciones.dart';
import 'package:mi_app_oraciones/viewModel/OracionViewModel.dart';
import 'package:mi_app_oraciones/views/evangelio_View/widget/fontSize.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/config.dart';

import 'screens/eventos.dart';
import 'screens/home.dart';

class Mainapp extends StatefulWidget {
  const Mainapp({super.key});

  @override
  State<Mainapp> createState() => _MainappState();
}

class _MainappState extends State<Mainapp> {
  int pagindex = 0;
  bool mostrarMenu =
      true; // Aquí controlas cuándo mostrar el ícono de los tres puntos

  final List<Widget> _pags = [
    const Home(),
    const Evangelio(),
    const Config(),
    const Eventos()
  ];
  List<String> titulos = ['Oraciones', 'Evangelio', 'Santo Rosario', 'Eventos'];

  @override
  void initState() {
    super.initState();
    //limpiarPrefs(); //
    /* final orvm = Provider.of<OracionProvider>(context, listen: false);
    orvm.descaOraciones();*/

    Future.microtask(() {
      final provider = context.read<OracionProvider>();
      provider.descaOraciones(); // SIN await, todo bien

      //final ttsProv = context.read<TtsProvider>();
      //ttsProv.init();
    });

    // 👈 aquí llamas al método
  }

  void limpiarPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print("🔥 SharedPreferences borrados");
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        onPopInvoked: (didPop) {
          final focus = FocusManager.instance.primaryFocus;

          if (focus != null && focus.hasFocus) {
            // 🔥 ESTA ES LA CLAVE
            FocusScope.of(context).requestFocus(FocusNode());

            return; // no salir
          }
        },
        canPop: true, // permite retroceder normalmente
        child: Scaffold(
          backgroundColor: pagindex == 1
              ? const Color.fromARGB(255, 255, 249, 232)
              : const Color(0xFFE9EDF6),
//Color.fromARGB(255, 235, 246, 251),
          appBar: AppBar(
            actions: [
              if (pagindex == 0)
                PopupMenuButton<String>(
                  color: Colors.white,
                  onSelected: (value) {
                    if (value == 'opcion1') {
                      // Acción para opción 1
                    } else if (value == 'opcion2') {
                      // Acción para opción 2
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'opcion1',
                      child: Text('Opción 1'),
                    ),
                    const PopupMenuItem<String>(
                      value: 'opcion2',
                      child: Text('Opción 2'),
                    ),
                  ],
                ),
              if (pagindex == 1)
                Container(
                  padding: const EdgeInsets.only(right: 15),
                  margin: const EdgeInsets.only(left: 80),
                  decoration: BoxDecoration(
                    //color: Color.fromARGB(255, 251, 166, 166),
                    borderRadius:
                        BorderRadius.circular(13), // Bordes redondeados
                  ),
                  child: IconButton(
                      color: Colors.white,
                      onPressed: () {
                        // _mostrarSelectorDeFuente(context);
                        showModalBottomSheet(
                          shape: const RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(25)),
                          ),
                          context: context,
                          builder: (_) => const sizeButtomSheet(
                            nameFontSize: "evangelioF",
                          ),
                        );
                      },
                      icon: const Icon(
                        CupertinoIcons.textformat_size,
                        color: Color.fromARGB(255, 0, 0, 0),
                      )),
                )
            ],
            surfaceTintColor: Colors.white,
            backgroundColor: pagindex == 1
                ? const Color.fromARGB(255, 255, 249, 232)
                : const Color(0xFFE9EDF6),
            title: Text(titulos[pagindex]),
            titleTextStyle: const TextStyle(
                fontSize: 26, color: Colors.black, fontWeight: FontWeight.bold),
          ),
          body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: _pags[pagindex]),
          bottomNavigationBar: BottomNavigationBar(
              backgroundColor: const Color.fromARGB(
                  255, 235, 246, 251), // o el color que tú uses
              selectedItemColor: const Color.fromARGB(255, 19, 139, 237)
                  .withOpacity(1), // color cuando está activo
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
                const BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.gear_alt_fill),
                    label: "Santo Rosario"),
                const BottomNavigationBarItem(
                    icon: Icon(CupertinoIcons.calendar_today),
                    label: "Eventos"),
              ]),
        ));
  }
}
