import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/providers/misterioprovider.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/providers/santosprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/Srosario_View/widget/viewMisteriocontenido.dart';
import 'package:mi_app_oraciones/views/eventos_View/cardSanto.dart';
import 'package:mi_app_oraciones/widgets/QAacordeon.dart';
import 'package:mi_app_oraciones/widgets/cardRosario.dart';
import 'package:mi_app_oraciones/widgets/cardpromesa.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:vibration/vibration.dart';
import 'package:visibility_detector/visibility_detector.dart';

class Srosario extends StatefulWidget {
  const Srosario({super.key});

  @override
  State<Srosario> createState() => _SrosarioState();
}

List<String> listaMisterios = [
  "Gozosos",
  "Gloriosos",
  "Dolorosos",
  "Luminosos"
];

const List<Map<String, dynamic>> promesasRosario = [
  {
    "id": 1,
    "promesa":
        "Quien me sirva constantemente rezando mi Rosario, recibirá cualquier gracia especial."
  },
  {
    "id": 2,
    "promesa":
        "Prometo mi especialísima protección y grandes beneficios a los que devotamente recen mi Rosario."
  },
  {
    "id": 3,
    "promesa":
        "El Rosario será un escudo fuertísimo contra el infierno, destruirá los vicios, librará de los pecados y abatirá las herejías."
  },
  {
    "id": 4,
    "promesa":
        "El Rosario hará germinar las virtudes y las buenas obras, y obtendrá a las almas la más copiosa misericordia divina."
  },
  {
    "id": 5,
    "promesa": "El alma que se encomiende a mí por el Rosario no perecerá."
  },
  {
    "id": 6,
    "promesa":
        "Quien rece devotamente mi Rosario, considerando sus sagrados misterios, no se verá oprimido por la desgracia, ni morirá de muerte desdichada."
  },
  {
    "id": 7,
    "promesa":
        "Los verdaderos devotos de mi Rosario no morirán sin los auxilios de la Iglesia."
  },
  {
    "id": 8,
    "promesa":
        "Quiero que los que rezan mi Rosario tengan en vida y en muerte la luz y la plenitud de la gracia."
  },
  {
    "id": 9,
    "promesa":
        "Libraré pronto del purgatorio a las almas devotas de mi Rosario."
  },
  {
    "id": 10,
    "promesa":
        "Los hijos verdaderos de mi Rosario gozarán en el cielo de una gloria singular."
  },
  {
    "id": 11,
    "promesa":
        "Todo lo que se me pidiere por medio del Rosario se obtendrá prontamente."
  },
  {
    "id": 12,
    "promesa": "Socorreré en sus necesidades a los que propaguen mi Rosario."
  },
  {
    "id": 13,
    "promesa":
        "He obtenido de mi Hijo que todos los devotos del Rosario tengan por hermanos en la vida y en la muerte a los bienaventurados del cielo."
  },
  {
    "id": 14,
    "promesa":
        "Los que rezan mi Rosario son todos hijos míos muy amados y hermanos de mi unigénito Jesús."
  },
  {
    "id": 15,
    "promesa":
        "La devoción a mi Rosario es una señal manifiesta de predestinación a la gloria."
  }
];

const List<Map<String, dynamic>> promesasRosarioResumidas = [
  {"id": 1, "promesa": "Recibirás cualquier gracia especial que me pidas."},
  {
    "id": 2,
    "promesa": "Prometo mi protección y grandes beneficios por tu devoción."
  },
  {"id": 3, "promesa": "El Rosario será un escudo contra el mal y los vicios."},
  {
    "id": 4,
    "promesa": "Hará germinar las virtudes y obtendrá la misericordia divina."
  },
  {
    "id": 5,
    "promesa": "El alma que se me encomiende por el Rosario no perecerá."
  },
  {
    "id": 6,
    "promesa": "No morirás sin auxilio ni serás oprimido por la desgracia."
  },
  {
    "id": 7,
    "promesa":
        "Los verdaderos devotos no morirán sin los auxilios de la Iglesia."
  },
  {
    "id": 8,
    "promesa": "Tendrás en vida y muerte la luz y la plenitud de la gracia."
  },
  {
    "id": 9,
    "promesa": "Libraré pronto del purgatorio a los devotos de mi Rosario."
  },
  {
    "id": 10,
    "promesa":
        "Los hijos del Rosario gozarán en el cielo de una gloria singular."
  },
  {
    "id": 11,
    "promesa": "Obtendrás pronto todo lo que me pidas por medio del Rosario."
  },
  {
    "id": 12,
    "promesa": "Socorreré en sus necesidades a los que propaguen mi Rosario."
  },
  {
    "id": 13,
    "promesa": "Tendrás por hermanos a los santos en vida y en muerte."
  },
  {
    "id": 14,
    "promesa":
        "Los que rezan el Rosario son mis hijos amados y hermanos de Jesús."
  },
  {
    "id": 15,
    "promesa": "La devoción al Rosario es señal de predestinación a la gloria."
  }
];

// 1. Configurar el formato para el nombre del día ("EEEE" da el nombre completo)

// 2. Obtener el día de la fecha actual
final String nombreDia =
    DateFormat('EEEE', 'es_ES').format(DateTime.now()).toLowerCase();

int index = 0;

int obtenerMisterioDelDia() {
  final String dia =
      DateFormat('EEEE', 'es_ES').format(DateTime.now()).toLowerCase();

  if (dia == "lunes" || dia == "sábado") return 0;
  if (dia == "martes" || dia == "viernes") return 2;
  if (dia == "jueves") return 3;
  return 1;
}

Timer? _timer;

PageController _santosController = PageController();
int indiceSantoActual = 0;
PageController _mController = PageController();

class _SrosarioState extends State<Srosario> {
  @override
  void initState() {
    super.initState();

    // 1. Inicializamos el controlador en una página alta para el scroll infinito
    _santosController = PageController(
      initialPage: 500 * promesasRosarioResumidas.length,
      viewportFraction: 0.9,
    );

    _mController = PageController(
      initialPage: 0,
      viewportFraction: 1.0,
    );
    _iniciarTimer();
  }

  void _iniciarTimer() {
    // Cancelamos cualquier timer previo para que no haya duplicados
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_santosController.hasClients) {
        _santosController.nextPage(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cancelamos el timer
    _santosController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    switch (nombreDia.toLowerCase()) {
      case "lunes":
        index = 1;
        break;
    }

    final nav = Provider.of<NavigationProvider>(context);
    final mp = Provider.of<MisterioProvider>(context);

    // 1. Si el Provider está cargando, mostramos un indicador y detenemos la lógica del popup
    if (mp.cargando) {
      return const Scaffold(
        extendBody: false, // Asegúrate de que esto sea FALSE
        body: Center(
            child: CircularProgressIndicator(color: AppColors.primaryColor)),
      );
    }

    // 2. Una vez que cargó (mp.cargando es false), ejecutamos la lógica del popup
    if (nav.currentIndex == 2 && !nav.misterioMostrado) {
      print("miserio mostrado :: ${nav.misterioMostrado}");
      if (mp.misterioDeHoy != null) {
        nav.marcarComoMostrado();
        Future.microtask(() async {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            // nav.marcarComoMostrado(); // Marcamos para que no se repita
          });

          mp.defmisterioselect = mp.misterioDeHoy!;
          // Vibración y Apertura (Igual que antes)
          if (await Vibration.hasVibrator() ?? false) {
            Vibration.vibrate(duration: 20, amplitude: 128);
          }

          if (context.mounted) {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => MisterioSheet(grupo: mp.misterioDeHoy!),
            );
          }
        });
      }
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsetsGeometry.only(left: 20, right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 15,
            ),
            Text(
              textAlign: TextAlign.left,
              "A continuación encontrarás los cuatro misterios principales.\n \nCada uno representa momentos clave en la vida de Jesús y María, y nos ofrece  la oportunidad de reflexionar y meditar sobre su significado.",
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(
              height: 15,
            ),
            Container(
                margin: const EdgeInsets.symmetric(horizontal: 5),
                padding: EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors
                      .inactive, // Un fondo suave para resaltar el control
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,

                // padding: EdgeInsets.all(10),
                child: Text(
                  textAlign: TextAlign.center,
                  "Hoy ${nombreDia}\n meditamos los misterios ${listaMisterios[obtenerMisterioDelDia()]}.",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
                )),
            const SizedBox(
              height: 15,
            ),

            Consumer<MisterioProvider>(builder: (_, provider, __) {
              // ESTADO 1 → cargando
              if (provider.cargando) {
                return Center(
                  child: LoadingAnimationWidget.hexagonDots(
                      color: AppColors.primaryColor, size: 45),
                );
              }

              // ESTADO 3 → hay resultados
              // En tu sección de "hay resultados" del Santo del Día
              return Center(
                  child: Column(
                children: [
                  SizedBox(
                    width: 250,
                    height: 330,
                    child: PageView.builder(
                      controller: _mController,
                      // 1. Usamos el tamaño real de la lista
                      itemCount: provider.misterios.length,
                      onPageChanged: (index) {
                        // 2. Ya no necesitas el operador %, el index es directo
                        setState(() => indiceSantoActual = index);
                      },
                      itemBuilder: (_, i) {
                        // 3. Acceso directo al elemento por su posición
                        final misterio = provider.misterios[i];

                        return Cardrosario(
                          gm: misterio,
                          titulo: misterio.nombre,
                          dias: misterio.dias,
                        );
                      },
                    ),
                  ),
                  SmoothPageIndicator(
                    controller:
                        _mController, // El mismo controlador del PageView
                    count: provider.misterios.length,
                    effect: const ScrollingDotsEffect(
                      // Estilo moderno que se desplaza
                      activeDotColor: AppColors.primaryColor,
                      dotColor: Color.fromARGB(255, 193, 202, 207),
                      dotHeight: 8,
                      dotWidth: 8,
                    ),
                  )
                ],
              ));
            }),

            const SizedBox(
              height: 15,
            ),
            Text(
              "Las 15 Promesas de la Virgen María",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 15,
            ),
            Column(children: [
              // <--- IMPORTANTE: Expanded vuelve aquí

              // ESTADO 3 → hay resultados
              // En tu sección de "hay resultados" del Santo del Día

              SizedBox(
                  height: 170, // Ajusta según el alto de tu Card de Santo
                  child: VisibilityDetector(
                    key: Key('carrusel-promesas'),
                    onVisibilityChanged: (info) {
                      // Si la visibilidad es 0, el usuario cambió de pestaña
                      if (info.visibleFraction == 0) {
                        _timer?.cancel(); // Pausamos el timer

                        print("pausando timer");
                      } else {
                        // Si vuelve a ser visible, reiniciamos el timer
// Usamos jumpToPage(0) para que empiece desde el inicio
                        if (_mController.hasClients) {
                          _mController.animateToPage(
                            0,
                            duration: const Duration(
                                milliseconds:
                                    800), // Controla la velocidad aquí
                            curve: Curves
                                .easeInOutQuart, // Una curva suave al iniciar y frenar
                          );
                        }
                        _iniciarTimer();
                      }
                    },
                    child: PageView.builder(
                      controller: _santosController,
                      // Usamos un número muy grande para simular infinito
                      itemCount: 10000,
                      onPageChanged: (index) {
                        // El índice real para tus indicadores (dots) se obtiene con el residuo
                        setState(() => indiceSantoActual =
                            index % promesasRosarioResumidas.length);
                      },
                      itemBuilder: (_, i) {
                        // AQUÍ ESTÁ EL TRUCO: Usamos el operador % para que el índice siempre esté entre 0 y 14
                        final promesaMap = promesasRosarioResumidas[
                            i % promesasRosarioResumidas.length];

                        return Cardpromesa(
                          titulo: "Promesa #${promesaMap['id']}",
                          contenido: promesaMap['promesa'],
                        );
                      },
                    ),
                  )),

              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: SmoothPageIndicator(
                    controller:
                        _santosController, // El mismo controlador del PageView
                    count: promesasRosario.length,
                    effect: const ScrollingDotsEffect(
                      // Estilo moderno que se desplaza
                      activeDotColor: AppColors.primaryColor,
                      dotColor: Color.fromARGB(255, 193, 202, 207),
                      dotHeight: 8,
                      dotWidth: 8,
                    ),
                  ))
            ]),

            // Dentro de tu Column principal
            const SizedBox(height: 20),
            const Text(
              "Preguntas Frecuentes",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const RosarioFAQ(), // Aquí llamas al widget que creamos arriba
            const SizedBox(height: 30), // Espacio final
          ],
        ),
      ),
    );
  }
}
