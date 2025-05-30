import 'package:flutter/material.dart';

import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/widget/formatoButton.dart';

import 'package:custom_rich_editor/rich_editor.dart';

class Neworacion extends StatefulWidget {
  const Neworacion({super.key});

  @override
  State<Neworacion> createState() => _NeworacionState();
}

class _NeworacionState extends State<Neworacion> {
  final _formKey = GlobalKey<FormState>();
  final GlobalKey<RichEditorState> _editorK = GlobalKey();
  bool _isEditorVisible = true;

  final TextEditingController _tituloCtrl = TextEditingController();
  final TextEditingController _enlaceCtrl = TextEditingController();
  final TextEditingController _oracionCtrl = TextEditingController();
  bool _isEditorLoaded = false;

  bool botonActivo = false;

  void _actualizarEstado() {
    setState(() {
      botonActivo = _tituloCtrl.text.trim().isNotEmpty ||
          _oracionCtrl.text.trim().isNotEmpty;
    });
  }

  @override
  void dispose() {
    _editorK.currentState?.dispose();
    // Muy importante para evitar bugs al salir de la pantalla

    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    Future.delayed(Duration(milliseconds: 800), () {
      setState(() {
        //_isEditorVisible = true;
        _isEditorLoaded = true;
      });
    });
  }

  void _guardarOracion() {
    // Aquí puedes guardar en Firebase o donde desees
    print('Guardado');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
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
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _tituloCtrl,
                        onChanged: (_) => _actualizarEstado(),
                        decoration: InputDecoration(
                          labelText: 'Nombre de la Oración',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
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
                      const SizedBox(height: 12),

                      // Editor o cargador
                      Container(
                        height: 350,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Stack(
                          children: [
                            Visibility(
                              visible: _isEditorVisible,
                              child: RichEditor(
                                key: _editorK,
                                value: '',
                                editorOptions: RichEditorOptions(
                                  placeholder: 'Start typing',
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 5.0),
                                  baseFontFamily: 'sans-serif',
                                  barPosition: BarPosition.BOTTOM,
                                  enableVideo: false,
                                ),
                              ),
                            ),
                            if (!_isEditorLoaded)
                              Container(
                                height: 360,
                                padding: EdgeInsets.symmetric(horizontal: 5.0),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  //borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Divider(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: botonActivo ? _guardarOracion : null,
                        child: Text(
                          'Guardar Oración',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
