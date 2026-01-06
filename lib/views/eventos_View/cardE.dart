import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/eventos.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/eventos_View/Eview.dart';

class Cardevento extends StatelessWidget {
  final String titulo;
  final Eventos ev;

  const Cardevento({super.key, required this.titulo, required this.ev});

  // 👇 Función para limitar texto a ciertos caracteres

  String limitarTexto(String texto, int max) {
    if (texto.length <= max) return texto;
    return '${texto.substring(0, max)} ...';
  }

  void _mostrarTodo(BuildContext context, Eventos e) {
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      context: context,
      builder: (_) => eventoViewSheet(
        eve: e,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _mostrarTodo(context, ev);
      },
      child: Container(
        // height: 135,
        margin: const EdgeInsets.all(15),
        padding: EdgeInsets.all(18),
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color.fromARGB(
              255, 255, 255, 255), //const Color(0xFFFFFDEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color.fromARGB(255, 220, 228, 233)),
        ),
        child: Row(
          children: [
            // LADO IZQUIERDO: Todo el contenido de texto
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cabecera con Icono y Fecha
                  Row(
                    children: [
                      const Icon(Icons.calendar_month_sharp,
                          color: AppColors.primaryColor, size: 25),
                      const SizedBox(width: 12),
                      Text(
                        ev.dia == 0 ? "Fecha movible" : "${ev.dia} ${ev.mes}",
                        style: const TextStyle(
                            color: AppColors.primaryColor, fontSize: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Título del evento
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5), // Un poco de aire
                    child: Text(
                      limitarTexto(titulo, 55),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 20),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            // LADO DERECHO: La flecha
            const Icon(
              Icons.chevron_right_outlined,
              color: AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}
