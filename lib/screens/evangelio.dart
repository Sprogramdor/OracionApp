import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/evengelioViewModel.dart';
import 'package:html_unescape/html_unescape.dart';

import '../views/evangelio_View/widget/fontSize.dart';

class Evangelio extends StatefulWidget {
  const Evangelio({super.key});

  @override
  State<Evangelio> createState() => _EvangelioState();
}

class _EvangelioState extends State<Evangelio> {
  final viewModel = EvengalioviewModel();
  late Future<void> _future;
  double fontSizeN = 18; // en tu StatefulWidget
  final now = DateTime.now();
  @override
  void initState() {
    super.initState();

    _future = viewModel.fetchEvangelioDelDia();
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
              padding: const EdgeInsets.all(24),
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
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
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
                    padding: const EdgeInsets.only(left: 23),
                    alignment: Alignment.topLeft,
                    child: Text(
                      "Hoy $fechaFormateada",
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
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
                              SizedBox(width: 30),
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
            Positioned(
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
            )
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
              onFontSizeChanged: (nuevoValor) {
                setState(() {
                  fontSizeN = nuevoValor;
                });
              },
            ));
  }
}
