import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/grupomisterio.dart';
import 'package:mi_app_oraciones/models/misterio.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/providers/misterioprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/Srosario_View/readOracionG.dart';
import 'package:provider/provider.dart';

class ReflexionSheet extends StatelessWidget {
  // final dynamic grupo; // Cambia 'dynamic' por tu modelo GrupoMisterio
  final int step;
  final List<Map<String, dynamic>> miEstructura;

  ReflexionSheet({super.key, required this.step, required this.miEstructura});

  late String titulo;
  late String det;
  late Misterio misterio;

  late GrupoMisterio grupo;

  void _exet() {
    for (var m in miEstructura) {
      // Convertimos el uid a int (si es String) para comparar
      int currentUid = m["uid"];

      // Si el UID es menor o igual al step actual, lo marcamos como activo
      if (currentUid == step) {
        titulo = m["titulo"];
        det = m["sub"];
        for (var n in grupo.misterios) {
          if (n.id == currentUid) {
            misterio = n;
            break;
          } else {
            misterio = Misterio(
                id: 6,
                nombre: "",
                descripcion: "",
                imagen: "",
                orden: "",
                reflexion: "---");
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<MisterioProvider>();
    grupo = provider.misterioDeHoy!;
    _exet();

    return DraggableScrollableSheet(
      initialChildSize: 0.7, // Casi toda la pantalla
      maxChildSize: 0.8,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Stack(
            children: [
              // 1. Contenido Scrolleable

              Column(children: [
                // Imagen tipo Vitral arriba
                Container(
                  height: 280,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(30),
                      //  bottom: Radius.circular(10)
                    ),
                    image: DecorationImage(
                      image: AssetImage(grupo.imagenFondo),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.6),
                        BlendMode.darken,
                      ),
                    ),
                  ),
                ),

                // Cuerpo con los datos
                Expanded(
                  child: Transform.translate(
                      offset: const Offset(
                          0, -30), // 👈 Sube el contenido 30 pixeles
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                              top: Radius.circular(
                                  30)), // 👈 La curva que buscas
                        ),
                        child: ListView(
                          shrinkWrap: true,
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(25, 30, 25,
                              60), // 👈 Padding superior para compensar
                          children: [
                            //const SizedBox(height: 10),
                            Text(
                              misterio.descripcion,
                              textAlign: TextAlign.justify,
                              style: const TextStyle(
                                  fontSize: 18, color: AppColors.blackColor),
                            ),
                            const SizedBox(height: 18),

                            const Text(
                              "Reflexion:",
                              style: TextStyle(
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              misterio.reflexion,
                              textAlign: TextAlign.justify,
                              style: TextStyle(
                                  height: 1.5,
                                  fontSize: 18,
                                  color: AppColors.blackColor),
                            ),

                            const SizedBox(
                                height:
                                    25), // Espacio para que el botón no tape el final
                          ],
                        ),
                      )),
                ),
              ]),

              // 2. Botón de Cerrar (X) arriba a la derecha
              Positioned(
                top: 15,
                right: 15,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: CircleAvatar(
                    backgroundColor: const Color.fromARGB(255, 123, 120, 120)
                        .withOpacity(0.4),
                    child: const Icon(Icons.close, color: Colors.white),
                  ),
                ),
              ),

              // 3. Botón de "Comenzar" fijo abajo
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 5,
                  ),
                  onPressed: () {
                    // Cerramos el modal y esperamos a que desaparezca
                    Navigator.of(context).maybePop().then((_) {
                      // Una vez cerrado, navegamos
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ReadoracionG(
                            step: misterio.id,
                          ),
                        ),
                      );
                    });
                    /* Navigator.pop(context);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReadoracionG(or: or),
                        ));*/
                  },
                  child: const Text(
                    "Comenzar Misterio",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              Positioned(
                  left: 20,
                  top: 160,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(221, 255, 255, 255),
                        ),
                      ),
                      Text(
                        det,
                        style: TextStyle(
                          fontSize: 18,
                          color: const Color.fromARGB(255, 255, 255, 255),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  )),
            ],
          ),
        );
      },
    );
  }
}
