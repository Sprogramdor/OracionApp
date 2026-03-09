import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/models/frases.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/utils/transsic.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/readOracion.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vibration/vibration.dart';

class Cardfrases extends StatefulWidget {
  final Frases or;
  const Cardfrases({super.key, required this.or});

  @override
  State<Cardfrases> createState() => _CardfrasesState();
}

class _CardfrasesState extends State<Cardfrases> {
  late String fondoSeleccionado;

  final ScreenshotController screenshotController = ScreenshotController();
  bool capturando = false;

  @override
  void initState() {
    super.initState();
    // 2. Definimos la lista aquí
    List<String> fondos = [
      "fc1",
      "fc2",
      "fc3",
      "fc4",
      "fc5",
      "fc6",
      "fc7",
      "fc8",
      "fc9",
      "fc10",
      "fc11",
      "fc12",
      "fc13",
      "fc14",
      "fc15",
      "fc16",
      "fc17",
    ];

    // 3. Shuffle y asignación solo una vez al iniciar
    fondos.shuffle();
    fondoSeleccionado = fondos[0];
  }

  void compartirTarjeta22() async {
    // A. Mostramos el overlay de carga inmediatamente
    showDialog(
      context: context,
      barrierDismissible: false, // El usuario no puede cerrarlo tocando fuera
      builder: (context) => Center(
        child: LoadingAnimationWidget.hexagonDots(
            color: const Color.fromARGB(255, 182, 226, 255), size: 45),
      ),
    );

    try {
      // 1. Ocultamos los botones de la UI (Cerrar y Compartir)
      setState(() => capturando = true);

      // 2. Esperamos a que Flutter renderice la UI sin los botones
      await Future.delayed(const Duration(milliseconds: 100));

      // 3. Capturamos la imagen
      final image = await screenshotController.capture();

      // 4. Mostramos los botones de nuevo
      setState(() => capturando = false);

      if (image != null) {
        final directory = await getApplicationDocumentsDirectory();
        final imagePath =
            await File('${directory.path}/Frase del Dia.png').create();
        await imagePath.writeAsBytes(image);

        // B. Cerramos el overlay de carga antes de mostrar el menú de compartir
        if (Navigator.canPop(context)) Navigator.pop(context);

        final params = ShareParams(
          files: [XFile(imagePath.path)],
          text:
              "✨Encuentra más frases inspiradoras en Paz y Bien App \n\n Descárgala aquí: https://play.google.com/",
        );
        await SharePlus.instance.share(params);
      } else {
        // Si algo falla, también cerramos el cargando
        if (Navigator.canPop(context)) Navigator.pop(context);
      }
    } catch (e) {
      // En caso de error crítico, cerramos el cargando para no bloquear al usuario
      if (Navigator.canPop(context)) Navigator.pop(context);
      print("Error al compartir: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Screenshot(
        controller: screenshotController,
        child: Container(
          width: double.infinity,
          constraints:
              const BoxConstraints(minHeight: 190), // Un poco más compacto
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(6),
          child: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                colorFilter: ColorFilter.mode(
                  const Color.fromARGB(156, 0, 0, 0).withOpacity(
                      0.4), // 0.5 es la opacidad (más alto = más oscuro)
                  BlendMode
                      .darken, // 'dstIn' mantiene los colores originales pero aplica la opacidad del filtro
                ),
                image: AssetImage("assets/$fondoSeleccionado.jpg"),
                fit: BoxFit.cover,
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: const Color.fromARGB(49, 150, 150, 150),
                width: 2.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  // 2. Título con padding interno en lugar de Positioned.fill para evitar el error de Stack
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 40, 15, 12),
                    child: Text(
                      widget.or.contenido,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: widget.or.contenido.length >= 50 ? 17 : 20,
                        fontWeight: FontWeight.w600,
                        color: const Color.fromARGB(255, 255, 255, 255),
                      ),
                    ),
                  ),
                  // 3. Indicador de hora en la esquina superior derecha

                  Positioned(
                    bottom: 10,
                    left: 12,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.or.titulo,
                          style: TextStyle(
                              color: const Color.fromARGB(255, 255, 255, 255),
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontStyle: FontStyle.italic),
                        ),
                        Text(
                          widget.or.subtitulo,
                          style: TextStyle(
                              color: const Color.fromARGB(255, 255, 255, 255),
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),

                  if (!capturando)
                    Positioned(
                      bottom: 10,
                      right: 12,
                      child: GestureDetector(
                        onTap: () {
                          compartirTarjeta22();
                        },
                        child: CircleAvatar(
                          backgroundColor: const Color.fromARGB(255, 20, 20, 20)
                              .withOpacity(0.4),
                          child: const Icon(
                            CupertinoIcons.share,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  if (capturando)
                    Positioned(
                        bottom: 10,
                        right: 12,
                        child: Text("App Paz y Bien",
                            style: TextStyle(
                                color: const Color.fromARGB(255, 255, 255, 255),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontStyle: FontStyle.italic))),
                ],
              ),
            ),
          ),
        ));
  }
}
