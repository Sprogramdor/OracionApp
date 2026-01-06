import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/utils/transsic.dart';

import '../../../models/oracion.dart';
import '../readOracion.dart';

class Cardoracion extends StatelessWidget {
  final String titulo;

  final Oracion orc;

  const Cardoracion({super.key, required this.titulo, required this.orc});

  // 👇 Función para limitar texto a ciertos caracteres

  String limitarTexto(String texto, int max) {
    if (texto.length <= max) return texto;
    return '${texto.substring(0, max)}...';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();

          /*  Navigator.push(
          context,
          MaterialPageRoute(
            
            builder: (_) => Readoracion(or: orc),
          ),
        ).then((_) {
          print("Imprimiendo el metodo de regreso XD");
        });*/

          Navigator.push(
            context,
            AnimRoute.fade(page: Readoracion(or: orc)),
          );
        },
        child: /* Container(
        // height: 130,
        constraints: BoxConstraints(minHeight: 130),
        margin: const EdgeInsets.all(15),
        width: double.infinity,
        padding: EdgeInsets.symmetric(
            // vertical: 20,
            // horizontal: 15,
            ),
        //  padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color.fromARGB(
              255, 255, 255, 255), //const Color(0xFFFFFDEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color.fromARGB(255, 220, 228, 233)),
        ),
        child: Stack(
          children: [
            // Contenido principal (fila con texto e ícono)
            Positioned(
                //bottom: 3,
                top: 15,
                // right: 10,
                left: -16,
                child: Image.asset(
                  color:
                      const Color.fromARGB(3, 255, 255, 255).withOpacity(0.1),
                  colorBlendMode: BlendMode.dstATop,
                  'assets/d2.png',
                  width: 120,
                  height: 120,
                  fit: BoxFit.contain,
                )),

            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Texto principal
                // const SizedBox(width: 77),
                /*  Container(
                  margin: const EdgeInsets.all(10),
                  child: Image.asset(
                    'assets/d1.png',
                    width: 55,
                    height: 55,
                    fit: BoxFit.contain,
                  ),
                ),*/

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsetsGeometry.only(
                            top: 28, left: 20, right: 20, bottom: 20),
                        child:
                            // const SizedBox(height: 36),
                            Text(
                          limitarTexto(titulo, 110),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // const Spacer()
                    ],
                  ),
                ),
                // const SizedBox(width: 12),
                //const Icon(Icons.chevron_right, size: 20),
              ],
            ),
            /*  Positioned(
                bottom: 5,
                top: 8,
                // right: 5,
                left: 4,
                child: Image.asset(
                  'assets/d1.png',
                  width: 55,
                  height: 55,
                  fit: BoxFit.contain,
                )),*/

            // Imagen posicionada
            if (!orc.load)
              const Positioned(
                // bottom: 93,
                top: 95,
                right: 10,
                //left: 2,
                child: Icon(
                  // Icons.account_circle_outlined,
                  Icons.star_border_purple500_rounded,
                  color: AppColors.inactivedColor,
                ),
              ),
          ],
        ),
      ),*/
            Container(
          margin: const EdgeInsets.all(15),
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 130),
          decoration: BoxDecoration(
            color: Colors.white, // Fondo exterior
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          // 1. Este padding crea el espacio entre el borde blanco y el borde azul
          padding: const EdgeInsets.all(10),
          child: Container(
            // 2. Este es el contenedor que lleva el borde azul "interno"
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: const Color.fromARGB(53, 109, 177, 223), // Tu azul
                width: 3, // Grosor del borde interno
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  // Imagen de fondo (d2.png)
                  Positioned(
                    top: 15,
                    left: -16,
                    child: Image.asset(
                      'assets/d2.png',
                      color: Colors.white.withOpacity(0.1),
                      colorBlendMode: BlendMode.dstATop,
                      width: 120,
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                  ),

                  // Contenido principal
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 20, horizontal: 15),
                          child: Text(
                            limitarTexto(titulo, 110),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 17,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Ícono de estrella
                  if (!orc.load)
                    const Positioned(
                      bottom: 10,
                      right: 10,
                      child: Icon(
                        Icons.star_border_purple500_rounded,
                        color: AppColors.inactivedColor,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ));
  }
}
