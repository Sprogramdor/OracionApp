import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:mi_app_oraciones/models/eventos.dart';
import 'package:mi_app_oraciones/models/santo.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/eventos_View/Eview.dart';
import 'package:mi_app_oraciones/views/eventos_View/Sview.dart';

class CardSanto extends StatelessWidget {
  final String titulo;
  final Santos ev;

  CardSanto({super.key, required this.titulo, required this.ev});

  // 👇 Función para limitar texto a ciertos caracteres

  String limitarTexto(String texto, int max) {
    if (texto.length <= max) return texto;
    return '${texto.substring(0, max)} ...';
  }

  void _mostrarTodo(BuildContext context, Santos e) {
    /*  showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      context: context,
      builder: (_) => santosViewSheet(
        eve: e,
      ),
    );*/

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // OBLIGATORIO para DraggableScrollableSheet
      backgroundColor: Colors.transparent,
      builder: (context) => santosViewSheet(
        eve: e,
      ),
    );
  }

  final List<String> meses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre'
  ];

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
        child: Column(
          children: [
            // LADO IZQUIERDO: Todo el contenido de texto
            /* Row(
              children: [
                const Icon(Icons.calendar_month_sharp,
                    color: AppColors.primaryColor, size: 25),
                const SizedBox(width: 12),
                Text(
                  "${ev.dia}  ${meses[ev.mes - 1]}",
                  style: const TextStyle(
                      color: AppColors.primaryColor, fontSize: 18),
                ),
              ],
            ),*/
            const SizedBox(
              height: 10,
            ),
            Row(
              children: [
                /* Container(
                  width: 70, // Tamaño más grande
                  height: 70,
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle, // Lo hace círculo automáticamente
                    image: DecorationImage(
                      image: AssetImage('assets/sanfrancisco.jpeg'),
                      fit: BoxFit.cover, // Recorta la imagen para que encaje
                      // El segundo valor controla vertical: -1.0 es arriba de todo, 1.0 es abajo.
                      alignment: const Alignment(0.10,
                          -0.9), // Prueba con -0.5 o -0.8 para subir la imagen y ver la cara
                    ),
                    border: Border.all(
                        color: Colors.white,
                        width: 2), // Un borde blanco queda muy bien
                    boxShadow: [],
                  ),
                ),*/

                Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      /* border: Border.all(
                          width: 2,
                          style: BorderStyle.solid,
                          color: AppColors.inactivedColor),*/
                      color: const Color.fromARGB(255, 251, 251, 251)),
                  margin: const EdgeInsets.all(10),
                  child: CachedNetworkImage(
                    imageUrl: ev.url ?? "",
                    // imageBuilder es lo que nos permite aplicar el redondeo correctamente
                    imageBuilder: (context, imageProvider) => Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        image: DecorationImage(
                          image: imageProvider,
                          fit: BoxFit
                              .cover, // Importante: Cover asegura que la imagen llegue a las esquinas redondeadas
                        ),
                      ),
                    ),
                    placeholder: (context, url) => Container(
                        width: 40,
                        height: 40,
                        child: Center(
                          child: LoadingAnimationWidget.hexagonDots(
                              color: AppColors.primaryColor, size: 45),
                        )),
                    errorWidget: (context, url, error) => Container(
                      width: 45,
                      height: 50,
                      decoration: BoxDecoration(
                        // borderRadius: BorderRadius.circular(5),
                        image: const DecorationImage(
                          image: AssetImage('assets/user4.png'),
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //8  const SizedBox(height: 10),
                      // Título del evento
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5), // Un poco de aire
                        child: Text(
                          ev.nombre,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 20),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    const Icon(
                      Icons.chevron_right_outlined,
                      color: AppColors.primaryColor,
                    ),
                  ],
                )
              ],
            ),

            // LADO DERECHO: La flecha
          ],
        ),
      ),
    );
  }
}
