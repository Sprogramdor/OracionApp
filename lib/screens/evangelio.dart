import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/evengelioViewModel.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';

import '../views/evangelio_View/widget/fontSize.dart';

class Evangelio extends StatefulWidget {
  const Evangelio({super.key});

  @override
  State<Evangelio> createState() => _EvangelioState();
}

class _EvangelioState extends State<Evangelio> {
  final viewModel = EvengalioviewModel();

  late Future<void> _future;
  double fontSizeN = 18; //
  final now = DateTime.now();
  final pref = PreferencesViewModel();
  String fguardada = '';
  bool bandera = false;

  @override
  void initState() {
    super.initState();

    fontSizeN = pref.obtenerPreferencia('FontSize') ?? 18;

    fguardada = pref.obtenerPreferencia('fechaSave') ?? 'sin fecha';
    String today = DateTime.now().toIso8601String().substring(0, 10);

    if (fguardada == today) {
      bandera = true;
    } else {
      print(fguardada);
    }
    _future = viewModel.inicializarEvangelio();
  }

  Future<void> _recargar() async {
    setState(() {
      _future = viewModel.fetchEvangelioDelDia();
    });
  }

  @override
  Widget build(BuildContext context) {
    final unescape = HtmlUnescape();

    String cleanHtml(String htmlText) {
      String sinEtiquetas = htmlText
          .replaceAll(RegExp(r'<br ?/?>'), '\n')
          .replaceAll(RegExp(r'</p>'), '\n\n')
          .replaceAll(RegExp(r'<[^>]*>'), '');

      return unescape.convert(sinEtiquetas).trim();
    }

    return FutureBuilder(
      future: _future,
      builder: (context, snapshot) {
        if (viewModel.isLoading) {
          return const Center(
              child: CircularProgressIndicator(
            color: AppColors.primaryColor,
          ));
        }

        if (viewModel.error != null) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off, size: 60, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay conexión o hubo un error',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ButtonStyle(
                      backgroundColor:
                          WidgetStateProperty.all(AppColors.primaryColor),
                      foregroundColor: WidgetStateProperty.all(Colors.white),
                    ),
                    onPressed: _recargar,
                    icon: Icon(Icons.refresh),
                    label: Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        final data = viewModel.evangelio!;
        final ahora = DateTime.now();
        final formatter = DateFormat('d \'de\' MMMM \'de\' y', 'es_ES');
        final fechaFormateada = formatter.format(ahora);

        return Stack(
          children: [
            RefreshIndicator(
              color: AppColors.primaryColor,
              onRefresh: _recargar,
              child: Column(
                children: [
                  const SizedBox(height: 25),
                  Container(
                    // Margen exterior

                    padding: const EdgeInsets.only(left: 23),
                    alignment: Alignment.topLeft,
                    child: Row(
                      children: [
                        Text(
                          "Hoy $fechaFormateada",
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          margin: const EdgeInsets.only(left: 66),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor, // Color de fondo
                            borderRadius:
                                BorderRadius.circular(13), // Bordes redondeados
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              )
                            ],
                          ),
                          child: IconButton(
                              color: Colors.white,
                              onPressed: () {
                                _mostrarSelectorDeFuente(context);
                              },
                              icon: const Icon(
                                CupertinoIcons.textformat_size,
                                color: Colors.white,
                              )),
                        )
                      ],
                    ),
                  ),
                  const Divider(
                    color: Color.fromARGB(255, 214, 214, 214),
                    thickness: 1.5,
                    indent: 25,
                    endIndent: 25,
                  ),
                  const SizedBox(height: 15),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Lectura del Día',
                                style: TextStyle(
                                    fontSize: 26, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(width: 30),
                              Image.asset('assets/book6.png',
                                  width: 35, height: 32),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Text(
                            cleanHtml(data.lecturaDelDia),
                            style: TextStyle(fontSize: fontSizeN),
                          ),
                          const SizedBox(height: 50),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Evangelio del Día',
                                style: TextStyle(
                                    fontSize: 26, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 30),
                              Image.asset('assets/book6.png',
                                  width: 35, height: 32),
                            ],
                          ),
                          const SizedBox(height: 15),
                          Text(
                            cleanHtml(data.santoEvangelio),
                            style: TextStyle(fontSize: fontSizeN),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // BOTÓN flotante en esquina inferior derecha
            /* Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton(
                backgroundColor: const Color.fromARGB(255, 134, 66, 2),
                foregroundColor: Colors.white,
                heroTag: 'botonFuente',
                onPressed: () {
                  _mostrarSelectorDeFuente(context);
                },
                child: const Icon(CupertinoIcons.textformat),
              ),
            )*/
          ],
        );
      },
    );
  }

  void _mostrarSelectorDeFuente(BuildContext context) {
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
                });
              },
            ));
  }
}
