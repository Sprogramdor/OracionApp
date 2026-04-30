import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/providers/articulosprovider.dart';
import 'package:mi_app_oraciones/providers/eventosprovider.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/frasesprovider.dart';
import 'package:mi_app_oraciones/providers/lecturamodeprovider.dart';
import 'package:mi_app_oraciones/providers/misterioprovider.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/providers/santosprovider.dart';
import 'package:mi_app_oraciones/providers/ttsprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/OracionViewModel.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/readOracion.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/widget/cardOracion.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:segmented_button_slide/segmented_button_slide.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import 'package:vibration/vibration.dart';

import '../models/oracion.dart';

class Oraciones extends StatefulWidget {
  const Oraciones({super.key});

  @override
  State<Oraciones> createState() => _OracionesState();
}

class _OracionesState extends State<Oraciones>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  int opcionSeleccionada = 0;
  final viewModel = Oracionviewmodel();
  late TextEditingController controller;

  List<Oracion> oraciones = [];
  String terminoBusqueda = '';

  bool isLoading = true;

  late FocusNode focusNode;
  bool tieneFocus = false;

  late ScrollController _scrollController;
  final bool _isScrollingDown = false;
  bool _showLargeButton = true;

  late bool tutorial;
  GlobalKey keyButton = GlobalKey();
  final GlobalKey keytab = GlobalKey();
  late List<TargetFocus> _targets;
  late TutorialCoachMark tutorialCoachMark;

  @override
  void initState() {
    super.initState();
    final providernv = context.read<NavigationProvider>();
    _targets = [
      TargetFocus(
        identify: "Target 1",
        keyTarget: keyButton,
        paddingFocus: 3,
        contents: [
          TargetContent(
              align: ContentAlign.left,
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(bottom: 15),
                    child: Text(
                      textAlign: TextAlign.left,
                      "Guarda nuevas oraciones aquí",
                      style: TextStyle(
                          color: AppColors.active,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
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
                      style:
                          TextStyle(color: AppColors.whiteColor, fontSize: 15),
                    ),
                  )
                ],
              )),
        ],
      ),
      TargetFocus(
        enableOverlayTab: false, // Bloquea el toque en lo oscuro
        enableTargetTab: false, // BLOQUEA el toque en el foco (el botón real)
        identify: "Target 2",
        keyTarget: keytab,
        paddingFocus: 2, // <--- Redúcelo, ej: 2, 5 o 8.
        radius: 10, // <--- Ajusta la redondez de las esquinas
        shape: ShapeLightFocus
            .RRect, // <--- Tip PRO: Usa RRect para que se adapte a la forma rectangular del botón
        contents: [
          TargetContent(
              align: ContentAlign.bottom,
              //customPosition: CustomTargetContentPosition(bottom: 225),
              child: Column(
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 60),
                    child: Text(
                      "Usa este interruptor para filtrar entre todas las oraciones o las tuyas propias.",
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
                      PreferencesViewModel()
                          .guardarPreferencia("tutoOracion", true);
                      final tf = PreferencesViewModel()
                          .obtenerPreferencia("tutoOracion");
                      providernv.changeTuto(true);

                      print("imprimeindo entiendo> $tf");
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

    Future.delayed(const Duration(milliseconds: 50), () async {
      await PreferencesViewModel().init();
      final providerfont = context.read<FuenteProvider>();
      tutorial = PreferencesViewModel().obtenerPreferencia("tutoOracion") ??
          providernv.tutorial;

      print("tutorial 1 > $tutorial");
      final providercolor = context.read<LecturaProvider>();
      double fot = PreferencesViewModel().obtenerPreferencia("OracionF") ??
          providerfont.fontSize;
      int idcolor = PreferencesViewModel().obtenerPreferencia("ColorLecture") ??
          providercolor.fontSize;

      providerfont.cambiarFuente(fot);
      providercolor.cambiarColor(idcolor);
      providernv.changeTuto(tutorial);

      final provider = context.read<OracionProvider>();

      final provider2 = context.read<Eventosprovider>();

      final provider3 = context.read<Santosprovider>();

      final provider4 = context.read<MisterioProvider>();

      final providerFrases = context.read<Frasesprovider>();

      await Future.wait([
        provider4.inicializar(), //misterios
        // Creamos una función anónima asíncrona para estos dos:
        () async {
          await provider.descaOraciones(); // 1. Descarga
          await provider.operaciones(); // 2. Procesa (solo cuando termina el 1)
        }(),
        //provider.descaOraciones(), //oraciones
        //provider.operaciones(),
        provider2.descaOraciones(), //eventos
        provider3.descaOraciones(), // Santos
        providerFrases.inicializar2()
      ]);
    });

    focusNode = FocusNode();
    controller = TextEditingController();
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
    focusNode.addListener(() {
      setState(() {
        tieneFocus = focusNode.hasFocus;
      });
    });

//
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final navProvider = Provider.of<NavigationProvider>(context, listen: false);
    // Usamos addPostFrameCallback para asegurar que el widget esté pintado
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showTutorial();

      if (navProvider.currentIndex == 1 && navProvider.tutorial == false) {
        tutorialCoachMark.show(context: context);
      }

      if (navProvider.currentIndex != 1 && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }

      if (navProvider.currentIndex != 1) {
        FocusManager.instance.primaryFocus?.unfocus();
        controller.clear(); // limpiar texto
        FocusScope.of(context).unfocus(); // quitar focus
        Provider.of<OracionProvider>(context, listen: false)
            .setQuery(''); // limpiar filtro
        setState(() {}); // refrescar para ocultar la X
      }
    });
  }

  void showTutorial() {
    tutorialCoachMark = TutorialCoachMark(
      targets: _targets,
      hideSkip: true,
      colorShadow:
          const Color.fromARGB(255, 52, 79, 125), // Color del fondo oscuro
      onClickTarget: (target) {
        print("Clic en: ${target.identify}");
      },
    );
  }

  @override
  void dispose() {
    focusNode.dispose();
    controller.dispose();

    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.userScrollDirection ==
        ScrollDirection.reverse) {
      if (_showLargeButton) {
        setState(() => _showLargeButton = false);
      }
    } else if (_scrollController.position.userScrollDirection ==
        ScrollDirection.forward) {
      if (!_showLargeButton) {
        setState(() => _showLargeButton = true);
      }
    }
  }

  Future<void> borrarTodasLasOraciones() async {
    final dir = await getApplicationDocumentsDirectory();
    final carpeta = Directory('${dir.path}/oraciones');

    if (await carpeta.exists()) {
      final archivos = carpeta.listSync();

      for (var f in archivos) {
        if (f.path.endsWith(".json")) {
          await File(f.path).delete();
        }
      }

      print("Todas las oraciones fueron eliminadas.");
    } else {
      print("La carpeta no existe.");
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // NECESARIO
    return Stack(
      children: [
        // Contenido principal
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre de oración',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: tieneFocus
                      ? AppColors.active
                      : AppColors.inactive, // color de fondo
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: tieneFocus
                          ? AppColors.primaryColor.withOpacity(1)
                          : const Color(
                              0xFFC8D8F1), // Aquí el color que quieras
                      width: 2.0,
                    ),
                  ),
                  suffixIcon: controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            controller.clear(); // limpiar texto
                            FocusScope.of(context).unfocus(); // quitar focus
                            Provider.of<OracionProvider>(context, listen: false)
                                .setQuery(''); // limpiar filtro
                            setState(() {}); // refrescar para ocultar la X
                          },
                        )
                      : null,
                ),
                onChanged: (value) {
                  Provider.of<OracionProvider>(context, listen: false)
                      .setQuery(value);
                  Provider.of<OracionProvider>(context, listen: false)
                      .setFiltro(0);
                  setState(() {
                    opcionSeleccionada = 0;
                  });
                },
              ),
            ),
            const SizedBox(height: 10),
            SegmentedButtonSlide(
              key: keytab,
              selectedEntry: opcionSeleccionada,
              onChange: (selected) async {
                if (await Vibration.hasVibrator()) {
                  Vibration.vibrate(duration: 20, amplitude: 128);
                }
                setState(() => opcionSeleccionada = selected);

                if (opcionSeleccionada == 0) {
                  Provider.of<OracionProvider>(context, listen: false)
                      .setFiltro(0);
                } else {
                  //_filtrarOraciones2();
                  Provider.of<OracionProvider>(context, listen: false)
                      .setFiltro(1);
                }
              },
              entries: const [
                SegmentedButtonSlideEntry(
                  //icon: Icons.Oraciones_rounded,
                  label: "Todas las Oraciones",
                ),
                SegmentedButtonSlideEntry(
                  //icon: Icons.list_rounded,
                  label: "Mis Oraciones",
                ),
              ],
              colors: const SegmentedButtonSlideColors(
                barColor: AppColors.inactive,
                backgroundSelectedColor: AppColors.active,
              ),
              /* slideShadow: [
                BoxShadow(
                  color: const Color.fromARGB(255, 68, 164, 242).withOpacity(1),
                  blurRadius: 5,
                  spreadRadius: 1,
                )
              ],*/
              margin: const EdgeInsets.all(16),
              height: 30,
              padding: const EdgeInsets.all(8),
              borderRadius: BorderRadius.circular(10),
              selectedTextStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color.fromARGB(255, 0, 0, 0),
              ),
              unselectedTextStyle: const TextStyle(
                fontWeight: FontWeight.w400,
                color: Color.fromARGB(255, 74, 72, 72),
              ),
              hoverTextStyle: const TextStyle(
                color: Colors.orange,
              ),
            ),
            Expanded(
              child: Consumer<OracionProvider>(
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
                    return Center(
                        child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/delet.png',
                          width: 60,
                          height: 60,
                          fit: BoxFit.contain,
                        ),
                        const Text(
                          "No hay resultados.",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ));
                  }

                  // ESTADO 3 → hay resultados
                  return ListView.builder(
                    itemCount: provider.oracionesFiltradas.length,
                    controller: _scrollController,
                    itemBuilder: (_, i) {
                      final o = provider.oracionesFiltradas[i];
                      return GestureDetector(
                          onTap: () async {
                            // 1. Quitar el teclado
                            FocusManager.instance.primaryFocus?.unfocus();

                            // 2. Limpiar el texto del buscador y el filtro del Provider
                            controller.clear();
                            provider.setQuery(
                                ''); // Suponiendo que 'provider' es el OracionProvider

                            // 3. Refrescar la UI para que desaparezca el icono de la 'X'
                            setState(() {});

                            // 4. (Opcional) Un pequeño delay para que la animación del teclado no se vea brusca
                            await Future.delayed(Duration(milliseconds: 100));
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => Readoracion(or: o),
                              ),
                            );
                            // 5. Ahora sí, puedes dejar que el Card haga su navegación
                            // o navegar tú manualmente si el Card no lo hace.
                          },
                          child: Cardoracion(
                            orc: o,
                            titulo: o.titulo,
                          ));
                    },
                  );
                },
              ),
            )
          ],
        ),

        // Botón flotante
        Positioned(
          bottom: 30,
          right: 20,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            width: _showLargeButton ? 170 : 56,
            height: 56,
            child: ElevatedButton(
              key: keyButton,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                elevation: 6,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(_showLargeButton ? 15 : 50),
                ),
              ),
              onPressed: () async {
                if (await Vibration.hasVibrator()) {
                  Vibration.vibrate(duration: 20, amplitude: 128);
                }
                FocusManager.instance.primaryFocus?.unfocus();
                controller.clear(); // limpiar texto
                FocusScope.of(context).unfocus(); // quitar focus
                Provider.of<OracionProvider>(context, listen: false)
                    .setQuery(''); // limpiar filtro
                setState(() {}); // refrescar para ocultar la X
                Navigator.pushNamed(context, '/Noracion');
              },
              child: _showLargeButton
                  ? const Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Colors.white),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            "Nueva oración",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                            overflow: TextOverflow.fade,
                            softWrap: false,
                          ),
                        ),
                      ],
                    )
                  : const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
