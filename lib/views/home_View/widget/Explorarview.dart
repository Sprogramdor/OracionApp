import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/models/articulo.dart';

import 'package:mi_app_oraciones/models/santo.dart';

import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/eventos_View/postal.dart';
import 'package:mi_app_oraciones/views/home_View/widget/Expopostal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class Explorarview extends StatefulWidget {
  //final Function(double) onFontSizeChanged;
  final Articulo eve;

  const Explorarview({
    super.key,
    required this.eve,
  });

  @override
  State<Explorarview> createState() => _ExplorarviewState();
}

class _ExplorarviewState extends State<Explorarview> {
  @override
  void initState() {
    super.initState();
  }

// 1. Crea el controlador
  final ScreenshotController screenshotController = ScreenshotController();
  bool capturando = false;

  void compartirTarjeta() async {
    // 1. Mostrar overlay de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: LoadingAnimationWidget.hexagonDots(
            color: const Color.fromARGB(255, 182, 226, 255), size: 45),
      ),
    );

    try {
      // 2. CAPTURAR EL WIDGET INVISIBLE
      // Esto genera la imagen basándose en el diseño que hicimos arriba, no en la pantalla
      final image = await screenshotController.captureFromWidget(
        TarjetaExpoCompartir(
          santo: widget.eve,
        ),
        pixelRatio: 2.0, // Para que la imagen sea de alta calidad
      );

      if (image != null) {
        final directory = await getApplicationDocumentsDirectory();
        final imagePath = await File('${directory.path}/articulo.png').create();
        await imagePath.writeAsBytes(image);

        if (Navigator.canPop(context)) Navigator.pop(context);

        // 3. ENVIAR IMAGEN + TEXTO (Descripción)
        await Share.shareXFiles(
          [XFile(imagePath.path)],
          text: "*${widget.eve.titulo}*\n\n${widget.eve.contenido}",
        );
      }
    } catch (e) {
      if (Navigator.canPop(context)) Navigator.pop(context);
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.90, // Empieza al 60% de la pantalla
      minChildSize: 0.8, // Tamaño mínimo
      maxChildSize: 0.95, // Puede subir casi hasta el tope
      expand: false,
      builder: (context, scrollController) {
        return Screenshot(
            controller: screenshotController,
            child: Container(
              //height: 320,
              padding: EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                    top: Radius.circular(25.0), bottom: Radius.circular(25.0)),
              ),
              child: Stack(
                // Stack para que el botón de compartir flote sobre el contenido

                children: [
                  Column(
                    children: [
                      // Barra pequeña para indicar que se puede arrastrar
                      if (!capturando)
                        Center(
                          child: Container(
                            margin: const EdgeInsets.only(top: 10),
                            height: 5,
                            width: 40,
                            decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),

                      // Botón cerrar alineado a la derecha
                      if (!capturando)
                        Padding(
                            padding: EdgeInsetsGeometry.only(top: 6, right: 10),
                            child: Align(
                              alignment: Alignment.topRight,
                              child: IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => Navigator.pop(context),
                              ),
                            )),

                      // Contenido principal con scroll propio
                      Expanded(
                        child: ListView(
                          controller:
                              scrollController, // Vinculamos el scroll de la hoja
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          children: [
                            // IMAGEN

                            Center(
                              child: CachedNetworkImage(
                                imageUrl: widget.eve.imag ?? "",
                                // imageBuilder es lo que nos permite aplicar el redondeo correctamente
                                imageBuilder: (context, imageProvider) =>
                                    Container(
                                  width: 135,
                                  height: 130,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    image: DecorationImage(
                                      image: imageProvider,
                                      fit: BoxFit
                                          .cover, // Importante: Cover asegura que la imagen llegue a las esquinas redondeadas
                                    ),
                                  ),
                                ),
                                placeholder: (context, url) => Container(
                                    width: 135,
                                    height: 225,
                                    child: Center(
                                      child: LoadingAnimationWidget.hexagonDots(
                                          color: AppColors.primaryColor,
                                          size: 45),
                                    )),
                                errorWidget: (context, url, error) => Container(
                                  width: 120,
                                  height: 150,
                                  decoration: BoxDecoration(
                                    // borderRadius: BorderRadius.circular(18),
                                    image: const DecorationImage(
                                      image: AssetImage('assets/user4.png'),
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // TÍTULO
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.inactive,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                widget.eve.titulo,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 24),
                              ),
                            ),

                            const SizedBox(height: 15),

                            Center(
                              child: Text(widget.eve.subtitulo,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18)),
                            ),

                            SizedBox(
                              height: 6,
                            ),

                            const SizedBox(height: 15),

                            Text(widget.eve.contenido,
                                textAlign: TextAlign.justify,
                                style: TextStyle(
                                  height: 1.6,
                                  color: Colors.grey[800],
                                  fontSize: 18,
                                )),
                            const SizedBox(height: 10),
                            // DESCRIPCIÓN (Con scroll interno opcional)
                            // Nota: Al estar dentro de un ListView con scrollController,
                            // ya es scrollable por defecto.
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: widget.eve.listado
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                int idx = entry.key + 1;
                                String texto = entry.value.toString();

                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment
                                        .start, // Alinea el número arriba
                                    children: [
                                      // El número con un ancho fijo para que todo lo demás se alinee
                                      SizedBox(
                                        width: 25,
                                        child: Text("$idx. ",
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold)),
                                      ),
                                      // El texto que ahora sí puede saltar de línea sin pegarse al borde
                                      Expanded(
                                        child: Text(
                                          texto,
                                          style: TextStyle(fontSize: 18),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                            // Espacio extra al final para que el botón sticky no tape el texto
                            const SizedBox(height: 80),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!capturando) // BOTÓN STICKY (Compartir)
                    Positioned(
                      bottom: 20,
                      right: 0,
                      left: 0, // Lo hacemos ancho para que sea fácil de tocar
                      child: Center(
                          child: SizedBox(
                        width: 200,
                        child: ElevatedButton.icon(
                            onPressed: () {
                              compartirTarjeta();
                            },
                            icon: const Icon(
                              Icons.ios_share_outlined,
                              color: Colors.white,
                              size: 25,
                            ),
                            label: const Text("Compartir",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15)),
                              elevation: 5,
                            )),
                      )),
                    ),
                ],
              ),
            ));
      },
    );
  }
}
