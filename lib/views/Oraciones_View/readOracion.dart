import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/providers/ttsprovider.dart';
import 'package:mi_app_oraciones/utils/tts.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/newOracion.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/widget/dialogdelete.dart';
import 'package:provider/provider.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:segmented_button_slide/segmented_button_slide.dart';
import '../../viewModel/sharedPreference.dart';
import '../evangelio_View/widget/fontSize.dart';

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

  TTSManager tts = TTSManager();

  @override
  void initState() {
    super.initState();

    tts.init();
    fontSizeN = pref.obtenerPreferencia('FontSize') ?? 16;
    oracionActual = widget.or!;

    controller.document = Document.fromJson(oracionActual.contenido);

    print('Codigo uid${widget.or!.uid}');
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

  /*void _mostrarSelectorDeFuente(BuildContext context) {
    showModalBottomSheet(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
        ),
        backgroundColor: Colors.white,
        context: context,
        builder: (_) => sizeButtomSheet(
              currentFontSize: fontSizeN,
              onFontSizeChanged: (nuevoValor) {
                setState(() {
                  fontSizeN = nuevoValor;
                  // mediaQ = (mediaQ + 0.1);
                  switch (nuevoValor) {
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
              },
            ));
  }*/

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

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  res ? "  Oración Eliminada" : "❌ Error al Eliminar Oración"),
              duration: const Duration(seconds: 2),
            ),
          );
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fuente = context.watch<FuenteProvider>();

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
          backgroundColor: const Color.fromARGB(255, 255, 249, 232),
          appBar: AppBar(
            surfaceTintColor: const Color.fromARGB(255, 255, 249, 232),
            backgroundColor: const Color.fromARGB(255, 255, 249, 232),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              tooltip: 'Salir',
              onPressed: () {
                setState(() {});
                Future.delayed(const Duration(milliseconds: 50), () {
                  Navigator.pop(context);
                });
              },
            ),
            actions: [
              SizedBox(
                width: 140, // ⬅️ ajusta el ancho aquí
                child: SegmentedButtonSlide(
                  selectedEntry: opcionSeleccionada,
                  onChange: (selected) {
                    setState(() => opcionSeleccionada = selected);

                    Provider.of<OracionProvider>(context, listen: false)
                        .setFiltro(selected == 0 ? 0 : 1);
                  },
                  entries: const [
                    SegmentedButtonSlideEntry(label: "Español"),
                    SegmentedButtonSlideEntry(label: "Latín"),
                  ],
                  colors: const SegmentedButtonSlideColors(
                    barColor: Color.fromARGB(255, 199, 185, 140),
                    backgroundSelectedColor: Color.fromARGB(255, 255, 253, 196),
                  ),
                  margin: const EdgeInsets.only(right: 16, top: 10),
                  height: 20,
                  padding: const EdgeInsets.all(5),
                  borderRadius: BorderRadius.circular(5),
                  selectedTextStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                  unselectedTextStyle: const TextStyle(
                    fontWeight: FontWeight.w400,
                    color: Color.fromARGB(255, 74, 72, 72),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 45, sigmaY: 45),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color:
                      const Color.fromARGB(255, 255, 255, 255).withOpacity(0.2),
                  border: const Border(
                      top: BorderSide(color: Color.fromARGB(23, 15, 15, 15))),
                ),
                child: Row(
                  children: [
                    Row(
                      children: [
                        IconButton(
                            tooltip: 'Tamaño de letra',
                            onPressed: () {
                              _mostrarSelectorDeFuente(context);
                            },
                            icon: const Icon(
                              CupertinoIcons.textformat_size,
                              color: Color.fromARGB(255, 0, 0, 0),
                            )),
                        IconButton(
                            tooltip: 'Color de fondo',
                            onPressed: () {
                              // _mostrarSelectorDeFuente(context);
                            },
                            icon: const Icon(
                              CupertinoIcons.brightness,
                              color: Color.fromARGB(255, 0, 0, 0),
                            )),
                      ],
                    ),
                    // ÍCONO IZQUIERDA
                    // Icon(Icons.edit, size: 28), CupertinoIcons.create

                    // ESPACIO FLEXIBLE
                    const Spacer(),

                    // ÍCONOS DERECHA  CupertinoIcons.circle_lefthalf_fill
                    //CupertinoIcons.moon
                    //CupertinoIcons.speaker_1

                    IconButton(
                        tooltip: 'Color de fondo',
                        onPressed: () async {
                          /* final ttsProv = context.read<TtsProvider>();

                          // Si no inicializó aún, opcionalmente esperar (o mostrar loader)
                          if (!ttsProv.initialized) {
                            // opcional: await Future.delayed(...) o mostrar un Snack/Loader
                          }

                          // Si no hay voz española, pedir instalación (muestra popup)
                          if (!ttsProv.hasSpanish) {
                            final opened =
                                await ttsProv.promptInstallIfNeeded(context);
                            // promptInstallIfNeeded abrirá ajustes si el usuario acepta
                            // y regresa false: no seguimos con speak
                            return;
                          }

                          // Sí hay voz -> hablar
                          final texto = "Aquí va el texto que quieres leer";
                          //await ttsProv.speak(texto);*/
                        },
                        icon: const Icon(CupertinoIcons.speaker_1,
                            color: Color.fromARGB(255, 0, 0, 0), size: 28)),
                    const SizedBox(width: 20),
                    //Icon(FontAwesome.fonticons_brand, size: 28),

                    Row(
                      children: [
                        if (!(oracionActual.load))
                          PopupMenuButton<String>(
                            color: Colors.white,
                            onSelected: (value) async {
                              if (value == '1') {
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
                                  print('Estoy regresando el objeto cruckkk ');
                                  setState(() {
                                    oracionActual = oracionedit;
                                  });
                                  controller.document = Document.fromJson(
                                      oracionActual.contenido);
                                }
                              } else if (value == '2') {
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
                          )
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /* Row(
                  children: [
                    const Spacer(), // empuja el widget a la derecha
                    SizedBox(
                      width: 150, // ⬅️ ajusta el ancho aquí
                      child: SegmentedButtonSlide(
                        selectedEntry: opcionSeleccionada,
                        onChange: (selected) {
                          setState(() => opcionSeleccionada = selected);

                          Provider.of<OracionProvider>(context, listen: false)
                              .setFiltro(selected == 0 ? 0 : 1);
                        },
                        entries: const [
                          SegmentedButtonSlideEntry(label: "Español"),
                          SegmentedButtonSlideEntry(label: "Latín"),
                        ],
                        colors: SegmentedButtonSlideColors(
                          barColor: const Color.fromARGB(255, 199, 185, 140),
                          backgroundSelectedColor:
                              const Color.fromARGB(255, 250, 247, 163),
                        ),
                        margin: const EdgeInsets.only(right: 16, top: 10),
                        height: 20,
                        padding: const EdgeInsets.all(6),
                        borderRadius: BorderRadius.circular(6),
                        selectedTextStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                        unselectedTextStyle: const TextStyle(
                          fontWeight: FontWeight.w400,
                          color: Color.fromARGB(255, 74, 72, 72),
                        ),
                      ),
                    ),
                  ],
                ),*/
                MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(fuente.mediaQ)),
                  child: Text(
                    textAlign: TextAlign.center,
                    //maxLines: 2,
                    oracionActual.titulo,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 15),
                MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(fuente.mediaQ)),
                  child: QuillEditor.basic(
                    controller: controller,
                    configurations: const QuillEditorConfigurations(
                      scrollable: false,
                      enableInteractiveSelection: false,
                      padding: EdgeInsets.all(8),
                      customStyles:
                          DefaultStyles(), // no toques estilos individuales
                      checkBoxReadOnly: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
