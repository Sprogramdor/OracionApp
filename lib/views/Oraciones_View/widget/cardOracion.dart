import 'package:flutter/material.dart';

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
            builder: (_) => Readoracion(or: this.orc),
          ),
        ).then((_) {
          print("Imprimiendo el metodo de regreso XD");
        });
      },
      child: Container(
        height: 155,
        margin: const EdgeInsets.all(15),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color.fromARGB(
              255, 255, 255, 255), //const Color(0xFFFFFDEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black26),
        ),
        child: Stack(
          children: [
            // Contenido principal (fila con texto e ícono)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Texto principal
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),
                      Text(
                        limitarTexto(this.titulo, 55),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 35),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                //const Icon(Icons.chevron_right, size: 20),
              ],
            ),
            // Imagen posicionada
            Positioned(
              bottom: 1,
              //top: -10,
              right: 5,
              child: Image.asset(
                'assets/cri2.png',
                width: 45,
                height: 45,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
