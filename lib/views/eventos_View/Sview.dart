import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'package:mi_app_oraciones/models/santo.dart';

import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/eventos_View/postal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class santosViewSheet extends StatefulWidget {
  //final Function(double) onFontSizeChanged;
  final Santos eve;

  const santosViewSheet({
    super.key,
    required this.eve,
  });

  @override
  State<santosViewSheet> createState() => _santosViewSheetState();
}

class _santosViewSheetState extends State<santosViewSheet> {
  @override
  void initState() {
    super.initState();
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
// 1. Crea el controlador
  final ScreenshotController screenshotController = ScreenshotController();
  bool capturando = false;

  void compartirTarjeta1() async {
    // 1. Ocultamos los botones
    setState(() => capturando = true);

    // 2. Esperamos un brevísimo momento para que desaparezcan del UI
    await Future.delayed(const Duration(milliseconds: 50));

    // 3. Capturamos la imagen
    final image = await screenshotController.capture();

    // 4. Mostramos los botones de nuevo
    setState(() => capturando = false);

    if (image != null) {
      // ... guardar y compartir (el mismo código de antes)
      final directory = await getApplicationDocumentsDirectory();
      final imagePath = await File('${directory.path}/cardSanto.png').create();
      await imagePath.writeAsBytes(image);

      final params = ShareParams(
        files: [XFile(imagePath.path)],
        text: widget.eve.descrip,
      );
      await SharePlus.instance.share(params);
    }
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
            await File('${directory.path}/${widget.eve.nombre} card.png')
                .create();
        await imagePath.writeAsBytes(image);

        // B. Cerramos el overlay de carga antes de mostrar el menú de compartir
        if (Navigator.canPop(context)) Navigator.pop(context);

        final params = ShareParams(
          files: [XFile(imagePath.path)],
          text: "*${widget.eve.nombre}*\n\n${widget.eve.descrip}",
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
        TarjetaSantoCompartir(
          santo: widget.eve,
        ),
        pixelRatio: 2.0, // Para que la imagen sea de alta calidad
      );

      if (image != null) {
        final directory = await getApplicationDocumentsDirectory();
        final imagePath =
            await File('${directory.path}/postal_santo.png').create();
        await imagePath.writeAsBytes(image);

        if (Navigator.canPop(context)) Navigator.pop(context);

        // 3. ENVIAR IMAGEN + TEXTO (Descripción)
        await Share.shareXFiles(
          [XFile(imagePath.path)],
          text: "*${widget.eve.nombre}*\n\n${widget.eve.descrip}",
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
                                imageUrl: widget.eve.url ?? "",
                                // imageBuilder es lo que nos permite aplicar el redondeo correctamente
                                imageBuilder: (context, imageProvider) =>
                                    Container(
                                  width: 135,
                                  height: 225,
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
                                widget.eve.nombre,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 24),
                              ),
                            ),

                            const SizedBox(height: 15),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text("Festividad",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18)),
                                SizedBox(
                                  height: 6,
                                ),
                                Row(
                                  //  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.calendar_month_sharp,
                                        color: AppColors.primaryColor,
                                        size: 25),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    Text(
                                        "${widget.eve.dia} de ${meses[widget.eve.mes - 1]}",
                                        style: TextStyle(
                                            fontSize: 18,
                                            color: Colors.grey[800])),
                                  ],
                                )
                              ],
                            ),
                            const SizedBox(height: 15),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Patronazgo",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18)),
                                Text(widget.eve.patronazgo,
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.grey[800],
                                      height: 1.6,
                                    ))
                              ],
                            ),
                            // DESCRIPCIÓN (Con scroll interno opcional)
                            // Nota: Al estar dentro de un ListView con scrollController,
                            // ya es scrollable por defecto.
                            SizedBox(height: 20),

                            if (widget.eve.orden.isNotEmpty)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Orden Religiosa",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18)),
                                  Text(widget.eve.orden,
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.grey[800],
                                        height: 1.6,
                                      ))
                                ],
                              ),
                            SizedBox(height: 20),

                            if (!capturando)
                              Text(
                                widget.eve.descrip,
                                textAlign: TextAlign.justify,
                                style: TextStyle(
                                    fontSize: 18,
                                    height: 1.6,
                                    color: Colors.grey[800]),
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

  Widget widgetParaCompartir() {
    return Container(
      width: 350, // Un ancho fijo ideal para compartir
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Se ajusta al contenido
        children: [
          // IMAGEN DEL SANTO (Puedes usar la misma lógica de antes)

          Center(
            child: CachedNetworkImage(
              imageUrl: widget.eve.url ?? "",
              // imageBuilder es lo que nos permite aplicar el redondeo correctamente
              imageBuilder: (context, imageProvider) => Container(
                width: 135,
                height: 225,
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
                        color: AppColors.primaryColor, size: 45),
                  )),
              errorWidget: (context, url, error) => Container(
                width: 135,
                height: 225,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  image: const DecorationImage(
                    image: AssetImage('assets/sanfrancisco.jpeg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // NOMBRE DEL SANTO
          Text(
            widget.eve.nombre,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 10),
          // UN PIE DE PÁGINA (Para que sepan de qué app viene)
          const Text(
            "Oración del Día",
            style: TextStyle(color: Colors.blueGrey, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
