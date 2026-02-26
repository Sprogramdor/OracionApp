import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
//import 'package:flutter_quill/flutter_quill.dart' as quill;

import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/OracionViewModel.dart';

import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

import '../../models/oracion.dart';

class Neworacion extends StatefulWidget {
  final Oracion? or;
  final bool edit;
  const Neworacion({super.key, this.or, required this.edit});

  @override
  State<Neworacion> createState() => _NeworacionState();
}

class _NeworacionState extends State<Neworacion> {
  final QuillController _controller = QuillController.basic();

  final FocusNode _editorFocusNode = FocusNode();
  bool _editorHasFocus = false;

  final ScrollController _editorScrollController = ScrollController();

  final TextEditingController _tituloCtrl = TextEditingController();
  final TextEditingController _enlaceCtrl = TextEditingController();

  bool botonActivo = false;
  bool _hasContent = false;
  bool titulocontent = false;

  final FocusNode _focusNode1 = FocusNode();
  final FocusNode _focusNode2 = FocusNode();

  final FocusScopeNode _focusScopeNode = FocusScopeNode();

  Oracionviewmodel orw = Oracionviewmodel();

  @override
  void dispose() {
    // Muy importante para evitar bugs al salir de la pantalla
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    _controller.addListener(() {
      final plainText = _controller.document.toPlainText().trim();

      // Evita setState innecesarios
      if ((plainText.isNotEmpty) != _hasContent) {
        setState(() {
          _hasContent = plainText.isNotEmpty;
        });
      }
    });

    _tituloCtrl.addListener(() {
      // Evita setState innecesarios
      if ((_tituloCtrl.text.trim().isNotEmpty) != titulocontent) {
        setState(() {
          titulocontent = _tituloCtrl.text.trim().isNotEmpty;
        });
      }
    });

    /// /------------------------------------- Para Editar Oracion -------------------------------
    if (widget.or != null) {
      _controller.document = Document.fromJson(widget.or!.contenido);
      _tituloCtrl.text = widget.or!.titulo;
    }

    _editorFocusNode.addListener(() {
      setState(() {
        _editorHasFocus = _editorFocusNode.hasFocus;
      });
    });
  }

//-------------------------------------------------------------------------------------------

  void _guardarOracion() async {
    bool bandera = widget.edit ?? false;

    final provedor = context.read<OracionProvider>();
    String euid = widget.or?.uid ?? '';

    Oracion or2 = Oracion(
        uid: euid,
        load: false,
        titulo: _tituloCtrl.text,
        contenido: _controller.document.toDelta().toJson());

    bool res =
        await provedor.addOracion(or2, _controller.document.toDelta(), bandera);

    await Future.delayed(const Duration(seconds: 2));
    context.loaderOverlay.hide();

    Fluttertoast.showToast(
        msg: res ? "Oración guardada" : "Error al guardar Oración",
        toastLength: Toast.LENGTH_SHORT, // Duración (short o long)
        gravity: ToastGravity.BOTTOM, // Posición en la pantalla
        backgroundColor:
            const Color.fromARGB(184, 95, 95, 95), // ¡Usa el verde de tu logo!
        textColor: Colors.white,
        fontSize: 16.0);

//----------- Enviandooooo --------------
    Navigator.pop(context, or2);
  }

  void confirm() {
    context.loaderOverlay.show();
    _guardarOracion();
  }

  @override
  Widget build(BuildContext context) {
    return LoaderOverlay(
        overlayColor: const Color.fromARGB(150, 3, 2, 37),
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
                  'Guardando Oración',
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
          backgroundColor: AppColors.backgroundColor,
          appBar: AppBar(
              surfaceTintColor: AppColors.backgroundColor,
              backgroundColor: AppColors.backgroundColor,
              title: Text(
                widget.edit ? 'Editar Oración' : 'Nueva Oración',
                style: const TextStyle(
                    fontSize: 26,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                tooltip: 'Salir',
                onPressed: () {
                  Future.delayed(const Duration(milliseconds: 50), () {
                    Navigator.pop(context);
                  });
                },
              )),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: constraints.maxHeight),
                    child: FocusScope(
                        node: _focusScopeNode,
                        child: IntrinsicHeight(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                focusNode: _focusNode1,
                                controller: _tituloCtrl,
                                maxLength: 80,
                                //onChanged: (_) => _actualizarEstado(),
                                decoration: InputDecoration(
                                    labelText: 'Nombre de la Oración',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                        color: AppColors
                                            .primaryColor, // Aquí el color que quieras
                                        width: 2.0,
                                      ),
                                    )),
                              ),
                              const SizedBox(height: 5),

                              const SizedBox(height: 5),
                              //const Divider(),
                              QuillSimpleToolbar(
                                controller: _controller,
                                config: const QuillSimpleToolbarConfig(
                                  headerStyleType: HeaderStyleType.buttons,
                                  dialogTheme: QuillDialogTheme(
                                      dialogBackgroundColor: Colors.red,
                                      buttonStyle: ButtonStyle(
                                          backgroundColor:
                                              WidgetStatePropertyAll(
                                                  Colors.amber))),
                                  buttonOptions:
                                      QuillSimpleToolbarButtonOptions(
                                    selectHeaderStyleButtons:
                                        QuillToolbarSelectHeaderStyleButtonsOptions(
                                            iconTheme: QuillIconTheme(
                                                iconButtonSelectedData: IconButtonData(
                                                    style: ButtonStyle(
                                                        backgroundColor:
                                                            WidgetStatePropertyAll(
                                                                Color.fromARGB(
                                                                    255,
                                                                    149,
                                                                    210,
                                                                    250)))))),
                                    bold: QuillToolbarToggleStyleButtonOptions(

                                        // tooltip: "Negroo",
                                        iconTheme: QuillIconTheme(
                                            iconButtonSelectedData:
                                                IconButtonData(
                                      style: ButtonStyle(
                                          backgroundColor:
                                              WidgetStatePropertyAll(
                                                  Color.fromARGB(
                                                      255, 41, 135, 197))),
                                    ))),
                                    italic:
                                        QuillToolbarToggleStyleButtonOptions(
                                            // tooltip: "Negroo",
                                            iconTheme: QuillIconTheme(
                                                iconButtonSelectedData:
                                                    IconButtonData(
                                      style: ButtonStyle(
                                          backgroundColor:
                                              WidgetStatePropertyAll(
                                                  AppColors.primaryColor)),
                                    ))),
                                    underLine:
                                        QuillToolbarToggleStyleButtonOptions(
                                            // tooltip: "Negroo",
                                            iconTheme: QuillIconTheme(
                                                iconButtonSelectedData:
                                                    IconButtonData(
                                      style: ButtonStyle(
                                          backgroundColor:
                                              WidgetStatePropertyAll(
                                                  AppColors.primaryColor)),
                                    ))),
                                  ),
                                  showClipboardCopy: false,
                                  showClipboardCut: false,
                                  showCenterAlignment: false,
                                  showBackgroundColorButton: false,
                                  showFontFamily: false,
                                  showCodeBlock: false,
                                  showSubscript: false,
                                  showSuperscript: false,
                                  showInlineCode: false,
                                  showSearchButton: false,
                                  showLeftAlignment: false,
                                  showStrikeThrough: false,
                                  showQuote: false,
                                  showLink: false,
                                  showIndent: false,
                                  showColorButton: false,
                                  showListNumbers: false,
                                  showListCheck: false,
                                  showListBullets: false,
                                  showFontSize: false,
                                  showClipboardPaste: false,
                                ),
                              ),
                              // Editor o cargador
                              Expanded(
                                child: Container(
                                    height: 100,
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        width: 2.0,
                                        color: _editorHasFocus
                                            ? AppColors.primaryColor
                                            : Colors.grey,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: //Text('')
                                        QuillEditor(
                                      focusNode: _editorFocusNode,
                                      scrollController: _editorScrollController,
                                      controller: _controller,
                                      config: QuillEditorConfig(
                                          placeholder:
                                              "  Aqui puedes escribe tu Oración",
                                          maxHeight: 90,
                                          textSelectionThemeData:
                                              TextSelectionThemeData(
                                            cursorColor: AppColors.primaryColor,
                                            selectionColor:
                                                const Color.fromARGB(
                                                        246, 171, 214, 243)
                                                    .withOpacity(0.4),
                                          )),
                                    )),
                              ),

                              const SizedBox(height: 20),

                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                ),
                                onPressed: (_hasContent && titulocontent)
                                    ? () async {
                                        // 1. Vibración sutil
                                        if (await Vibration.hasVibrator()) {
                                          Vibration.vibrate(
                                              duration: 20, amplitude: 128);
                                        }

                                        // 2. Acción
                                        confirm();
                                      }
                                    : null, // <--- Al ser null, el botón se desactiva solo
                                child: const Text(
                                  'Guardar Oración',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ),
                );
              },
            ),
          ),
        ));
  }
}
