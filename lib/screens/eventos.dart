import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/providers/eventosprovider.dart';
import 'package:mi_app_oraciones/providers/santosprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/eventos_View/cardE.dart';
import 'package:mi_app_oraciones/views/eventos_View/cardSanto.dart';
import 'package:mi_app_oraciones/views/eventos_View/cardvacioS.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:vibration/vibration.dart';

class Eventos extends StatefulWidget {
  const Eventos({super.key});

  @override
  State<Eventos> createState() => _EventosState();
}

class _EventosState extends State<Eventos> {
  // Cambiamos el valor inicial a uno que tenga sentido (Febrero)

  //
  late int indiceMesActual;
  bool v = false;

  final PageController _santosController = PageController();
  int indiceSantoActual = 0;

  @override
  void initState() {
    super.initState();
    setState(() {
      indiceMesActual = DateTime.now().month - 1; // Mes del sistema
    });
  }

  final List<String> meses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre'
  ];
  @override
  Widget build(BuildContext context) {
    final lsp = context.watch<Santosprovider>();

    return Column(
      children: [
        // SECCIÓN 1: Saludo
        Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color:
                  AppColors.inactive, // Un fondo suave para resaltar el control
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              // Dentro de tu Row de flechas
              children: [
                // Flecha Izquierda: Solo aparece si hay más de un santo
                if (lsp.oracionesFiltradas.length > 1)
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_left,
                      color: AppColors.primaryColor,
                    ),
                    onPressed: () {
                      _santosController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                  ),

                Expanded(
                  child: Center(
                    child: Text(
                      lsp.oracionesFiltradas.length > 1
                          ? "Santos del Día"
                          : "Santo del Día",
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),

                // Flecha Derecha: Solo aparece si hay más de un santo
                if (lsp.oracionesFiltradas.length > 1)
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_right,
                      color: AppColors.primaryColor,
                    ),
                    onPressed: () {
                      _santosController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                  ),
              ],
            )),
        // const Divider(thickness: 1), // Línea divisoria

        // SECCIÓN 3: Sin eventos
        Column(children: [
          // <--- IMPORTANTE: Expanded vuelve aquí
          Consumer<Santosprovider>(builder: (_, provider, __) {
            // ESTADO 1 → cargando
            if (provider.cargando) {
              return Center(
                child: LoadingAnimationWidget.hexagonDots(
                    color: AppColors.primaryColor, size: 45),
              );
            }

            // ESTADO 2 → terminó pero no hay nada
            if (provider.cargado && provider.oracionesFiltradas.isEmpty) {
              print("vacios");
              return Cardvacios();
            }

            if (provider.oracionesFiltradas.isEmpty) {
              return Cardvacios();
            }

            // ESTADO 3 → hay resultados
            // En tu sección de "hay resultados" del Santo del Día
            return SizedBox(
              height: 170, // Ajusta según el alto de tu Card de Santo
              child: PageView.builder(
                controller: _santosController,
                itemCount: provider.oracionesFiltradas.length,
                onPageChanged: (index) {
                  setState(() => indiceSantoActual = index);
                },
                itemBuilder: (_, i) {
                  final santo = provider.oracionesFiltradas[i];
                  return CardSanto(
                    // Tu widget de la imagen circular
                    titulo: '', ev: santo,
                  );
                },
              ),
            );
          }

              // INDICADORES: Solo se muestran si hay más de un santo

              ),

          if (lsp.oracionesFiltradas.length > 1)
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: SmoothPageIndicator(
                  controller:
                      _santosController, // El mismo controlador del PageView
                  count: lsp.oracionesFiltradas.length,
                  effect: const ScrollingDotsEffect(
                    // Estilo moderno que se desplaza
                    activeDotColor: AppColors.primaryColor,
                    dotColor: Color.fromARGB(255, 193, 202, 207),
                    dotHeight: 8,
                    dotWidth: 8,
                  ),
                ))
        ]),

        // SECCIÓN 2: Selector de Mes
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start, // Alinea a la izquierda
            children: [
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween, // Separa título de botón
                children: [
                  const Text(
                    "Fiestas Litúrgicas",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  // Botón sutil para regresar al mes actual
                  TextButton.icon(
                    onPressed: () async {
                      if (await Vibration.hasVibrator()) {
                        Vibration.vibrate(duration: 20, amplitude: 128);
                      }
                      setState(() {
                        indiceMesActual = DateTime.now().month - 1;
                        Provider.of<Eventosprovider>(context, listen: false)
                            .setQuery(meses[indiceMesActual]);
                      });
                    },
                    icon: const Icon(Icons.today,
                        size: 18, color: AppColors.primaryColor),
                    label: const Text(
                      "Hoy",
                      style: TextStyle(
                          color: AppColors.primaryColor,
                          fontWeight: FontWeight.bold),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                "Seleccionar mes:",
                style: TextStyle(
                    fontSize: 14, color: Color.fromARGB(255, 90, 89, 89)),
              ),
              // Contenedor para que el dropdown se vea como en la imagen
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: AppColors
                          .inactive, // Un fondo suave para resaltar el control
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Flecha Izquierda
                        IconButton(
                          icon: const Icon(Icons.chevron_left),
                          color: AppColors.primaryColor,
                          onPressed: () {
                            setState(() {
                              // Si es Enero (0), vuelve a Diciembre (11), si no, resta 1
                              indiceMesActual = (indiceMesActual == 0)
                                  ? 11
                                  : indiceMesActual - 1;

                              Provider.of<Eventosprovider>(context,
                                      listen: false)
                                  .setQuery(meses[indiceMesActual]);
                            });
                          },
                        ),

                        // Nombre del Mes
                        Expanded(
                            child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            meses[indiceMesActual],
                            key: ValueKey<int>(
                                indiceMesActual), // Importante para que Flutter sepa que cambió
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w500),
                          ),
                        )),

                        // Flecha Derecha
                        IconButton(
                          /* style: ButtonStyle(
                              backgroundColor: WidgetStatePropertyAll(
                                  const Color.fromARGB(255, 255, 255, 255))),*/
                          color: AppColors.primaryColor,
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () {
                            setState(() {
                              // Si es Diciembre (11), vuelve a Enero (0), si no, suma 1
                              indiceMesActual = (indiceMesActual == 11)
                                  ? 0
                                  : indiceMesActual + 1;

                              Provider.of<Eventosprovider>(context,
                                      listen: false)
                                  .setQuery(meses[indiceMesActual]);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // SECCIÓN 3: Sin eventos
        Expanded(child: // <--- IMPORTANTE: Expanded vuelve aquí
            Consumer<Eventosprovider>(
          builder: (_, provider, __) {
            // ESTADO 1 → cargando
            if (provider.cargando) {
              return Center(
                child: LoadingAnimationWidget.hexagonDots(
                    color: AppColors.primaryColor, size: 45),
              );
            }

            // ESTADO 2 → terminó pero no hay nada
            if (provider.cargado && provider.oracionesFiltradas.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 40.0),
                child: Column(
                  children: [
                    const SizedBox(height: 25),
                    Image.asset(
                      'assets/delet.png',
                      width: 60,
                      height: 60,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Sin eventos",
                      style: TextStyle(
                          color: Color.fromARGB(255, 90, 90, 90), fontSize: 16),
                    ),
                  ],
                ),
              );
            }

            // ESTADO 3 → hay resultados
            return ListView.builder(
              itemCount: provider.oracionesFiltradas.length,
              //shrinkWrap: true, // <--- SOLUCIÓN CLAVE
              //  physics: const NeverScrollableScrollPhysics(),
              //controller: _scrollController,
              itemBuilder: (_, i) {
                final o = provider.oracionesFiltradas[i];
                return Cardevento(
                  titulo: o.titulo,
                  ev: o,
                );
              },
            );
          },
        )),
      ],
    );
  }
}
