import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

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

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => Readoracion(or: orc),
          ),
        ).then((_) {
          print("Imprimiendo el metodo de regreso XD");
        });
      },
      child: Container(
        height: 150,
        margin: const EdgeInsets.all(15),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color.fromARGB(
              255, 255, 255, 255), //const Color(0xFFFFFDEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color.fromARGB(255, 220, 228, 233)),
        ),
        child: Stack(
          children: [
            // Contenido principal (fila con texto e ícono)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Texto principal
                const SizedBox(width: 77),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 36),
                      Text(
                        limitarTexto(titulo, 55),
                        style: const TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 18,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer()
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                //const Icon(Icons.chevron_right, size: 20),
              ],
            ),
            Positioned(
                bottom: 5,
                top: 8,
                // right: 5,
                left: 4,
                child: Image.asset(
                  'assets/d1.png',
                  width: 55,
                  height: 55,
                  fit: BoxFit.contain,
                )),

            // Imagen posicionada
            if (!orc.load)
              const Positioned(
                // bottom: 93,
                top: 95,
                right: 3,
                //left: 2,
                child: Icon(
                  // Icons.account_circle_outlined,
                  Icons.star_border_purple500_rounded,
                  color: AppColors.inactivedColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
