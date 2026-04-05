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
    return Container(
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
                left: -21,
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
    );
  }
}
