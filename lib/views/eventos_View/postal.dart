import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/models/santo.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

class TarjetaSantoCompartir extends StatelessWidget {
  final Santos santo; // Tu objeto santo

  TarjetaSantoCompartir({super.key, required this.santo});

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
// 3. ADORNOS POSICIONADOS
            // Esquina Superior Izquierda

            // Esquina Superior Derecha
            /*Positioned(
              top: 15, // Ajusta
              right: 15, // Ajusta
              child: Transform.flip(
                flipX: true,
                child: SvgPicture.asset(
                  'assets/d2.svg',
                  width: 40,
                  colorFilter:
                      ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
                ),
              ),
            ),*/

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
                  Center(
                    child: CachedNetworkImage(
                      imageUrl: santo.url ?? "",
                      imageBuilder: (context, imageProvider) => Container(
                        width: 135,
                        height: 225,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          image: DecorationImage(
                            image: imageProvider,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      placeholder: (context, url) => SizedBox(
                        width: 135,
                        height: 225,
                        child: Center(
                          child: LoadingAnimationWidget.hexagonDots(
                            color: AppColors.primaryColor,
                            size: 45,
                          ),
                        ),
                      ),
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

                  // 2. NOMBRE
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.inactive,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      santo.nombre,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          color: AppColors.blackColor),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // 3. FESTIVIDAD Y CONTENIDO
                  const Text("Festividad",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppColors.blackColor)),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_month_sharp,
                          color: AppColors.primaryColor, size: 25),
                      const SizedBox(width: 10),
                      Text("${santo.dia} de ${meses[santo.mes - 1]}",
                          style: const TextStyle(
                              fontSize: 18, color: AppColors.blackColor)),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // 4. PATRONAZGO Y ORDEN
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Patronazgo",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: AppColors.blackColor)),
                        Text(santo.patronazgo,
                            style: const TextStyle(
                                fontSize: 18,
                                height: 1.4,
                                color: AppColors.blackColor)),
                        if (santo.orden.isNotEmpty) ...[
                          const SizedBox(height: 15),
                          const Text("Orden Religiosa",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: AppColors.blackColor)),
                          Text(santo.orden,
                              style: const TextStyle(
                                  fontSize: 18,
                                  height: 1.4,
                                  color: AppColors.blackColor)),
                        ],
                      ],
                    ),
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

            /* Positioned(
              // Ajusta esta posición para que quede justo sobre el borde
              bottom: 300,
              left: -79,
              //right: 10,
              child: Transform.rotate(
                  angle: math.pi / 2, // Gira 90 grados a la derecha
                  child: SvgPicture.asset(
                    'assets/d1.svg',
                    width: 30,
                    height: 31,
                    colorFilter: ColorFilter.mode(
                        AppColors.primaryColor, BlendMode.srcIn),
                  )),
            ),*/

            Positioned(
              // Ajusta esta posición para que quede justo sobre el borde
              bottom: 195,
              left: 15,
              //right: 10,
              child: SvgPicture.asset(
                'assets/d3.svg',
                width: 50,
                height: 360,
                colorFilter:
                    ColorFilter.mode(AppColors.primaryColor, BlendMode.srcIn),
              ),
            ),
            Positioned(
              // Ajusta esta posición para que quede justo sobre el borde
              bottom: 195,
              right: 15,
              //right: 10,
              child: SvgPicture.asset(
                'assets/d3.svg',
                width: 50,
                height: 360,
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
