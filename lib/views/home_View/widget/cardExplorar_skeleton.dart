import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/articulo.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/home_View/widget/Explorarview.dart';

import 'package:flutter/material.dart';
import 'package:flutter_skeleton_ui/flutter_skeleton_ui.dart';

class ArticuloSkeleton extends StatelessWidget {
  const ArticuloSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SkeletonItem(
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFFE0E0E0), // Simula el color inactive
            width: 2,
          ),
        ),
        height: 190,
        width: 200,
        child: Stack(
          children: [
            // 1. Simulación de la imagen de fondo (book0.png)
            Positioned.fill(
              child: Opacity(
                opacity: 0.1, // Más suave para el esqueleto
                child: SkeletonAvatar(
                  style: SkeletonAvatarStyle(
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            // 2. Simulación del Texto (titulo)
            Positioned.fill(
              child: Container(
                margin: const EdgeInsets.all(15),
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(
                      style: SkeletonLineStyle(
                        height: 20,
                        width: 140,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SkeletonLine(
                      style: SkeletonLineStyle(
                        height: 20,
                        width: 100,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // 3. Simulación del Icono inferior
            Positioned(
              bottom: 5,
              right: 5, // Ajustado para que no se corte
              child: SkeletonAvatar(
                style: SkeletonAvatarStyle(
                  width: 32,
                  height: 32,
                  shape: BoxShape.circle,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
