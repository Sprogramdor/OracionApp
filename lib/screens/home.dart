import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/OracionViewModel.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/widget/cardOracion.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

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

  @override
  void initState() {
    super.initState();
    focusNode = FocusNode();
    controller = TextEditingController();
    //borrarTodasLasOraciones();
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

    return /*GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusScope.of(context).unfocus();*/
        /*Provider.of<OracionProvider>(context, listen: false).setQuery('');
          controller.clear();
        },
        child:*/
        Stack(
      children: [
        // Contenido principal
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 30),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 25.5),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre de oración',
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: tieneFocus
                      ? const Color.fromARGB(255, 255, 255, 255)
                      : Color.fromARGB(255, 241, 242, 244), // color de fondo
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color:
                          AppColors.primaryColor, // Aquí el color que quieras
                      width: 2.0,
                    ),
                  ),
                  suffixIcon: controller.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close),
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
            Padding(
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
            ),
            Expanded(
              child: provedor.oracionesFiltradas.isEmpty
                  ? Center(
                      child: Text(
                        "No hay resultados.",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    )
                  : Consumer<OracionProvider>(
                      builder: (_, provider, __) {
                        return ListView.builder(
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
          bottom: 20,
          right: 20,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  const Color.fromARGB(255, 209, 133, 18), // color de fondo
              elevation: 6, // sombra
              padding:
                  EdgeInsets.symmetric(horizontal: 20, vertical: 14), // tamaño
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15), // bordes redondos
              ),
            ),
            onPressed: () {
              // borrarTodasLasOraciones();
              // acción del botón
              Navigator.pushNamed(context, '/Noracion');
            },
            child: Row(
              children: [
                Icon(Icons.add, color: Colors.white),
                SizedBox(width: 8),
                Text("Nueva oración", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
