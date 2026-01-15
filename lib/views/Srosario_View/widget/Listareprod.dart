import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/grupomisterio.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
// Asegúrate de importar tus modelos
// import 'package:tu_app/models/misterio_model.dart';

class ListareprodSheet extends StatelessWidget {
  final GrupoMisterio grupo;

  const ListareprodSheet({super.key, required this.grupo});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7, // Casi toda la pantalla
      maxChildSize: 0.95,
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
                SizedBox(
                  height: 50,
                ),
                // Imagen tipo Vitral arriba
                Container(
                    padding: EdgeInsets.all(30),
                    height: 195,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(30),
                        //  bottom: Radius.circular(10)
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          grupo.nombre,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(221, 0, 0, 0),
                          ),
                        ),
                        Text(
                          grupo.dias,
                          style: TextStyle(
                            fontSize: 18,
                            color: const Color.fromARGB(255, 0, 0, 0),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    )),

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

                            const Text(
                              "Contenido:",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            const SizedBox(height: 10),

                            // Lista de los misterios individuales
                            ...grupo.misterios
                                .map((m) => ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: CircleAvatar(
                                        backgroundColor: Colors.blue[50],
                                        child: Text("${m.id}",
                                            style: const TextStyle(
                                                color: AppColors.primaryColor)),
                                      ),
                                      title: Text(m.nombre,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)),
                                      subtitle: Text(m.descripcion),
                                    ))
                                .toList(),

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
            ],
          ),
        );
      },
    );
  }
}
