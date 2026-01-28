import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/models/articulo.dart';
import 'package:mi_app_oraciones/models/santo.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

class TarjetaExpoCompartir extends StatelessWidget {
  final Articulo santo; // Tu objeto santo

  TarjetaExpoCompartir({super.key, required this.santo});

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
    return ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: IntrinsicHeight(
          child: Stack(children: [
            Container(
              // QUITAMOS height y constraints para que sea dinámico
              padding: const EdgeInsets.symmetric(
                  horizontal: 25, vertical: 20), // Añadimos vertical padding
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: AppColors.primaryColor,
                  width: 8, //10
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                mainAxisSize: MainAxisSize
                    .min, // 👈 IMPORTANTE: Esto hace que la columna ocupe solo lo necesario
                children: [
                  // 1. IMAGEN
                  const SizedBox(height: 5),

                  const SizedBox(height: 20),

                  // 2. NOMBRE
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.inactive,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      santo.titulo,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          color: AppColors.blackColor),
                    ),
                  ),
                  const SizedBox(height: 15),

                  Center(
                    child: Text(santo.subtitulo,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                  ),

                  SizedBox(
                    height: 6,
                  ),

                  // 4. PATRONAZGO Y ORDEN
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: santo.listado.asMap().entries.map((entry) {
                      int idx = entry.key + 1;
                      String texto = entry.value.toString();

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment
                              .start, // Alinea el número arriba
                          children: [
                            // El número con un ancho fijo para que todo lo demás se alinee
                            SizedBox(
                              width: 25,
                              child: Text("$idx. ",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.blackColor)),
                            ),
                            // El texto que ahora sí puede saltar de línea sin pegarse al borde
                            Expanded(
                              child: Text(
                                texto,
                                style: TextStyle(
                                    fontSize: 18, color: AppColors.blackColor),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 30), // Espacio antes del pie de página

                  // 5. PIE DE PÁGINA (Ya no es Positioned, es parte de la lista)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shop_rounded,
                          color: Colors.grey, size: 18),
                      const SizedBox(width: 5),
                      const Text(
                        "Google Play: Paz y Bien",
                        style: TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: Color.fromARGB(255, 59, 59, 59)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              // Ajusta esta posición para que quede justo sobre el borde
              bottom: 170,
              left: 15,
              //right: 10,
              child: SvgPicture.asset(
                'assets/d3.svg',
                width: 50,
                height: 220,
                colorFilter:
                    ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
            ),
            Positioned(
              // Ajusta esta posición para que quede justo sobre el borde
              bottom: 170,
              right: 15,
              //right: 10,
              child: SvgPicture.asset(
                'assets/d3.svg',
                width: 50,
                height: 220,
                colorFilter:
                    ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
            ),
            Positioned(
              top:
                  15, // Ajusta esta posición para que quede justo sobre el borde
              left: 10,
              right: 10,
              child: SvgPicture.asset(
                'assets/d1.svg',
                width: 15,
                height: 13,
                colorFilter:
                    ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
            ),
            Positioned(
              top:
                  15, // Ajusta esta posición para que quede justo sobre el borde
              left: 20, // Ajusta esta posición
              child: SvgPicture.asset(
                'assets/d2.svg', // Asegúrate de tener este archivo
                width: 55,
                height: 66,
                colorFilter:
                    ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
            ),
            Positioned(
                top:
                    15, // Ajusta esta posición para que quede justo sobre el borde
                right: 20, // Ajusta esta posición
                child: Transform.flip(
                  flipX: true, // Esto lo voltea de izquierda a derecha
                  child: SvgPicture.asset(
                    'assets/d2.svg',
                    width: 55,
                    height: 66,
                    colorFilter: ColorFilter.mode(
                        AppColors.primaryColor, BlendMode.srcIn),
                  ),
                )),
            Positioned(
                bottom:
                    15, // Ajusta esta posición para que quede justo sobre el borde
                left: 20, // Ajusta esta posición
                child: Transform.flip(
                  flipY: true, // Esto lo voltea de izquierda a derecha
                  child: SvgPicture.asset(
                    'assets/d2.svg',
                    width: 55,
                    height: 66,
                    colorFilter: ColorFilter.mode(
                        AppColors.primaryColor, BlendMode.srcIn),
                  ),
                )),
            Positioned(
                bottom:
                    15, // Ajusta esta posición para que quede justo sobre el borde
                right: 20, // Ajusta esta posición
                child: Transform.flip(
                  flipX: true,
                  flipY: true, // Esto lo voltea de izquierda a derecha
                  child: SvgPicture.asset(
                    'assets/d2.svg',
                    width: 55,
                    height: 66,
                    colorFilter: ColorFilter.mode(
                        AppColors.primaryColor, BlendMode.srcIn),
                  ),
                )),
          ]),
        ));
  }
}
