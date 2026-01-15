import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

import '../../../models/oracion.dart';

class Cardvacios extends StatelessWidget {
  const Cardvacios({
    super.key,
  });

  // 👇 Función para limitar texto a ciertos caracteres

  String limitarTexto(String texto, int max) {
    if (texto.length <= max) return texto;
    return '${texto.substring(0, max)}...';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        height: 150,
        margin: const EdgeInsets.all(15),
        width: double.infinity,
        padding:
            const EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 10),
        decoration: BoxDecoration(
          color: const Color.fromARGB(
              255, 255, 255, 255), //const Color(0xFFFFFDEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color.fromARGB(255, 220, 228, 233)),
        ),
        child: Stack(
          children: [
            // Contenido principal (fila con texto e ícono)
            Positioned.fill(
              child: SvgPicture.asset(
                'assets/wf.svg',
                fit: BoxFit.fitWidth,
                alignment:
                    Alignment.topCenter, // 👈 Muestra la parte superior del SVG
                // alignment: const Alignment(0.0, -0.5), // Ajuste fino manual (x, y)
                // Esta es la clave:
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(
                      0.3), // 0.5 es la opacidad (más alto = más oscuro)
                  BlendMode
                      .dstIn, // 'dstIn' mantiene los colores originales pero aplica la opacidad del filtro
                ),
              ),
            ),
            Positioned(
                // bottom: 55,
                //top: 12,85
                // right: 10,
                // left: -10,
                top: -9,
                right: -26,
                child: Image.asset(
                  color:
                      const Color.fromARGB(3, 255, 255, 255).withOpacity(0.2),
                  colorBlendMode: BlendMode.dstATop,
                  'assets/sun.png',
                  width: 160,
                  height: 160,
                  fit: BoxFit.contain,
                )),

            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Texto principal
                // const SizedBox(width: 77),
                /*Container(
                  margin: const EdgeInsets.all(10),
                  child: Image.asset(
                    'assets/sun.png',
                    width: 55,
                    height: 55,
                    fit: BoxFit.contain,
                  ),
                ),9*/

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 25,
                      ),
                      Padding(
                          padding: EdgeInsetsGeometry.all(10),
                          child: Column(
                            children: [
                              Text(
                                "Hoy no hay un santo asignado.",
                                style: const TextStyle(
                                  // fontStyle: FontStyle.italic,
                                  //
                                  fontWeight: FontWeight.w500,
                                  fontSize: 19,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                "¡Pero es un gran día para que tú seas luz para los demás!",
                                style: const TextStyle(
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w500,
                                  //  fontWeight: FontWeight.w100,
                                  fontSize: 19,
                                ),
                              ),
                            ],
                          )
                          // const SizedBox(height: 36),

                          ),
                      // const Spacer()
                    ],
                  ),
                ),
                // const SizedBox(width: 12),
                //const Icon(Icons.chevron_right, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
