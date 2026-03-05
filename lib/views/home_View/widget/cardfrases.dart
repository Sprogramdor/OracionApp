import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:mi_app_oraciones/models/frases.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/utils/transsic.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/readOracion.dart';

class Cardfrases extends StatefulWidget {
  final Frases or;
  const Cardfrases({super.key, required this.or});

  @override
  State<Cardfrases> createState() => _CardfrasesState();
}

class _CardfrasesState extends State<Cardfrases> {
  List<String> fondos = [
    "fc1",
    "fc2",
    "fc3",
    "fc4",
    "fc5",
    "fc6",
    "fc7",
    "fc8",
    "fc9",
    "fc10",
    "fc11",
    "fc12",
    "fc13",
    "fc14",
    "fc15",
    "fc16",
    "fc17",
  ];

  @override
  Widget build(BuildContext context) {
    fondos.shuffle();
    return GestureDetector(
      onTap: () {},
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
            image: DecorationImage(
              colorFilter: ColorFilter.mode(
                const Color.fromARGB(156, 0, 0, 0).withOpacity(
                    0.4), // 0.5 es la opacidad (más alto = más oscuro)
                BlendMode
                    .darken, // 'dstIn' mantiene los colores originales pero aplica la opacidad del filtro
              ),
              image: AssetImage("assets/${fondos[0]}.jpg"),
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color.fromARGB(49, 150, 150, 150),
              width: 2.5,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                // 2. Título con padding interno en lugar de Positioned.fill para evitar el error de Stack
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 40, 15, 12),
                  child: Text(
                    widget.or.contenido,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: widget.or.contenido.length >= 50 ? 17 : 20,
                      fontWeight: FontWeight.w600,
                      color: const Color.fromARGB(255, 255, 255, 255),
                    ),
                  ),
                ),
                // 3. Indicador de hora en la esquina superior derecha

                Positioned(
                  bottom: 10,
                  left: 12,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.or.titulo,
                        style: TextStyle(
                            color: const Color.fromARGB(255, 255, 255, 255),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            fontStyle: FontStyle.italic),
                      ),
                      Text(
                        widget.or.subtitulo,
                        style: TextStyle(
                            color: const Color.fromARGB(255, 255, 255, 255),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            fontStyle: FontStyle.italic),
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
