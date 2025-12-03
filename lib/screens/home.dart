import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/OracionViewModel.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/widget/cardOracion.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:segmented_button_slide/segmented_button_slide.dart';

import '../models/oracion.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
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

  @override
  void initState() {
    super.initState();
    focusNode = FocusNode();
    controller = TextEditingController();
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
    focusNode.addListener(() {
      setState(() {
        tieneFocus = focusNode.hasFocus;
      });
    });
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
    final provedor = context.watch<OracionProvider>();

    return Stack(
      children: [
        // Contenido principal
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.5),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre de oración',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: tieneFocus
                      ? const Color.fromARGB(255, 235, 246, 251)
                      : const Color(0xFFC8D8F1), // color de fondo
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: tieneFocus
                          ? const Color.fromARGB(255, 68, 164, 242)
                              .withOpacity(1)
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
              selectedEntry: opcionSeleccionada,
              onChange: (selected) {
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
                  //icon: Icons.home_rounded,
                  label: "Todas las Oraciones",
                ),
                SegmentedButtonSlideEntry(
                  //icon: Icons.list_rounded,
                  label: "Mis Oraciones",
                ),
              ],
              colors: const SegmentedButtonSlideColors(
                barColor: Color(0xFFC8D8F1),
                backgroundSelectedColor: Color.fromARGB(255, 235, 246, 251),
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
            /*   Padding(
              padding: EdgeInsets.symmetric(horizontal: 25.5),
              child: Row(
                children: [
                  ChoiceChip(
                    showCheckmark:
                        false, // <-- aquí le dices que no muestre el check
                    avatar: null,
                    selectedColor: Color.fromARGB(255, 187, 113, 17),
                    backgroundColor: Color.fromARGB(255, 241, 242, 244),
                    label: Text(
                      "Todas las Oraciones",
                      style: TextStyle(
                        color: opcionSeleccionada == 0
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                    selected: opcionSeleccionada == 0,
                    onSelected: (bool selected) {
                      setState(() {
                        opcionSeleccionada = 0;
                        Provider.of<OracionProvider>(context, listen: false)
                            .setFiltro(0);
                        // _filtrarOraciones2();
                      });
                    },
                  ),
                  SizedBox(width: 5),
                  ChoiceChip(
                    showCheckmark:
                        false, // <-- aquí le dices que no muestre el check
                    selectedColor: Color.fromARGB(255, 187, 113, 17),
                    backgroundColor: Color.fromARGB(255, 241, 242, 244),
                    label: Text(
                      "Oraciones Guardadas",
                      style: TextStyle(
                        color: opcionSeleccionada == 1
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                    selected: opcionSeleccionada == 1,
                    onSelected: (bool selected) {
                      setState(() {
                        opcionSeleccionada = 1;
                      });
                      //_filtrarOraciones2();
                      Provider.of<OracionProvider>(context, listen: false)
                          .setFiltro(1);
                    },
                  ),
                ],
              ),
            ),*/
            Expanded(
              child: provedor.oracionesFiltradas.isEmpty
                  ? const Center(
                      child: Text(
                        "No hay resultados.",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    )
                  : Consumer<OracionProvider>(
                      builder: (_, provider, __) {
                        return ListView.builder(
                          controller: _scrollController,
                          itemCount: provider.oracionesFiltradas.length,
                          itemBuilder: (_, i) {
                            final o = provider.oracionesFiltradas[i];
                            return Cardoracion(
                              orc: o,
                              titulo: o.titulo,
                            );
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
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 19, 139, 237),
                elevation: 6,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(_showLargeButton ? 15 : 50),
                ),
              ),
              onPressed: () {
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
