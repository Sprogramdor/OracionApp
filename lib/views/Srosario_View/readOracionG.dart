import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:android_intent_plus/android_intent.dart';
import 'package:animations/animations.dart';
import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';

import 'package:flutter_svg/svg.dart';

import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/lecturamodeprovider.dart';
import 'package:mi_app_oraciones/providers/misterioprovider.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/providers/ttsprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

import 'package:mi_app_oraciones/views/Srosario_View/widget/barTittle.dart';
import 'package:vibration/vibration.dart';

import 'package:mi_app_oraciones/views/Srosario_View/widget/viewReflexion.dart';
import 'package:mi_app_oraciones/widgets/lecturamode.dart';
import 'package:open_settings_plus/core/open_settings_plus.dart';
import 'package:provider/provider.dart';

import 'package:segmented_button_slide/segmented_button_slide.dart';
import 'package:vibration/vibration_presets.dart';

import '../../viewModel/sharedPreference.dart';
import '../evangelio_View/widget/fontSize.dart';

import 'package:android_intent_plus/flag.dart' as intent_flags;

class ReadoracionG extends StatefulWidget {
  int step;

  ReadoracionG({super.key, required this.step});

  @override
  State<ReadoracionG> createState() => _ReadoracionGState();
}

class _ReadoracionGState extends State<ReadoracionG> {
  final pref = PreferencesViewModel();
  double fontSizeN = 16; //
  double mediaQ = 1.2;
  QuillController controller = QuillController.basic();
  late Oracion oracionActual;
  int opcionSeleccionada = 0;
  late TtsProvider ttspeak;
  late NavigationProvider np;
  late OracionProvider ora;
  late MisterioProvider mp;
  bool isLatin = false;
  final PageController _pageController = PageController();
  late List<Oracion> orlist;

  bool pag = false;
  late String titulo;
  late String tip;
  late int paso;

  bool _visib = true;
  // TTSManager tts = TTSManager();
  OpenSettingsPlusAndroid settings = OpenSettingsPlusAndroid();
  int _indiceActual = 0;
// Abrir la configuración general de Idioma
  double _opacidadIdioma = 1.0;
  String ttsSettingsAction = 'android.settings.TTS_SETTINGS';
  final ScrollController _scrollController = ScrollController();

  late List<Map<String, dynamic>> miEstructura;
  late int currentStep;

  Future<void> tryopenTtsSettings(BuildContext context) async {
    if (!Platform.isAndroid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Funciona solo en Android.')),
      );
      return;
    }

    const intent = AndroidIntent(
      action: 'android.settings.ACCESSIBILITY_SETTINGS',
      flags: <int>[
        intent_flags.Flag.FLAG_ACTIVITY_NEW_TASK,
      ],
    );

    try {
      await intent.launch();
    } catch (e) {
      print('Error al abrir TTS: $e');
      /*ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir TTS.')),*/
    }
  }

  Future<void> openAnyTtsSettings(BuildContext context) async {
    if (!Platform.isAndroid) return;

    // Lista de intents + nombre amigable para mostrar
    final intents = <Map<String, dynamic>>[
      {
        'name': 'TTS_SETTINGS',
        'intent': AndroidIntent(
          action: 'android.settings.TTS_SETTINGS',
          flags: <int>[intent_flags.Flag.FLAG_ACTIVITY_NEW_TASK],
        ),
      },
      {
        'name': 'ACCESSIBILITY_SETTINGS',
        'intent': AndroidIntent(
          action: 'android.settings.ACCESSIBILITY_SETTINGS',
          flags: <int>[intent_flags.Flag.FLAG_ACTIVITY_NEW_TASK],
        ),
      },
      {
        'name': 'LOCALE_SETTINGS',
        'intent': AndroidIntent(
          action: 'android.settings.LOCALE_SETTINGS',
          flags: <int>[intent_flags.Flag.FLAG_ACTIVITY_NEW_TASK],
        ),
      },
      {
        'name': 'APPLICATION_SETTINGS',
        'intent': AndroidIntent(
          action: 'android.settings.APPLICATION_SETTINGS',
          flags: <int>[intent_flags.Flag.FLAG_ACTIVITY_NEW_TASK],
        ),
      },
    ];

    for (final item in intents) {
      final intent = item['intent'] as AndroidIntent;
      final name = item['name'] as String;

      try {
        await intent.launch();

        // Si funcionó, muestra cuál fue
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Abierto: $name')),
        );

        return;
      } catch (_) {
        // Ignorar y probar el siguiente
      }
    }

    // Si ninguno funcionó
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text("No se pudo abrir ninguna configuración relacionada.")),
    );
  }

  @override
  void initState() {
    super.initState();

    fontSizeN = pref.obtenerPreferencia('FontSize') ?? 18;
    // oracionActual = widget.or!;

    //controller.document = Document.fromJson(oracionActual.contenido);
    controller.readOnly = true;

    ttspeak = context.read<TtsProvider>();
    ora = context.read<OracionProvider>();
    mp = context.read<MisterioProvider>();
    np = context.read<NavigationProvider>();
    currentStep = np.currentStepp;
    _indiceActual = 0;
    if (currentStep == 0) {
      oracionActual = ora.oracionesRosario[_indiceActual];
      orlist = ora.oracionesRosario;
      print("Entre en step 0  ");
    } else {
      oracionActual = ora.oracionesRosario[_indiceActual];
    }

    controller.document = Document.fromJson(oracionActual.contenido);

    miEstructura = [
      // Metes manualmente lo que quieras al inicio
      {
        "titulo": "Oraciones Iniciales",
        "sub": "Señal de la Cruz, Acto de Contrición y Credo.",
        "uid": 0,
        "now": false
      },

      // Metes los misterios recorriendo tu objeto dinámico
      ...mp.misterioNow.misterios.map((m) => {
            "titulo": m.orden, // Ej: "Primer Misterio"
            "sub": m.nombre, // Ej: "La Agonía en el huerto"
            "uid": m.id,
            "now": false
          }),

      // Metes manualmente lo que quieras al final
      {
        "titulo": "Oraciones Finales",
        "sub": "La Salve y oración por las intenciones del Papa.",
        "uid": 6,
        "now": false
      },
      /*{
        "titulo": "Letanias Lauretanas",
        "sub": "Ruega por nosotros, Santa Madre de Dios.",
        "uid": 7,
        "now": false
      },*/
    ];

    for (var m in miEstructura) {
      // ---Convertimos el uid a int (si es String) para comparar
      int currentUid = m["uid"];

      // Si el UID es menor o igual al step actual, lo marcamos como activo
      if (currentUid == currentStep) {
        setState(() {
          titulo = m["titulo"];
          paso = m["uid"];
        });
      }
    }
    Future.microtask(() async {
      ttspeak.init();
    });
    setState(() {
      switch (fontSizeN) {
        case 10:
          mediaQ = 0.9;
          break;

        case 16:
          mediaQ = 1.2;
          break;
        case 22:
          mediaQ = 1.6;
          break;

        case 26:
          mediaQ = 1.8;
          break;
        default:
          mediaQ = 1.2;
        // código si no coincide ningún caso
      }
    });
  }

  void moreStep(int stepc, NavigationProvider nvp) {
    for (var m in miEstructura) {
      // ---Convertimos el uid a int (si es String) para comparar
      int currentUid = m["uid"];

      // Si el UID es menor o igual al step actual, lo marcamos como activo
      if (currentUid == stepc) {
        setState(() {
          nvp.changeTitle(m["titulo"]);
          nvp.changePaso(m["uid"]);
          nvp.changeIndex(0);
          ora.conflista(m["uid"]);
        });
      }
    }
  }

  void cargarStep(int step, NavigationProvider nvp) {
    //_indiceActual = nvp.rIndex;
    nvp.changeIndex(0);
    ora.conflista(nvp.currentStepp);
    nvp.changeStep(step);
//currentStep
    if (step == 0) {
      oracionActual = ora.todoRosario[_indiceActual];
      orlist = ora.todoRosario;
      print("Entre en step 0 ${orlist.length}");
    }
    if (step > 5) {
      oracionActual = ora.oracionesRosarioF[_indiceActual];
      orlist = ora.todoRosario;
      print("Entre en step >5 ${orlist.length}");
    }
    if (step >= 1 && step <= 5) {
      oracionActual = ora.oracionesRosarioM[_indiceActual];
      orlist = ora.todoRosario;
      print("Entre en step >=1 <=5 ${orlist.length}");
    }

    controller.document = Document.fromJson(oracionActual.contenido);
  }

  @override
  void dispose() {
    super.dispose();
    ttspeak.stop();
    _indiceActual = 0;
    _scrollController.dispose();
    currentStep = 0;
  }

  void _mostrarSelectorDeFuente(BuildContext context) {
    // _mostrarSelectorDeFuente(context);
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      context: context,
      builder: (_) => const sizeButtomSheet(
        nameFontSize: "OracionF",
      ),
    );
  }

  void _mostrarSelectorColor(BuildContext context) {
    // _mostrarSelectorDeFuente(context);
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      context: context,
      builder: (_) => const lecturaButtomSheet(
        nameColor: "ColorLecture",
      ),
    );
  }

  void _cambiarPagina(int nuevoIndice, NavigationProvider nvp) {
    ttspeak.stop();

    if (nuevoIndice >= 0 && nuevoIndice < orlist.length) {
      setState(() {
        _scrollController.jumpTo(0); // Esto lo manda arriba instantáneamente
        // _indiceActual = nuevoIndice;
        nvp.changeIndex(nuevoIndice);
        _indiceActual = nvp.rIndex;
        //opcionSeleccionada = 0;
        //  isLatin = false;
        // 1. Cambiamos el contenido del Quill Controller
        //--------Esta linea debe actualizar con el provider de ListaReproduccion ------------------
        oracionActual = orlist[_indiceActual];

        controller.document = Document.fromJson(oracionActual.contenido);
        print("indice :${_indiceActual}");
        print(oracionActual.uid);
        print("STEP:${currentStep}");

        if (oracionActual.uid == "s5" && currentStep == 0) {
          oracionActual.recomendacion = "Se reza 3 Ave Marías";
        }
        if (oracionActual.uid == "s5" && currentStep != 0) {
          oracionActual.recomendacion = "";
          _visib = false;
        }
      });
    } else if (nuevoIndice >= orlist.length) {
      nvp.changeIndex(0);
      _indiceActual = nvp.rIndex;
      //opcionSeleccionada = 0;
      //  isLatin = false;
      // Si ya no hay más oraciones, saltas de pantalla
      // Navigator.pushNamed(context, '/misterios');
    }

    setState(() {
      if (opcionSeleccionada == 1) {
        controller.document = Document.fromJson(oracionActual.contenidolatin);
        _opacidadIdioma = 1.0;
        controller.readOnly = true;
        ttspeak.stop();
        isLatin = true;
      } else {
        controller.document = Document.fromJson(oracionActual.contenido);
        _opacidadIdioma = 1.0;
        controller.readOnly = true;
        isLatin = false;
      }
    });
  }

  Future<bool> _mostrarDialogoConfirmacion(BuildContext context) async {
    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(duration: 20, amplitude: 128);
    }
    // Usamos showModalBottomSheet en lugar de showDialog
    final bool? resultado = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize:
                MainAxisSize.min, // Hace que el alto se ajuste al contenido
            children: [
              // Línea gris decorativa en la parte superior (Handle)
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const Text(
                '¿Deseas Salir del Rosario?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Si sales ahora perderás el progreso actual del Rosario.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.blackColor,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  // Botón para quedarce
                  Expanded(
                      child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'Sí, salir',
                      style: TextStyle(fontSize: 16),
                    ),
                  )),
                  const SizedBox(width: 12),
                  // Botón para salir
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromARGB(255, 208, 206, 206),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Continuar',
                        style: TextStyle(color: Colors.black, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
              // Espacio extra para el área segura (notch) de iPhones/Androids modernos
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        );
      },
    );

    // Si 'resultado' es null (porque pulsó fuera), devolvemos false
    return resultado ?? false;
  }

  // Puedes poner esta función fuera de tu clase o dentro de una clase de utilidades
  void mostrarDialogoFinal(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            height: 280,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: const Color.fromARGB(255, 220, 228, 233)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "¡Rosario Completado!",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        "Una rosa por cada Ave María... has entregado hoy un jardín entero a los pies de la Virgen.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontStyle: FontStyle.italic, fontSize: 16),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        "Gracias por rezar el Santo Rosario con nosotros",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontStyle: FontStyle.italic, fontSize: 16),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Cierra el popup
                          Navigator.pop(
                              context); // Opcional: sale de la pantalla del rosario
                        },
                        child: const Text("Aceptar"),
                      )
                    ],
                  ),
                ),
                Positioned(
                    // Ajusta esta posición para que quede justo sobre el borde
                    top: 5,
                    left: 5,
                    //right: 10,
                    child: Transform.rotate(
                        angle: 137 * (math.pi / 180),
                        child: SvgPicture.asset(
                          'assets/rosa.svg',
                          fit: BoxFit.fitWidth,
                          height: 60,
                          width: 60,
                          alignment: Alignment.topCenter,
                          // 👈 Muestra la parte superior del SVG
                          // alignment: const Alignment(0.0, -0.5), // Ajuste fino manual (x, y)
                          // Esta es la clave:
                        ))),
                Positioned(
                    // Ajusta esta posición para que quede justo sobre el borde
                    top: 5,
                    right: 5,
                    //right: 10,
                    child: Transform.flip(
                        flipX: true, // 👈 Voltea horizontalmente
                        flipY: false,
                        child: Transform.rotate(
                            angle: 137 * (math.pi / 180),
                            child: SvgPicture.asset(
                              'assets/rosa.svg',
                              fit: BoxFit.fitWidth,
                              height: 60,
                              width: 60,
                              alignment: Alignment.topCenter,
                              // 👈 Muestra la parte superior del SVG
                              // alignment: const Alignment(0.0, -0.5), // Ajuste fino manual (x, y)
                              // Esta es la clave:
                            )))),
                Positioned(
                    // Ajusta esta posición para que quede justo sobre el borde
                    bottom: 5,
                    right: 5,
                    //right: 10,
                    child: Transform.flip(
                        flipX: false, // 👈 Voltea horizontalmente
                        flipY: true,
                        child: Transform.rotate(
                            angle: -137 * (math.pi / 180),
                            child: SvgPicture.asset(
                              'assets/rosa.svg',
                              fit: BoxFit.fitWidth,
                              height: 60,
                              width: 60,
                              alignment: Alignment.topCenter,
                              // 👈 Muestra la parte superior del SVG
                              // alignment: const Alignment(0.0, -0.5), // Ajuste fino manual (x, y)
                              // Esta es la clave:
                            )))),
                Positioned(
                    // Ajusta esta posición para que quede justo sobre el borde
                    bottom: 5,
                    left: 5,
                    //right: 10,
                    child: Transform.flip(
                        flipX: true, // 👈 Voltea horizontalmente
                        flipY: false,
                        child: Transform.flip(
                            flipX: true, // 👈 Voltea horizontalmente
                            flipY: true,
                            child: Transform.rotate(
                                angle: 137 * (math.pi / 180),
                                child: SvgPicture.asset(
                                  'assets/rosa.svg',
                                  fit: BoxFit.fitWidth,
                                  height: 60,
                                  width: 60,
                                  alignment: Alignment.topCenter,
                                  // 👈 Muestra la parte superior del SVG
                                  // alignment: const Alignment(0.0, -0.5), // Ajuste fino manual (x, y)
                                  // Esta es la clave:
                                )))))
              ],
            ),
          ),
        );
      },
    );
  }

// Esta función decide qué animación aplicar

  @override
  Widget build(BuildContext context) {
    final fuente = context.watch<FuenteProvider>();
    final colorRead = context.watch<LecturaProvider>();
    final nvp = context.watch<NavigationProvider>();

    orlist = ora.todoRosario;
    _indiceActual = nvp.rIndex;
    currentStep = nvp.currentStepp;
    oracionActual = orlist[_indiceActual];

    if (nvp.controllervalue) {
      controller.document = Document.fromJson(oracionActual.contenido);
      controller.readOnly = true;
      ttspeak.stop();
      // isLatin = false;
      if (opcionSeleccionada == 1) {
        controller.document = Document.fromJson(oracionActual.contenidolatin);
        controller.readOnly = true;
        ttspeak.stop();
        isLatin = true;
      } else {
        controller.document = Document.fromJson(oracionActual.contenido);
        controller.readOnly = true;
        isLatin = false;
      }
    }

    return PopScope(
        canPop: false, // Bloquea el retroceso automático
        onPopInvokedWithResult: (bool didPop, dynamic result) async {
          if (didPop) return; // Si ya se hizo el pop, no hacemos nada

          // AQUÍ TU LÓGICA PERSONALIZADA
          final bool debeSalir = await _mostrarDialogoConfirmacion(context);

          if (debeSalir && context.mounted) {
            Navigator.of(context)
                .pop(); // Salimos manualmente si el usuario confirma
          }
        },
        child: Scaffold(
            appBar: AppBar(
              surfaceTintColor: colorRead.colorselect,
              backgroundColor: colorRead.colorselect,
              leading: IconButton(
                icon:
                    Icon(Icons.arrow_back_ios_new, color: colorRead.fontcolort),
                tooltip: 'Salir',
                onPressed: () async {
                  final bool debeSalir =
                      await _mostrarDialogoConfirmacion(context);

                  if (debeSalir && context.mounted) {
                    Navigator.of(context)
                        .pop(); // Salimos manualmente si el usuario confirma
                  }
                },
              ),
              actions: [
                Container(
                    margin: EdgeInsets.only(right: 6),
                    height: 50,
                    width: 140,
                    child: SegmentedButtonSlide(
                      selectedEntry: opcionSeleccionada,
                      onChange: (selected) async {
                        if (await Vibration.hasVibrator()) {
                          Vibration.vibrate(duration: 20, amplitude: 128);
                        }
                        setState(() {
                          opcionSeleccionada = selected;

                          if (selected == 1) {
                            controller.document =
                                Document.fromJson(oracionActual.contenidolatin);
                            controller.readOnly = true;
                            ttspeak.stop();
                            isLatin = true;
                          } else {
                            controller.document =
                                Document.fromJson(oracionActual.contenido);
                            controller.readOnly = true;
                            isLatin = false;
                          }
                        });
                      },
                      entries: const [
                        SegmentedButtonSlideEntry(label: "Español"),
                        SegmentedButtonSlideEntry(label: "Latín"),
                      ],
                      colors: SegmentedButtonSlideColors(
                        barColor: Color.fromARGB(142, 165, 164, 164),
                        backgroundSelectedColor: colorRead.switchkcolor,
                      ),
                      margin: const EdgeInsets.only(
                          left: 10, right: 8, top: 10, bottom: 10),
                      height: 50,
                      padding: const EdgeInsets.all(5),
                      borderRadius: BorderRadius.circular(4),
                      selectedTextStyle: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colorRead.fontcolortS,
                      ),
                      unselectedTextStyle: TextStyle(
                        fontWeight: FontWeight.w400,
                        color: colorRead.fontSize != 3
                            ? colorRead.fontcolort
                            : const Color.fromARGB(255, 255, 255, 255),
                      ),
                    ))
              ],
            ),
            backgroundColor: colorRead.colorselect,
            bottomNavigationBar: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  height: 150,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        blurStyle: BlurStyle.normal,
                        color:
                            Colors.black.withOpacity(0.08), // Sombra muy suave
                        blurRadius: 10, // Qué tan difuminada es
                        offset: const Offset(
                            0, -5), // EL TRUCO: -5 hace que la sombra suba
                      )
                    ],
                    color: const Color.fromARGB(255, 231, 228, 228)
                        .withOpacity(0.3),
                    border: const Border(
                        top: BorderSide(color: Color.fromARGB(23, 15, 15, 15))),
                  ),
                  child: Column(
                    children: [
                      Bartittle(
                        context: context,
                        tituloPrincipal: nvp.titulo,
                        subtitulo: "",
                        miEstructura: miEstructura,
                        step: nvp.currentPaso,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Visibility(
                              visible: _indiceActual != 0,
                              child: IconButton(
                                  tooltip: "Anterior",
                                  icon: Icon(
                                    color: colorRead.fontcolort,
                                    Icons.chevron_left_rounded,
                                    size: 40,
                                  ),
                                  onPressed: () async {
                                    setState(() {
                                      pag = false;
                                    });
                                    if (await Vibration.hasVibrator()) {
                                      Vibration.vibrate(
                                          duration: 30, amplitude: 128);
                                    }
                                    if (_indiceActual > 0) {
                                      _cambiarPagina(_indiceActual - 1, nvp);
                                    }
                                  })),
                          SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: SizedBox(
                                  // Calculamos un ancho dinámico basado en la cantidad de oraciones
                                  width: _indiceActual == orlist.length - 1
                                      ? 160
                                      : 200,
                                  child: EasyStepper(
                                    internalPadding: 5,
                                    fitWidth: false,
                                    showTitle: false,
                                    activeStep:
                                        _indiceActual, // Tu variable de estado
                                    lineStyle: const LineStyle(
                                      lineLength: 10,
                                      lineType: LineType.normal,
                                      defaultLineColor: Colors.grey,
                                      finishedLineColor: Colors
                                          .blue, // La línea se pinta al avanzar
                                    ),
                                    stepRadius: 11,

                                    showLoadingAnimation: false,
                                    unreachedStepBackgroundColor:
                                        AppColors.whiteColor,
                                    finishedStepBackgroundColor: colorRead
                                        .stepOk, // El círculo se queda azul al pasar
                                    activeStepBackgroundColor:
                                        colorRead.stepcolor,

                                    steps: ora.todoRosario
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                      int index = entry.key;
                                      bool esUltimo =
                                          index == ora.todoRosario.length - 1;
                                      bool yaLlego = index <=
                                          _indiceActual; // Define si el paso está activo o completado

                                      return EasyStep(
                                        customStep: (esUltimo &&
                                                (nvp.currentStepp > 0 &&
                                                    nvp.currentStepp <= 5))
                                            ? SvgPicture.asset(
                                                'assets/crux.svg',
                                                height: 30,
                                                // Cambia el color del SVG dinámicamente
                                                colorFilter: ColorFilter.mode(
                                                  yaLlego
                                                      ? colorRead.crux
                                                      : colorRead.fontcolort,
                                                  BlendMode.srcIn,
                                                ),
                                              )
                                            : CircleAvatar(
                                                radius: 15,
                                                backgroundColor:
                                                    index < _indiceActual
                                                        ? Colors.blue
                                                        : Colors.transparent,
                                                child: index < _indiceActual
                                                    ? const Icon(Icons.check,
                                                        color: Colors.white,
                                                        size: 17)
                                                    : Text(
                                                        '',
                                                        style: TextStyle(
                                                            color: index ==
                                                                    _indiceActual
                                                                ? Colors.white
                                                                : Colors.black),
                                                      ),
                                              ),
                                      );
                                    }).toList(),
                                  ))),
                          if (!(_indiceActual == orlist.length - 1))
                            IconButton(
                                tooltip: "Siguiente",
                                icon: Icon(
                                  color: colorRead.fontcolort,
                                  Icons.chevron_right_rounded,
                                  size: 40,
                                ),
                                onPressed: () async {
                                  //HapticFeedback.lightImpact();
                                  if (await Vibration.hasVibrator()) {
                                    Vibration.vibrate(
                                        duration: 30, amplitude: 128);
                                  }

                                  setState(() {
                                    pag = true;
                                  });
                                  _cambiarPagina(_indiceActual + 1, nvp);
                                }),
                          if (_indiceActual == orlist.length - 1)
                            ElevatedButton(
                              onPressed: () async {
                                _cambiarPagina(_indiceActual + 1, nvp);
                                if (await Vibration.hasVibrator()) {
                                  Vibration.vibrate(
                                      duration: 30, amplitude: 128);
                                }
                                print(
                                    "impro currentpaso +1: ${nvp.currentPaso + 1}");
                                // Una vez cerrado, navegamos
                                if ((nvp.currentPaso + 1) <= 5) {
                                  int st = currentStep == 0
                                      ? 1
                                      : nvp.currentPaso + 1;
                                  cargarStep(st, nvp);

                                  moreStep(nvp.currentStepp, nvp);

                                  print(
                                      "imprime provider : ${nvp.currentStepp}");

                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled:
                                        true, // Requerido para DraggableScrollableSheet
                                    backgroundColor: Colors
                                        .transparent, // Para ver los bordes redondeados
                                    builder: (context) => ReflexionSheet(
                                      miEstructura: miEstructura,
                                      step: nvp.currentStepp == 0
                                          ? 1
                                          : nvp.currentPaso,
                                    ),
                                  );
                                }
                                if (nvp.currentStepp == 6) {
                                  mostrarDialogoFinal(context);
                                }
                                if (nvp.currentStepp == 5) {
                                  ora.conflista(6);

                                  print(
                                      "imprime currenStep actualziado segun : ${nvp.currentStepp}");
                                  print(
                                      "imprime currentpaso actualziado segun : ${nvp.currentPaso}");
                                  nvp.changeStep(nvp.currentStepp + 1);
                                  //    nvp.changePaso(nvp.currentPaso + 1);
                                  moreStep(nvp.currentPaso + 1, nvp);

                                  cargarStep(nvp.currentStepp, nvp);
                                  print("cambiando desde la 5");
                                }
                              },
                              child: Text(nvp.currentStepp == 6
                                  ? "Finalizar"
                                  : "Continuar"),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            body: Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    controller: _scrollController, // <--- Conexión clave
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(
                          height: 5,
                        ),
                        AnimatedSwitcher(
                            duration: const Duration(
                                milliseconds: 700), // Duración de la entrada
                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                              // Comprobamos si el widget que se está procesando es el NUEVO
                              // (el que coincide con el índice actual)
                              final esNuevo =
                                  (child.key == ValueKey<int>(_indiceActual));

                              if (esNuevo && pag) {
                                //  print("es nuevo segun > ${pag}");
                                // Animación de entrada: Deslizamiento desde la derecha + Opacidad
                                return SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(-0.8,
                                        0.0), // Viene totalmente desde afuera (derecha)
                                    end: const Offset(0.0,
                                        0.0), // Asegúrate de que sea 0.0 explícito,
                                  ).animate(CurvedAnimation(
                                    parent: animation,
                                    curve: Curves
                                        .easeOutCubic, // Empieza rápido y frena suave
                                  )),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                );
                              }
                              if (esNuevo && !pag) {
                                //      print("No es nuevo segun > ${pag}");
                                // Para lo que sale: No hacemos nada, que se quede estático o desaparezca de golpe
                                // Usamos una transición de opacidad constante en 0 para que no estorbe
                                return SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.8,
                                        0.0), // Viene totalmente desde afuera (derecha)
                                    end: const Offset(0.0,
                                        0.0), // Asegúrate de que sea 0.0 explícito,
                                  ).animate(CurvedAnimation(
                                    parent: animation,
                                    curve: Curves
                                        .easeOutCubic, // Empieza rápido y frena suave
                                  )),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                );
                              } else {
                                // Para lo que sale: No hacemos nada, que se quede estático o desaparezca de golpe
                                // Usamos una transición de opacidad constante en 0 para que no estorbe
                                return FadeTransition(
                                  opacity: ConstantTween<double>(0.0)
                                      .animate(animation),
                                  child: child,
                                );
                              }
                            },
                            // 2. Tu código tal cual, solo agregamos la KEY al MediaQuery
                            child: MediaQuery(
                              key: ValueKey<int>(_indiceActual),
                              data: MediaQuery.of(context).copyWith(
                                  textScaler: TextScaler.linear(fuente.mediaQ)),
                              child: Container(
                                  height: fuente
                                      .sizeboxR, // Ajusta este valor según el alto de tus 2 líneas
                                  child: Text(
                                    textAlign: TextAlign.center,
                                    maxLines: 2, // Limitas a 2
                                    np.currentStepp == 0
                                        ? oracionActual.titulo +
                                            "\n" +
                                            oracionActual.recomendacion
                                        : oracionActual.titulo,
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: colorRead.fontcolort),
                                  )),
                            )),
                        //  const SizedBox(height: 15),
                        /* Visibility(
                            visible: oracionActual.recomendacion.isNotEmpty,
                            child:*/
                        /*  AnimatedSwitcher(
                            duration: const Duration(
                                milliseconds: 700), // Duración de la entrada
                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                              // Comprobamos si el widget que se está procesando es el NUEVO
                              // (el que coincide con el índice actual)
                              final esNuevo =
                                  (child.key == ValueKey<int>(_indiceActual));

                              if (esNuevo && pag) {
                                //  print("es nuevo segun > ${pag}");
                                // Animación de entrada: Deslizamiento desde la derecha + Opacidad
                                return SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(-0.8,
                                        0.0), // Viene totalmente desde afuera (derecha)
                                    end: const Offset(0.0,
                                        0.0), // Asegúrate de que sea 0.0 explícito,
                                  ).animate(CurvedAnimation(
                                    parent: animation,
                                    curve: Curves
                                        .easeOutCubic, // Empieza rápido y frena suave
                                  )),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                );
                              }
                              if (esNuevo && !pag) {
                                //  print("No es nuevo segun > ${pag}");
                                // Para lo que sale: No hacemos nada, que se quede estático o desaparezca de golpe
                                // Usamos una transición de opacidad constante en 0 para que no estorbe
                                return SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.8,
                                        0.0), // Viene totalmente desde afuera (derecha)
                                    end: const Offset(0.0,
                                        0.0), // Asegúrate de que sea 0.0 explícito,
                                  ).animate(CurvedAnimation(
                                    parent: animation,
                                    curve: Curves
                                        .easeOutCubic, // Empieza rápido y frena suave
                                  )),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                );
                              } else {
                                // Para lo que sale: No hacemos nada, que se quede estático o desaparezca de golpe
                                // Usamos una transición de opacidad constante en 0 para que no estorbe
                                return FadeTransition(
                                  opacity: ConstantTween<double>(0.0)
                                      .animate(animation),
                                  child: child,
                                );
                              }
                            },
                            // 2. Tu código tal cual, solo agregamos la KEY al MediaQuery
                            child: MediaQuery(
                              key: ValueKey<int>(_indiceActual),
                              data: MediaQuery.of(context).copyWith(
                                  textScaler: TextScaler.linear(fuente.mediaQ)),
                              child: Padding(
                                  padding: EdgeInsetsGeometry.only(
                                      left: 8, right: 8),
                                  child: Visibility(
                                      //color: Colors.amber,
                                      visible: _visib,
                                      child: Text(
                                        textAlign: TextAlign.center,
                                        oracionActual.recomendacion,
                                        style: TextStyle(
                                            fontStyle: FontStyle.italic,
                                            fontSize: 11,
                                            color: oracionActual
                                                    .recomendacion.isEmpty
                                                ? colorRead.colorselect
                                                : colorRead.fontcolort),
                                      ))),
                            )),*/
                        const SizedBox(height: 10),
                        // 1. SWITCHER EXTERIOR (Para Navegación: Adelante/Atrás)
                        AnimatedSwitcher(
                            duration: const Duration(
                                milliseconds: 700), // Duración de la entrada

                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                              // Comprobamos si el widget que se está procesando es el NUEVO

                              // (el que coincide con el índice actual)

                              final esNuevo = (child.key ==
                                  ValueKey("page_${_indiceActual}"));

                              if (esNuevo && pag) {
                                print("es nuevo segun > ${pag}");

                                // Animación de entrada: Deslizamiento desde la derecha + Opacidad

                                return SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(-0.8,
                                        0.0), // Viene totalmente desde afuera (derecha)

                                    end: const Offset(0.0,
                                        0.0), // Asegúrate de que sea 0.0 explícito,
                                  ).animate(CurvedAnimation(
                                    parent: animation,

                                    curve: Curves
                                        .easeOutCubic, // Empieza rápido y frena suave
                                  )),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                );
                              }

                              if (esNuevo && !pag) {
                                print(
                                    "No es nuevo segun > ${pag} ${opcionSeleccionada}");

                                // Para lo que sale: No hacemos nada, que se quede estático o desaparezca de golpe

                                // Usamos una transición de opacidad constante en 0 para que no estorbe

                                return SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0.8,
                                        0.0), // Viene totalmente desde afuera (derecha)

                                    end: const Offset(0.0,
                                        0.0), // Asegúrate de que sea 0.0 explícito,
                                  ).animate(CurvedAnimation(
                                    parent: animation,

                                    curve: Curves
                                        .easeOutCubic, // Empieza rápido y frena suave
                                  )),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                );
                              } else {
                                // Para lo que sale: No hacemos nada, que se quede estático o desaparezca de golpe

                                // Usamos una transición de opacidad constante en 0 para que no estorbe

                                return FadeTransition(
                                  opacity: ConstantTween<double>(0.0)
                                      .animate(animation),
                                  child: child,
                                );
                              }
                            },
                            // La Key exterior SOLO cambia cuando cambia la página

                            child: MediaQuery(
                              key: ValueKey("page_${_indiceActual}"),
                              data: MediaQuery.of(context).copyWith(
                                  textScaler: TextScaler.linear(fuente.mediaQ)),
                              child: QuillEditor.basic(
                                controller: controller,
                                config: QuillEditorConfig(
                                  scrollable: false,
                                  enableInteractiveSelection: false,
                                  padding: EdgeInsets.all(8),
                                  customStyles: DefaultStyles(
                                    paragraph: DefaultTextBlockStyle(
                                        TextStyle(
                                          height: 1.5,
                                          color: colorRead
                                              .fontcolort, // Tu color personalizado
                                        ),
                                        const HorizontalSpacing(0,
                                            0), // Espaciado vertical (antes, después)
                                        const VerticalSpacing(3, 9),
                                        const VerticalSpacing(0, 0),
                                        BoxDecoration(
                                            border: Border
                                                .all())), // Espaciado interno// Espaciado interno
                                    // Atributos
                                  ),

                                  // no toques estilos individuales
                                  checkBoxReadOnly: true,
                                ),
                              ),
                            )),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                )

                // 2. LA BARRA DE ACCIONES FLOTANTE
                ,
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(
                        right: 10,
                        left: 230,
                        bottom:
                            10), // Ajusta este valor para que quede justo ARRIBA del bottomNavigationBar
                    child: ClipRRect(
                      // 👈 CAMBIO AQUÍ: Usa ClipRRect para recortar el desenfoque
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                blurStyle: BlurStyle.normal,
                                color: Colors.black
                                    .withOpacity(0.05), // Sombra muy suave
                                blurRadius: 25, // Qué tan difuminada es
                                offset: const Offset(0,
                                    -5), // EL TRUCO: -5 hace que la sombra suba
                              )
                            ],
                            color: const Color.fromARGB(255, 231, 228, 228)
                                .withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                            border: const Border(
                                top: BorderSide(
                                    color: Color.fromARGB(23, 15, 15, 15))),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              IconButton(
                                  tooltip: 'Tamaño de letra',
                                  onPressed: () {
                                    _mostrarSelectorDeFuente(context);
                                  },
                                  icon: Icon(
                                    CupertinoIcons.textformat_size,
                                    color: colorRead.fontcolort,
                                  )),
                              IconButton(
                                  tooltip: 'Color de página',
                                  onPressed: () {
                                    _mostrarSelectorColor(context);
                                  },
                                  icon: Icon(
                                    CupertinoIcons.brightness,
                                    color: colorRead.fontcolort,
                                  )),
                              if (!isLatin)
                                Consumer<TtsProvider>(
                                  builder: (_, tts, __) {
                                    return IconButton(
                                      tooltip: 'Leer oración',
                                      onPressed: () async {
                                        if (!tts.hasSpanish) {
                                          final ok = await tts
                                              .promptInstallIfNeeded(context);
                                          if (!ok) return;
                                        }

                                        if (!tts.reproduce) {
                                          tts.speak(
                                              "${oracionActual.titulo}\n\n${controller.document.toPlainText()}");
                                        } else {
                                          tts.stop();
                                        }
                                      },
                                      icon: !tts.reproduce
                                          ? Icon(CupertinoIcons.speaker_1,
                                              color: colorRead.fontcolort,
                                              size: 28)
                                          : Icon(CupertinoIcons.stop_circle,
                                              color: colorRead.fontcolort,
                                              size: 28),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )));
  }
}
