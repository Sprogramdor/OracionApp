import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/utils/transsic.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/readOracion.dart';

class Cardosugerida extends StatefulWidget {
  final Oracion or;
  const Cardosugerida({super.key, required this.or});

  @override
  State<Cardosugerida> createState() => _CardosugeridaState();
}

class _CardosugeridaState extends State<Cardosugerida> {
  @override
  Widget build(BuildContext context) {
    final horario = widget.or.horario.split(":");
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          AnimRoute.fade(page: Readoracion(or: widget.or)),
        );
      },
      child: Container(
        width: double.infinity,
        constraints:
            const BoxConstraints(minHeight: 120), // Un poco más compacto
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color.fromARGB(93, 91, 174, 229),
              width: 2.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                Positioned(
                  top: 10,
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
                // 2. Título con padding interno en lugar de Positioned.fill para evitar el error de Stack
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 35, 15, 12),
                  child: Text(
                    widget.or.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
                // 3. Indicador de hora en la esquina superior derecha
                Positioned(
                  top: 10,
                  right: 12,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.alarm,
                        size: 16,
                        color: AppColors.inactivedColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        horario[0] + "h" + horario[1],
                        style: TextStyle(
                          color: AppColors.inactivedColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
