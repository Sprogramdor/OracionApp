import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/grupomisterio.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/Srosario_View/readOracionG.dart';
import 'package:mi_app_oraciones/views/Srosario_View/widget/viewReflexion.dart';
import 'package:provider/provider.dart';
// Asegúrate de importar tus modelos
// import 'package:tu_app/models/misterio_model.dart';

class ListareprodSheet extends StatelessWidget {
  final GrupoMisterio grupo;
  final List<Map<String, dynamic>> miEstructura;
  final int step;

  const ListareprodSheet(
      {super.key,
      required this.grupo,
      required this.miEstructura,
      required this.step});

  @override
  Widget build(BuildContext context) {
    final nvp = context.watch<NavigationProvider>();
    final or = context.watch<OracionProvider>();

    return DraggableScrollableSheet(
      initialChildSize: 0.6, // Casi toda la pantalla
      maxChildSize: 0.7,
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
                // Cuerpo con los datos
                Container(
                    padding: EdgeInsets.all(20),
                    height: 50,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 255, 255, 255),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(30),
                        //  bottom: Radius.circular(10)
                      ),
                    ),
                    child: Container(
                      margin: EdgeInsets.only(left: 160, right: 160, top: 3),
                      height: 3,
                      width: 10,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: const BorderRadius.all(
                          Radius.circular(12),
                          //  bottom: Radius.circular(10)
                        ),
                      ),
                    )),
                Expanded(
                  child: ListView(
                    shrinkWrap: true,
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(
                        25, 10, 25, 60), // 👈 Padding superior para compensar
                    children: [
                      //const SizedBox(height: 10),
                      Column(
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
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Contenido:",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 10),

                      // Lista de los misterios individuales
                      ...miEstructura
                          .map((m) => ListTile(
                                onTap: () {
                                  Navigator.of(context).maybePop().then((_) {
                                    // Una vez cerrado, navegamos
                                    // nvp.changeStep(m['uid']);
                                    nvp.changePaso(m['uid']);
                                    nvp.changeStep(m['uid']); //nuevo
                                    nvp.changeTitle(m['titulo']);

                                    or.conflista(m['uid']);
                                    nvp.changeIndex(0);
                                    nvp.changeController(true);
                                    //actualizar oracion actual uwu
                                    if (m['uid'] != 6 && m['uid'] != 0) {
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled:
                                            true, // Requerido para DraggableScrollableSheet
                                        backgroundColor: Colors
                                            .transparent, // Para ver los bordes redondeados
                                        builder: (context) => ReflexionSheet(
                                          miEstructura: miEstructura,
                                          step: nvp.currentStepp == 0
                                              ? 1
                                              : nvp.currentPaso,
                                        ),
                                      );
                                    }
                                  });
                                },
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundColor: m['now']
                                      ? Colors.blue[50]
                                      : const Color.fromARGB(
                                          255, 170, 170, 170),
                                  child: Text("${m['uid']}",
                                      style: TextStyle(
                                          color: m['now']
                                              ? AppColors.primaryColor
                                              : Colors.white)),
                                ),
                                title: Padding(
                                    padding: EdgeInsetsGeometry.only(left: 10),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(m['titulo']!,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w600)),
                                            Text(
                                              m['sub']!.length > 30
                                                  ? '${m['sub']!.substring(0, 30)}...'
                                                  : m['sub']!,
                                              maxLines: 1,
                                              style: TextStyle(
                                                  overflow:
                                                      TextOverflow.ellipsis),
                                            )
                                          ],
                                        ),
                                        Icon(Icons.arrow_right)
                                      ],
                                    )),
                              ))
                          .toList(),
                    ],
                  ),
                ),
              ]),

              // 2. Botón de Cerrar (X) arriba a la derecha
              Positioned(
                top: 15,
                right: 26,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: const Color.fromARGB(255, 123, 120, 120)
                        .withOpacity(0.4),
                    child: const Icon(
                      Icons.close,
                      color: Color.fromARGB(255, 88, 86, 86),
                      size: 20,
                    ),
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
