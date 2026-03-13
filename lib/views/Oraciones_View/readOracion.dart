import 'dart:io';
import 'dart:ui';

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'package:loader_overlay/loader_overlay.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/lecturamodeprovider.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/providers/ttsprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

import 'package:mi_app_oraciones/views/Oraciones_View/newOracion.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/widget/dialogdelete.dart';
import 'package:mi_app_oraciones/views/Srosario_View/widget/viewOracionSugerida.dart';
import 'package:mi_app_oraciones/widgets/lecturamode.dart';
import 'package:open_settings_plus/core/open_settings_plus.dart';
import 'package:provider/provider.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:segmented_button_slide/segmented_button_slide.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'package:vibration/vibration.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../viewModel/sharedPreference.dart';
import '../evangelio_View/widget/fontSize.dart';

import 'package:android_intent_plus/flag.dart' as intent_flags;

class Readoracion extends StatefulWidget {
  Oracion? or;

  Readoracion({super.key, required this.or});

  @override
  State<Readoracion> createState() => _ReadoracionState();
}

class _ReadoracionState extends State<Readoracion> {
  final pref = PreferencesViewModel();
  double fontSizeN = 16; //
  double mediaQ = 1.2;
  QuillController controller = QuillController.basic();
  late Oracion oracionActual;
  int opcionSeleccionada = 0;
  late TtsProvider ttspeak;
  bool isLatin = false;

  ScrollController _scrollController = ScrollController();
  bool _showTitleInAppBar = false;

  OpenSettingsPlusAndroid settings = OpenSettingsPlusAndroid();

// Abrir la configuración general de Idioma

  String ttsSettingsAction = 'android.settings.TTS_SETTINGS';

  late bool tutorial;

  GlobalKey keybar = GlobalKey();

  final GlobalKey keyidioma = GlobalKey();
  final GlobalKey keymore = GlobalKey();
  late List<TargetFocus> _targets;
  late TutorialCoachMark tutorialCoachMark;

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
    final np = context.read<NavigationProvider>();
    _targets = [
      TargetFocus(
        enableOverlayTab: false, // Bloquea el toque en lo oscuro
        enableTargetTab: false, // BLOQUEA el toque en el foco (el botón real)
        identify: "Target 1",
        keyTarget: keymore,
        paddingFocus: 50, // <--- Redúcelo, ej: 2, 5 o 8.
        radius: 25, // <--- Ajusta la redondez de las esquinas
        shape: ShapeLightFocus
            .Circle, // <--- Tip PRO: Usa RRect para que se adapte a la forma rectangular del botón
        contents: [
          TargetContent(
              align: ContentAlign.top,
              //customPosition: CustomTargetContentPosition(bottom: 225),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 60),
                    child: Text(
                      "Personaliza el tamaño de fuente, el tema visual y escucha la oración con un solo toque.",
                      style: TextStyle(
                          color: AppColors.active,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor:
                            Colors.blueAccent, // ¡Aquí va el color de fondo!
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10), // Un poco de aire
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(8), // Bordes redondeados
                        ),
                      ),
                      onPressed: () {
                        tutorialCoachMark.next();
                        print("siguienteeeeeeeeeeeee");
                      },
                      child: Text(
                        "Siguiente",
                        style: TextStyle(
                            color: AppColors.whiteColor, fontSize: 15),
                      )),
                  SizedBox(
                    height: 10,
                  ),
                ],
              )),
        ],
      ),
      TargetFocus(
        enableOverlayTab: false, // Bloquea el toque en lo oscuro
        enableTargetTab: false, // BLOQUEA el toque en el foco (el botón real)
        identify: "Target 2",
        keyTarget: keyidioma,
        paddingFocus: 2, // <--- Redúcelo, ej: 2, 5 o 8.
        radius: 10, // <--- Ajusta la redondez de las esquinas
        shape: ShapeLightFocus
            .RRect, // <--- Tip PRO: Usa RRect para que se adapte a la forma rectangular del botón
        contents: [
          TargetContent(
              align: ContentAlign.top,
              //customPosition: CustomTargetContentPosition(bottom: 225),
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 60),
                    child: Text(
                      "Toca aquí para cambiar el idioma de la oración entre latín y español en cualquier momento",
                      style: TextStyle(
                          color: AppColors.active,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor:
                          Colors.blueAccent, // ¡Aquí va el color de fondo!
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10), // Un poco de aire
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(8), // Bordes redondeados
                      ),
                    ),
                    onPressed: () {
                      PreferencesViewModel().guardarPreferencia("tuto3", true);
                      np.changeTuto3(true);
                      print("version 3-nptuto ${np.tutorial3}");

                      setState(() {
                        tutorial = true;
                      });
                      print("version 3-tuto ${tutorial}");

                      tutorialCoachMark.finish();
                    },
                    child: Text(
                      "Entendido",
                      style:
                          TextStyle(color: AppColors.whiteColor, fontSize: 15),
                    ),
                  )
                ],
              )),
        ],
      ),
    ];

    VisibilityDetectorController.instance.updateInterval = Duration.zero;

    fontSizeN = pref.obtenerPreferencia('FontSize') ?? 18;
    oracionActual = widget.or!;
    tutorial = pref.obtenerPreferencia("tuto3") ?? np.tutorial3;
    //np.changeTuto3(tutorial);
    final tf = pref.obtenerPreferencia("tuto3");
    print("init de 3-tuto ${tutorial}");
    print("init de tf ${tf}");
    controller.document = Document.fromJson(oracionActual.contenido);
    controller.readOnly = true;
    controller.readOnly = true;
    controller.skipRequestKeyboard = true;
    controller.ignoreFocusOnTextChange = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showTutorial();
      // IMPORTANTE: Aquí deberías verificar si la página está realmente "visible"
      // O mejor aún, dispara esto desde un evento del botón/navegación,
      // no de forma automática al cargar la pantalla.
      if (tutorial == false) {
        tutorialCoachMark.show(context: context);
        // navProvider.changeTuto(true);
        print("version 3 ${tutorial}");
        //PreferencesViewModel().obtenerPreferencia("tutoOracion");
      }
    });

    // print('Codigo uid${widget.or!.uid}');
    ttspeak = context.read<TtsProvider>();
    Future.microtask(() async {
      ttspeak.init();
    });
    setState(() {
      //fontSizeN = nuevoValor;
      // mediaQ = (mediaQ + 0.1);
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
    _scrollController.dispose();
  }

/*  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final navProvider = Provider.of<NavigationProvider>(context);
    // Usamos addPostFrameCallback para asegurar que el widget esté pintado
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showTutorial();
      // IMPORTANTE: Aquí deberías verificar si la página está realmente "visible"
      // O mejor aún, dispara esto desde un evento del botón/navegación,
      // no de forma automática al cargar la pantalla.
      if (tutorial == false) {
        tutorialCoachMark.show(context: context);
        // navProvider.changeTuto(true);
        print("version 3 ${tutorial}");
        //PreferencesViewModel().obtenerPreferencia("tutoOracion");
      }
    });
  }*/

  void showTutorial() {
    tutorialCoachMark = TutorialCoachMark(
      targets: _targets,
      hideSkip: true,
      colorShadow:
          const Color.fromARGB(255, 52, 79, 125), // Color del fondo oscuro
      onClickTarget: (target) {
        print("Clic en: ${tutorial}");
      },
    );
  }

  void _onScroll() {
    // Ajusta este número (80) según el tamaño real de tu título + padding
    // Si el scroll supera 80px, significa que el título ya se escondió detrás del AppBar
    double threshold = 50.0;

    if (_scrollController.offset > threshold && !_showTitleInAppBar) {
      setState(() => _showTitleInAppBar = true);
    } else if (_scrollController.offset <= threshold && _showTitleInAppBar) {
      setState(() => _showTitleInAppBar = false);
    }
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

  void eliminar() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // IMPORTANTE
      builder: (_) => BottomSheetEliminar(
        titulo: "Eliminar oración",
        descripcion:
            "¿Estás seguro que deseas eliminarla? \n Esta acción no se puede deshacer.",
        onEliminar: () async {
          context.loaderOverlay.show();
          bool res = await Provider.of<OracionProvider>(context, listen: false)
              .eliminarOracion(widget.or!.uid);
          await Future.delayed(const Duration(milliseconds: 700));
          context.loaderOverlay.hide();

          Fluttertoast.showToast(
              msg: "Oración Eliminada",
              toastLength: Toast.LENGTH_SHORT, // Duración (short o long)
              gravity: ToastGravity.BOTTOM, // Posición en la pantalla
              backgroundColor: const Color.fromARGB(
                  184, 95, 95, 95), // ¡Usa el verde de tu logo!
              textColor: Colors.white,
              fontSize: 16.0);

          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fuente = context.watch<FuenteProvider>();
    final colorRead = context.watch<LecturaProvider>();
    final navProvider = Provider.of<NavigationProvider>(context);

    //tutorial = navProvider.tutorial3;

    return LoaderOverlay(
        overlayColor: const Color.fromARGB(193, 29, 20, 1),
        overlayWidgetBuilder: (progress) {
          return Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                LoadingAnimationWidget.hexagonDots(
                    color: const Color.fromARGB(255, 255, 255, 255), size: 55),
                const SizedBox(
                  height: 8,
                ),
                const Text(
                  'Eiminando Oración',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 255, 255, 255),
                      fontSize: 20),
                )
              ],
            ),
          );
        },
        child: Scaffold(
            // resizeToAvoidBottomInset: true,
            // extendBody: false, // Asegúrate de que esto sea FALSE
            backgroundColor: colorRead.colorselect,
            appBar: AppBar(
              elevation: _showTitleInAppBar ? 4.0 : 0.0,
              shadowColor: Colors.black.withOpacity(0.5),
              title: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                // Si no es visible, lo bajamos un poco (y con opacidad 0)
                transform: Matrix4.translationValues(
                    0, _showTitleInAppBar ? 0 : 10, 0),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: _showTitleInAppBar ? 1.0 : 0.0,
                  child: Text(
                    style: TextStyle(
                        color: colorRead.fontcolort,
                        fontWeight: FontWeight.bold),
                    oracionActual.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              surfaceTintColor: colorRead.colorselect,
              backgroundColor: colorRead.colorselect,
              leading: IconButton(
                icon:
                    Icon(Icons.arrow_back_ios_new, color: colorRead.fontcolort),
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
            bottomNavigationBar: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        blurStyle: BlurStyle.normal,
                        color:
                            Colors.black.withOpacity(0.05), // Sombra muy suave
                        blurRadius: 10, // Qué tan difuminada es
                        offset: const Offset(
                            0, -5), // EL TRUCO: -5 hace que la sombra suba
                      )
                    ],
                    color: const Color.fromARGB(60, 255, 255, 255)
                        .withOpacity(0.2),
                    border: const Border(
                        top: BorderSide(color: Color.fromARGB(23, 15, 15, 15))),
                  ),
                  child: Row(
                    children: [
                      Row(
                        key: keymore,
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
                        ],
                      ),
                      // ÍCONO IZQUIERDA
                      // Icon(Icons.edit, size: 28), CupertinoIcons.create

                      // ESPACIO FLEXIBLE

                      // ÍCONOS DERECHA  CupertinoIcons.circle_lefthalf_fill

                      if (!isLatin)
                        Consumer<TtsProvider>(
                          builder: (_, tts, __) {
                            return IconButton(
                              tooltip: 'Leer oración',
                              onPressed: () async {
                                if (!tts.hasSpanish) {
                                  final ok =
                                      await tts.promptInstallIfNeeded(context);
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
                                      color: colorRead.fontcolort, size: 28),
                            );
                          },
                        ),
                      const Spacer(),

                      const SizedBox(width: 20),

                      Row(
                        children: [
                          if (!(oracionActual.load))
                            PopupMenuButton<String>(
                              color: Colors.white,
                              iconColor: colorRead.fontcolort,
                              onSelected: (value) async {
                                if (value == '1') {
                                  ttspeak.stop();
                                  final oracionedit = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => Neworacion(
                                        or: oracionActual,
                                        edit: true,
                                      ),
                                    ),
                                  );

                                  if (oracionedit != null) {
                                    setState(() {
                                      oracionActual = oracionedit;
                                    });
                                    controller.document = Document.fromJson(
                                        oracionActual.contenido);
                                  }
                                } else if (value == '2') {
                                  ttspeak.stop();
                                  // Acción para opción 2 --------------------------
                                  eliminar();
                                }
                              },
                              itemBuilder: (BuildContext context) =>
                                  <PopupMenuEntry<String>>[
                                const PopupMenuItem<String>(
                                  value: '1',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.edit,
                                        color: Color.fromARGB(255, 0, 0, 0),
                                      ),
                                      SizedBox(
                                        width: 4,
                                      ),
                                      Text('Editar'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem<String>(
                                  value: '2',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.delete,
                                        color: Color.fromARGB(255, 0, 0, 0),
                                      ),
                                      SizedBox(
                                        width: 4,
                                      ),
                                      Text('Eliminar'),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          else
                            const SizedBox(
                              width: 25,
                            ),
                          if (oracionActual.contenidolatin.isNotEmpty)
                            SizedBox(
                              key: keyidioma,
                              height: 50,
                              width: 140, // ⬅️ ajusta el ancho aquí
                              child: SegmentedButtonSlide(
                                selectedEntry: opcionSeleccionada,
                                onChange: (selected) async {
                                  if (await Vibration.hasVibrator()) {
                                    Vibration.vibrate(
                                        duration: 20, amplitude: 128);
                                  }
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
                                colors: const SegmentedButtonSlideColors(
                                  barColor: Color.fromARGB(86, 94, 92, 92),
                                  backgroundSelectedColor: AppColors.active,
                                ),
                                margin: const EdgeInsets.only(
                                    right: 16, top: 10, bottom: 11),
                                height: 20,
                                padding: const EdgeInsets.all(5),
                                borderRadius: BorderRadius.circular(4),
                                selectedTextStyle: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                                unselectedTextStyle: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  color: colorRead.fontSize != 3
                                      ? colorRead.fontcolort
                                      : const Color.fromARGB(
                                          255, 158, 153, 153),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            body: Stack(children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VisibilityDetector(
                          key: const Key('titulo-oracion-key'),
                          onVisibilityChanged: (visibilityInfo) {
                            // visibleFraction == 0 significa que el widget ya no se ve nada
                            bool isVisible = visibilityInfo.visibleFraction > 0;

                            if (!isVisible && !_showTitleInAppBar) {
                              setState(() => _showTitleInAppBar = true);
                            } else if (isVisible && _showTitleInAppBar) {
                              setState(() => _showTitleInAppBar = false);
                            }
                          },
                          child: MediaQuery(
                            data: MediaQuery.of(context).copyWith(
                                textScaler: TextScaler.linear(fuente.mediaQ)),
                            child: Padding(
                                padding:
                                    EdgeInsetsGeometry.only(left: 8, right: 8),
                                child: Text(
                                  textAlign: TextAlign.left,
                                  //maxLines: 2,
                                  oracionActual.titulo,
                                  style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: colorRead.fontcolort),
                                )),
                          )),
                      const SizedBox(height: 15),
                      MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                            textScaler: TextScaler.linear(fuente.mediaQ)),
                        child: QuillEditor.basic(
                          controller: controller,
                          config: QuillEditorConfig(
                            // Imprescindible
                            enableInteractiveSelection:
                                false, // Esto desactiva el cursor y la selección
                            showCursor: false, //
                            enableSelectionToolbar: false,

                            disableClipboard: true,
                            autoFocus: false,
                            scrollable: false,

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
                      ),
                    ],
                  ),
                ),
              ),
              if (oracionActual.recomendacion.isNotEmpty)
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
                      borderRadius: BorderRadius.circular(25),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  blurStyle: BlurStyle.normal,
                                  color: Colors.black
                                      .withOpacity(0.06), // Sombra muy suave
                                  blurRadius: 20, // Qué tan difuminada es
                                  offset: const Offset(0,
                                      -5), // EL TRUCO: -5 hace que la sombra suba
                                )
                              ],
                              color: const Color.fromARGB(255, 231, 228, 228)
                                  .withOpacity(0.3),
                              borderRadius: BorderRadius.circular(25),
                              border: const Border(
                                top: BorderSide(
                                    color: Color.fromARGB(27, 15, 15, 15)),
                              )),
                          child: IconButton(
                              tooltip: 'Recomendación',
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled:
                                      true, // Requerido para DraggableScrollableSheet
                                  backgroundColor: Colors
                                      .transparent, // Para ver los bordes redondeados
                                  builder: (context) => OracionSugeridaView(
                                    bandera: false,
                                    ors: oracionActual,
                                  ),
                                );
                              },
                              icon: Icon(
                                CupertinoIcons.exclamationmark_bubble,
                                color: colorRead.fontcolort,
                              )),
                        ),
                      ),
                    ),
                  ),
                ),
            ])));
  }
}
