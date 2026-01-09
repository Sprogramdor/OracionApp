import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/models/eventos.dart';
import 'package:mi_app_oraciones/models/santo.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/eventos_View/Eview.dart';
import 'package:mi_app_oraciones/views/eventos_View/Sview.dart';

class Cardpromesa extends StatelessWidget {
  final String titulo;
  final String contenido;

  Cardpromesa({super.key, required this.titulo, required this.contenido});

  // 👇 Función para limitar texto a ciertos caracteres

  String limitarTexto(String texto, int max) {
    if (texto.length <= max) return texto;
    return '${texto.substring(0, max)} ...';
  }

  void _mostrarTodo(BuildContext context, Santos e) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // OBLIGATORIO para DraggableScrollableSheet
      backgroundColor: Colors.transparent,
      builder: (context) => santosViewSheet(
        eve: e,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Container(
        // height: 135,

        margin: const EdgeInsets.all(4),
        padding: EdgeInsets.all(18),
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color.fromARGB(
              255, 255, 255, 255), //const Color(0xFFFFFDEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              width: 2,
              color: const Color.fromARGB(255, 162, 194, 215),
              style: BorderStyle.solid),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(
              height: 5,
            ),
            Divider(
              color: AppColors.primaryColor,
              height: 3,
            ),

            const SizedBox(
              height: 10,
            ),

            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 5), // Un poco de aire
              child: Text(
                contenido,
                //textAlign: TextAlign.justify,
                style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    // fontWeight: FontWeight.w600,
                    fontSize: 18),
                //  maxLines: 3,
                // overflow: TextOverflow.ellipsis,
              ),
            ),

            // LADO DERECHO: La flecha
          ],
        ),
      ),
    );
  }
}
