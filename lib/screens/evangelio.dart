import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/lecturamodeprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/evengelioViewModel.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'package:provider/provider.dart';

class Evangelio extends StatefulWidget {
  const Evangelio({super.key});

  @override
  State<Evangelio> createState() => _EvangelioState();
}

class _EvangelioState extends State<Evangelio> {
  final viewModel = EvengalioviewModel();

  late Future<void> _future;
  double fontSizeN = 16.0; //
  double mediaQ = 1.2;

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

//final prefs = await SharedPreferences.getInstance();

    //  double? fp = prefs.getDouble("OracionF");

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

    final fuente = context.watch<FuenteProvider>();
    final colorRead = context.watch<LecturaProvider>();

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
          return Center(
              child: LoadingAnimationWidget.hexagonDots(
                  color: AppColors.primaryColor, size: 55));
        }

        if (viewModel.error != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  //const Icon(Icons.wifi_off, size: 60, color: Colors.grey),
                  Image.asset(
                    'assets/nowifi2.png',
                    width: 60,
                    height: 60,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Sin conexión a internet\n"
                    'Por favor, comprueba tu conexión a la red.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: colorRead.fontcolort),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ButtonStyle(
                      backgroundColor:
                          WidgetStateProperty.all(AppColors.primaryColor),
                      foregroundColor: WidgetStateProperty.all(Colors.white),
                    ),
                    onPressed: _recargar,
                    icon: Icon(
                      Icons.refresh,
                      color: AppColors.whiteColor,
                    ),
                    label: Text(
                      'Reintentar',
                      style: TextStyle(color: AppColors.whiteColor),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final data = viewModel.evangelio!;
        final ahora = DateTime.now();
        final formatter = DateFormat('d \'de\' MMMM \'del\' y', 'es_ES');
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
                          style: TextStyle(
                              fontSize: 18,
                              //fontWeight: FontWeight.bold,
                              color: colorRead.fontcolort),
                        ),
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
                              MediaQuery(
                                  data: MediaQuery.of(context).copyWith(
                                      textScaler: TextScaler.linear(mediaQ)),
                                  child: Text(
                                    'Lectura del Día',
                                    style: TextStyle(
                                        fontSize: fuente.fontSize,
                                        fontWeight: FontWeight.bold,
                                        color: colorRead.fontcolort),
                                  )),
                              const SizedBox(width: 30),
                              //Image.asset('assets/book6.png',width: 35, height: 32),
                            ],
                          ),
                          const SizedBox(height: 15),
                          MediaQuery(
                              data: MediaQuery.of(context).copyWith(
                                  textScaler: TextScaler.linear(mediaQ)),
                              child: Text(
                                cleanHtml(data.lecturaDelDia),
                                style: TextStyle(
                                    fontSize: fuente.fontSize,
                                    color: colorRead.fontcolort,
                                    height: 1.5),
                              )),
                          const SizedBox(height: 50),
                          Visibility(
                            visible: data.santoEvangelio.isNotEmpty,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                MediaQuery(
                                  data: MediaQuery.of(context).copyWith(
                                      textScaler: TextScaler.linear(mediaQ)),
                                  child: Text(
                                    'Evangelio del Día',
                                    style: TextStyle(
                                        fontSize: fuente.fontSize,
                                        fontWeight: FontWeight.bold,
                                        color: colorRead.fontcolort),
                                  ),
                                ),
                                const SizedBox(width: 30),
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),
                          MediaQuery(
                              data: MediaQuery.of(context).copyWith(
                                  textScaler: TextScaler.linear(mediaQ)),
                              child: Text(
                                cleanHtml(data.santoEvangelio),
                                style: TextStyle(
                                    fontSize: fuente.fontSize,
                                    color: colorRead.fontcolort,
                                    height: 1.5),
                              )),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
