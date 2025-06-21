import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
//import 'package:flutter_quill/flutter_quill.dart' as quill;

import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/widget/formatoButton.dart';

class Neworacion extends StatefulWidget {
  const Neworacion({super.key});

  @override
  State<Neworacion> createState() => _NeworacionState();
}

class _NeworacionState extends State<Neworacion> {
  final QuillController _controller = QuillController.basic();

  final FocusNode _editorFocusNode = FocusNode();
  bool _editorHasFocus = false;

  final ScrollController _editorScrollController = ScrollController();

  final _formKey = GlobalKey<FormState>();

  bool _isEditorVisible = true;

  final TextEditingController _tituloCtrl = TextEditingController();
  final TextEditingController _enlaceCtrl = TextEditingController();
  final TextEditingController _oracionCtrl = TextEditingController();

  bool _isEditorLoaded = false;

  bool botonActivo = false;
  bool _hasContent = false;

  final FocusNode _focusNode1 = FocusNode();
  final FocusNode _focusNode2 = FocusNode();

  final FocusScopeNode _focusScopeNode = FocusScopeNode();

  // final quill.QuillController _qcontroller = quill.QuillController.basic();

  // final quill.QuillController _qcontroller = quill.QuillController.basic();

  void _actualizarEstado() {
    setState(() {
      botonActivo = _tituloCtrl.text.trim().isNotEmpty ||
          _oracionCtrl.text.trim().isNotEmpty;
    });
  }

  @override
  void dispose() {
    // Muy importante para evitar bugs al salir de la pantalla
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
//_controller.document= Document.fromJson(kQuillDefaultSample);

    Future.delayed(Duration(milliseconds: 800), () {
      setState(() {
        //_isEditorVisible = true;
        _isEditorLoaded = true;
      });
    });

    _controller.addListener(() {
      final plainText = _controller.document.toPlainText().trim();

      // Evita setState innecesarios
      if ((plainText.isNotEmpty) != _hasContent) {
        setState(() {
          _hasContent = plainText.isNotEmpty;
        });
      }
    });

    _editorFocusNode.addListener(() {
      setState(() {
        _editorHasFocus = _editorFocusNode.hasFocus;
      });
    });
  }

  void _guardarOracion() {
    // Aquí puedes guardar en Firebase o donde desees
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
          surfaceTintColor: AppColors.backgroundColor,
          backgroundColor: AppColors.backgroundColor,
          title: Text(
            'Nueva Oración',
            style: TextStyle(
                fontSize: 26, color: Colors.black, fontWeight: FontWeight.bold),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new),
            tooltip: 'Salir',
            onPressed: () {
              setState(() {
                _isEditorVisible = false;
              });
              Future.delayed(Duration(milliseconds: 50), () {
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
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: FocusScope(
                    node: _focusScopeNode,
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            focusNode: _focusNode1,
                            controller: _tituloCtrl,
                            onChanged: (_) => _actualizarEstado(),
                            decoration: InputDecoration(
                                labelText: 'Nombre de la Oración',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: AppColors
                                        .primaryColor, // Aquí el color que quieras
                                    width: 2.0,
                                  ),
                                )),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            focusNode: _focusNode2,
                            controller: _enlaceCtrl,
                            onChanged: (_) => _actualizarEstado(),
                            decoration: InputDecoration(
                              labelText: 'Enlace web (Opcional)',
                              hintText:
                                  'Sitio web o enlace donde encontraste la oración',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12), const Divider(),
                          QuillSimpleToolbar(
                            controller: _controller,
                            configurations:
                                const QuillSimpleToolbarConfigurations(
                                    headerStyleType: HeaderStyleType.buttons,
                                    dialogTheme: const QuillDialogTheme(
                                        dialogBackgroundColor: Colors.red,
                                        buttonStyle: ButtonStyle(
                                            backgroundColor:
                                                WidgetStatePropertyAll(
                                                    Colors.amber))),
                                    buttonOptions:
                                        QuillSimpleToolbarButtonOptions(
                                      selectHeaderStyleButtons:
                                          const QuillToolbarSelectHeaderStyleButtonsOptions(
                                              iconTheme: QuillIconTheme(
                                                  iconButtonSelectedData: IconButtonData(
                                                      style: ButtonStyle(
                                                          foregroundColor:
                                                              WidgetStatePropertyAll(
                                                                  Colors.white),
                                                          iconColor:
                                                              WidgetStatePropertyAll(
                                                                  Colors.white),
                                                          backgroundColor:
                                                              WidgetStatePropertyAll(
                                                                  AppColors
                                                                      .primaryColor))))),
                                      selectHeaderStyleDropdownButton:
                                          QuillToolbarSelectHeaderStyleDropdownButtonOptions(
                                              iconTheme: const QuillIconTheme(
                                                  iconButtonSelectedData: IconButtonData(
                                                      style: ButtonStyle(
                                                          surfaceTintColor:
                                                              WidgetStatePropertyAll(
                                                                  Colors.white),
                                                          backgroundColor:
                                                              WidgetStatePropertyAll(
                                                                  Colors
                                                                      .yellow)),
                                                      color: Colors.red))),
                                      bold:
                                          const QuillToolbarToggleStyleButtonOptions(
                                              // tooltip: "Negroo",
                                              iconTheme: QuillIconTheme(
                                                  iconButtonSelectedData:
                                                      IconButtonData(
                                        style: ButtonStyle(
                                            backgroundColor:
                                                WidgetStatePropertyAll(
                                                    AppColors.primaryColor)),
                                      ))),
                                      italic:
                                          const QuillToolbarToggleStyleButtonOptions(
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
                                          const QuillToolbarToggleStyleButtonOptions(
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
                                    decoration:
                                        const BoxDecoration(color: Colors.red)),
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
                                  configurations: QuillEditorConfigurations(
                                    maxHeight: 90,
                                  ),
                                )),
                          ),

                          const SizedBox(height: 20),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[700],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.symmetric(vertical: 16),
                            ),
                            onPressed: _hasContent ? _guardarOracion : null,
                            child: Text(
                              'Guardar Oración',
                              style: TextStyle(color: Colors.white),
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
    );
  }
}
