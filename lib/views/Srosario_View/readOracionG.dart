import 'dart:io';
import 'dart:ui';

import 'package:android_intent_plus/android_intent.dart';
import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/lecturamodeprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/providers/ttsprovider.dart';

import 'package:mi_app_oraciones/views/Srosario_View/widget/barTittle.dart';
import 'package:mi_app_oraciones/widgets/lecturamode.dart';
import 'package:open_settings_plus/core/open_settings_plus.dart';
import 'package:provider/provider.dart';

import 'package:segmented_button_slide/segmented_button_slide.dart';

import '../../viewModel/sharedPreference.dart';
import '../evangelio_View/widget/fontSize.dart';

import 'package:android_intent_plus/flag.dart' as intent_flags;

class ReadoracionG extends StatefulWidget {
  Oracion? or;

  ReadoracionG({super.key, required this.or});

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
  late OracionProvider ora;
  bool isLatin = false;
  final PageController _pageController = PageController();

  String titulo = "Oraciones Iniciales";
  String tip = "Se reza 3 AveMarias";
  // TTSManager tts = TTSManager();
  OpenSettingsPlusAndroid settings = OpenSettingsPlusAndroid();
  int _indiceActual = 0;
// Abrir la configuración general de Idioma

  String ttsSettingsAction = 'android.settings.TTS_SETTINGS';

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

    fontSizeN = pref.obtenerPreferencia('FontSize') ?? 16;
    oracionActual = widget.or!;

    controller.document = Document.fromJson(oracionActual.contenido);
    controller.readOnly = true;

    ttspeak = context.read<TtsProvider>();
    ora = context.read<OracionProvider>();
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

  @override
  void dispose() {
    super.dispose();
    ttspeak.stop();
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

  void _cambiarPagina(int nuevoIndice) {
    if (nuevoIndice >= 0 && nuevoIndice < ora.oracionesRosario.length) {
      setState(() {
        _indiceActual = nuevoIndice;
        opcionSeleccionada = 0;
        isLatin = false;
        // 1. Cambiamos el contenido del Quill Controller
        oracionActual = ora.oracionesRosario[_indiceActual];
        controller.document =
            Document.fromJson(ora.oracionesRosario[_indiceActual].contenido);
      });
    } else if (nuevoIndice >= ora.oracionesRosario.length) {
      opcionSeleccionada = 0;
      isLatin = false;
      // Si ya no hay más oraciones, saltas de pantalla
      // Navigator.pushNamed(context, '/misterios');
    }
  }

  @override
  Widget build(BuildContext context) {
    final fuente = context.watch<FuenteProvider>();
    final colorRead = context.watch<LecturaProvider>();

    return Scaffold(
        appBar: AppBar(
          surfaceTintColor: colorRead.colorselect,
          backgroundColor: colorRead.colorselect,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: colorRead.fontcolort),
            tooltip: 'Salir',
            onPressed: () {
              setState(() {});
              Future.delayed(const Duration(milliseconds: 50), () {
                Navigator.pop(context);
              });
            },
          ),
          actions: [],
        ),
        backgroundColor: colorRead.colorselect,
        bottomNavigationBar: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: 150,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    blurStyle: BlurStyle.normal,
                    color: Colors.black.withOpacity(0.08), // Sombra muy suave
                    blurRadius: 10, // Qué tan difuminada es
                    offset: const Offset(
                        0, -5), // EL TRUCO: -5 hace que la sombra suba
                  )
                ],
                color:
                    const Color.fromARGB(255, 231, 228, 228).withOpacity(0.3),
                border: const Border(
                    top: BorderSide(color: Color.fromARGB(23, 15, 15, 15))),
              ),
              child: Column(
                children: [
                  Bartittle(
                      context: context, tituloPrincipal: titulo, subtitulo: ""),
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
                            onPressed: _indiceActual > 0
                                ? () => _cambiarPagina(_indiceActual - 1)
                                : null,
                          )),

                      /* Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: AnimatedSmoothIndicator(
                          activeIndex:
                              _indiceActual, // Tu variable entera que cambias en el setState
                          count: ora.oracionesRosario.length,
                          effect: const WormEffect(
                            dotHeight: 8,
                            dotWidth: 8,
                            activeDotColor: Colors.blue,
                          ),
                        ),
                      ),*/
                      EasyStepper(
                        showTitle: false,
                        activeStep: _indiceActual, // Tu variable de estado
                        lineStyle: const LineStyle(
                          lineLength: 10,
                          lineType: LineType.normal,
                          defaultLineColor: Colors.grey,
                          finishedLineColor:
                              Colors.blue, // La línea se pinta al avanzar
                        ),
                        stepRadius: 12,
                        showLoadingAnimation: false,
                        unreachedStepBackgroundColor: colorRead.stepcolor,
                        finishedStepBackgroundColor:
                            Colors.blue, // El círculo se queda azul al pasar
                        activeStepBackgroundColor: Colors.blue.withOpacity(0.5),

                        // GENERACIÓN AUTOMÁTICA
                        steps: ora.oracionesRosario.map((oracion) {
                          int index = ora.oracionesRosario.indexOf(oracion);
                          return EasyStep(
                            customStep: CircleAvatar(
                              radius: 15,
                              backgroundColor: Colors.transparent,
                              child: index < _indiceActual
                                  ? const Icon(Icons.check,
                                      color: Colors.white, size: 17)
                                  : Text('',
                                      style: TextStyle(
                                          color: index == _indiceActual
                                              ? Colors.white
                                              : Colors.black)),
                            ),
                            // title: oracion.title, // El título viene de tu JSON
                          );
                        }).toList(),

                        // Permite saltar tocando el paso si quieres, o puedes dejarlo vacío
                        //onStepReached: (index) => _actualizarOracion(index),
                      ),
                      if (!(_indiceActual == ora.oracionesRosario.length - 1))
                        IconButton(
                            tooltip: "Siguiente",
                            icon: Icon(
                              color: colorRead.fontcolort,
                              Icons.chevron_right_rounded,
                              size: 40,
                            ),
                            onPressed: () => _cambiarPagina(_indiceActual + 1)),
                      if (_indiceActual == ora.oracionesRosario.length - 1)
                        ElevatedButton(
                          onPressed: () => _cambiarPagina(_indiceActual + 1),
                          child: Text("Finalizar"),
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
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 5,
                    ),
                    MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                          textScaler: TextScaler.linear(fuente.mediaQ)),
                      child: Text(
                        textAlign: TextAlign.center,
                        //maxLines: 2,
                        oracionActual.titulo,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: colorRead.fontcolort),
                      ),
                    ),
                    const SizedBox(height: 15),
                    MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                          textScaler: TextScaler.linear(fuente.mediaQ)),
                      child: Text(
                        textAlign: TextAlign.left,
                        //maxLines: 2,
                        tip,
                        style: TextStyle(
                            fontSize: 14,
                            // fontWeight: FontWeight.bold,
                            color: colorRead.fontcolort),
                      ),
                    ),
                    const SizedBox(height: 15),
                    MediaQuery(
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
                    ),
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
                    left: 10,
                    right: 230,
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
                            offset: const Offset(
                                0, -5), // EL TRUCO: -5 hace que la sombra suba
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
                          /* SizedBox(
                            width: 10,
                          ),*/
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
                                          color: colorRead.fontcolort, size: 28)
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
            if (oracionActual.contenidolatin.isNotEmpty)
              Align(
                alignment: Alignment.bottomRight,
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
                        height: 50,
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
                        child: SizedBox(
                          height: 70,
                          width: 140, // ⬅️ ajusta el ancho aquí
                          child: SegmentedButtonSlide(
                            selectedEntry: opcionSeleccionada,
                            onChange: (selected) {
                              setState(() {
                                opcionSeleccionada = selected;
                                if (selected == 1) {
                                  controller.document = Document.fromJson(
                                      oracionActual.contenidolatin);
                                  controller.readOnly = true;
                                  ttspeak.stop();
                                  isLatin = true;
                                } else {
                                  controller.document = Document.fromJson(
                                      oracionActual.contenido);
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
                              barColor: Color.fromARGB(6, 213, 212, 212),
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
                                  : const Color.fromARGB(255, 158, 153, 153),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ));
  }
}
