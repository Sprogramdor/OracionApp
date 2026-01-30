import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/providers/lecturamodeprovider.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/screens/evangelio.dart';
import 'package:mi_app_oraciones/screens/inicio.dart';
import 'package:mi_app_oraciones/screens/srosario.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/evangelio_View/widget/fontSize.dart';
import 'package:mi_app_oraciones/widgets/ajustesSheet.dart';
import 'package:mi_app_oraciones/widgets/lecturamode.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/config.dart';

import 'screens/eventos.dart';
import 'screens/Oraciones.dart';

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
    const Oraciones(),
    const Evangelio(),
    const Srosario(),
    const Eventos()
  ];
  List<String> titulos = [
    'Paz y Bien',
    'Oraciones',
    'Evangelio',
    'Santo Rosario',
    'Eventos'
  ];

  @override
  void initState() {
    super.initState();
  }

  void limpiarPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  void loadpref() async {
    final prefs = await SharedPreferences.getInstance();

    double? fp = prefs.getDouble("OracionF");

    print("FUENTE TAMAÑO $fp");
  }

  @override
  Widget build(BuildContext context) {
    final colorRead = context.watch<LecturaProvider>();
    final navProvider = Provider.of<NavigationProvider>(context);

    return PopScope(
        canPop: navProvider.currentIndex ==
            0, // Si es 0, permite salir. Si no, bloquea el "pop".
        onPopInvokedWithResult: (didPop, result) {
          // Si ya salió (didPop es true), no hacemos nada
          if (didPop) return;

          // Si no ha salido (porque el índice no era 0), regresamos al primer ítem
          setState(() {
            //  pagindex = 0;
            navProvider.cambiarTab(0);
          });
        },
        child: Scaffold(
          backgroundColor: navProvider.currentIndex == 2
              ? colorRead.colorselect
              : AppColors.backgroundColor,
//Color.fromARGB(255, 235, 246, 251),
          appBar: AppBar(
            actions: [
              if (navProvider.currentIndex == 0)
                IconButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled:
                            true, // Requerido para DraggableScrollableSheet
                        backgroundColor: Colors
                            .transparent, // Para ver los bordes redondeados
                        builder: (context) => Ajustessheet(),
                      );
                    },
                    icon: Icon(Icons.settings)),
              if (navProvider.currentIndex == 2)
                Container(
                  padding: const EdgeInsets.only(right: 15),
                  margin: const EdgeInsets.only(left: 80),
                  decoration: BoxDecoration(
                    //color: Color.fromARGB(255, 251, 166, 166),
                    borderRadius:
                        BorderRadius.circular(13), // Bordes redondeados
                  ),
                  child: Row(
                    children: [
                      IconButton(
                          tooltip: 'Color de página',
                          onPressed: () {
                            showModalBottomSheet(
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(25)),
                              ),
                              context: context,
                              builder: (_) => const lecturaButtomSheet(
                                nameColor: "ColorLecture",
                              ),
                            );
                          },
                          icon: Icon(
                            CupertinoIcons.brightness,
                            color: colorRead.fontcolort,
                          )),
                      IconButton(
                          tooltip: 'Tamaño de letra',
                          color: Colors.white,
                          onPressed: () {
                            // _mostrarSelectorDeFuente(context);
                            showModalBottomSheet(
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(25)),
                              ),
                              context: context,
                              builder: (_) => const sizeButtomSheet(
                                nameFontSize: "OracionF",
                              ),
                            );
                          },
                          icon: Icon(
                            CupertinoIcons.textformat_size,
                            color: colorRead.fontcolort,
                          )),
                    ],
                  ),
                ),
            ],
            surfaceTintColor: navProvider.currentIndex != 2
                ? Colors.white
                : colorRead.colorselect,
            backgroundColor: navProvider.currentIndex == 2
                ? colorRead.colorselect
                : AppColors.backgroundColor,
            title: Text(titulos[navProvider.currentIndex]),
            titleTextStyle: TextStyle(
                fontSize: 26,
                color: navProvider.currentIndex == 2
                    ? colorRead.fontcolort
                    : Colors.black,
                fontWeight: FontWeight.w400),
          ),
          body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: IndexedStack(
                  index: navProvider.currentIndex,
                  children: _pags)), //_pags[pagindex]

          bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: Colors.white, // Fondo blanco para la barra
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08), // Sombra muy suave
                    blurRadius: 10, // Qué tan difuminada es
                    offset: const Offset(
                        0, -5), // EL TRUCO: -5 hace que la sombra suba
                  ),
                ],
              ),
              child: BottomNavigationBar(
                  showSelectedLabels: true,
                  showUnselectedLabels: false,
                  type: BottomNavigationBarType.fixed, // 👈 CLAVE
                  backgroundColor: const Color.fromARGB(255, 255, 255,
                      255), // const Color.fromARGB(255, 209, 233, 248), // o el color que tú uses
                  selectedItemColor: const Color.fromARGB(255, 12, 112, 179)
                      .withOpacity(1), // color cuando está activo
                  unselectedItemColor: const Color.fromARGB(
                      255, 46, 46, 46), // color cuando no está activo
                  onTap: (index) {
                    setState(() {
                      //pagindex = index;
                      navProvider.cambiarTab(index);
                    });
                  },
                  currentIndex: navProvider.currentIndex,
                  selectedLabelStyle:
                      const TextStyle(fontWeight: FontWeight.bold),
                  unselectedLabelStyle:
                      const TextStyle(fontWeight: FontWeight.normal),
                  items: [
                    BottomNavigationBarItem(
                        backgroundColor:
                            const Color.fromARGB(255, 224, 244, 255),
                        icon: Icon(
                          Icons.home,
                          weight: 26,
                        ),
                        activeIcon: Icon(
                          Icons.home,
                          weight: 26,
                          color: AppColors.primaryColor,
                        ),
                        label: "Inicio"),
                    BottomNavigationBarItem(
                        backgroundColor:
                            const Color.fromARGB(255, 224, 244, 255),
                        icon: Image.asset(
                          'assets/icons/r3.png',
                          width: 26,
                          height: 26,
                        ),
                        activeIcon: Image.asset(
                          'assets/icons/r1.png',
                          width: 26,
                          height: 26,
                        ),
                        label: "Oraciones"),
                    BottomNavigationBarItem(
                        icon: Image.asset(
                          'assets/icons/bible_unselected2.png',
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
                        icon: Image.asset(
                          'assets/icons/rosary23.png',
                          width: 26,
                          height: 26,
                        ),
                        activeIcon: Image.asset(
                          'assets/icons/rosary235.png',
                          width: 26,
                          height: 26,
                        ),
                        label: "Santo Rosario"),
                    const BottomNavigationBarItem(
                        icon: Icon(Icons.calendar_month_sharp),
                        label: "Eventos"),
                  ])),
        ));
  }
}
