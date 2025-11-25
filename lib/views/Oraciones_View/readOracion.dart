import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/newOracion.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/widget/dialogdelete.dart';
import 'package:provider/provider.dart';

import '../../utils/colors.dart';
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

  @override
  void initState() {
    super.initState();
    fontSizeN = pref.obtenerPreferencia('FontSize') ?? 16;
    oracionActual = widget.or!;

    controller.document = Document.fromJson(oracionActual.contenido);

    print('Codigo uid' + widget.or!.uid);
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      context: context,
      builder: (_) => sizeButtomSheet(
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
          await Future.delayed(Duration(milliseconds: 700));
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
            surfaceTintColor: Color.fromARGB(255, 255, 249, 232),
            backgroundColor: Color.fromARGB(255, 255, 249, 232),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              tooltip: 'Salir',
              onPressed: () {
                setState(() {});
                Future.delayed(Duration(milliseconds: 50), () {
                  Navigator.pop(context);
                });
              },
            ),
            actions: [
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
                            controller.document =
                                Document.fromJson(oracionActual.contenido);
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
                    SizedBox(
                      width: 25,
                    )
                ],
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  oracionActual.titulo,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                Text(
                  '',
                  style: TextStyle(fontSize: fuente.fontSize),
                ),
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
