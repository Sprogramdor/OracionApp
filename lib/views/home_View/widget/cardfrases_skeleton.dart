import 'package:flutter/material.dart';
import 'package:flutter_skeleton_ui/flutter_skeleton_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:mi_app_oraciones/models/frases.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/utils/transsic.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/readOracion.dart';

class CardfrasesSkeleton extends StatefulWidget {
  const CardfrasesSkeleton({
    super.key,
  });

  @override
  State<CardfrasesSkeleton> createState() => _CardfrasesSkeletonState();
}

class _CardfrasesSkeletonState extends State<CardfrasesSkeleton> {
  List<String> fondos = [
    "fc1",
    "fc2",
    "fc3",
    "fc4",
    "fc5",
    "fc6",
    "fc7",
    "fc8",
  ];

  @override
  Widget build(BuildContext context) {
    fondos.shuffle();
    return SkeletonItem(
      child: Container(
        width: double.infinity,
        constraints:
            const BoxConstraints(minHeight: 180), // Un poco más compacto
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(5),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color.fromARGB(49, 150, 150, 150),
              width: 2.5,
            ),
          ),
          child: Stack(
            children: [
              // 2. Título con padding interno en lugar de Positioned.fill para evitar el error de Stack
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 40, 15, 12),
                child: SkeletonLine(
                  style: SkeletonLineStyle(
                    height: 20,
                    width: 140,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
              // 3. Indicador de hora en la esquina superior derecha

              Positioned(
                  bottom: 10,
                  left: 12,
                  child: SkeletonAvatar(
                    style: SkeletonAvatarStyle(
                      width: 32,
                      height: 32,
                      shape: BoxShape.circle,
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
