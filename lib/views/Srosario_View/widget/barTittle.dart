import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/providers/lecturamodeprovider.dart';
import 'package:mi_app_oraciones/providers/misterioprovider.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/Srosario_View/widget/Listareprod.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

class Bartittle extends StatefulWidget {
  final BuildContext context;
  final String tituloPrincipal;
  final String subtitulo;
  final List<Map<String, dynamic>> miEstructura;
  final int step;

  const Bartittle(
      {super.key,
      required this.context,
      required this.tituloPrincipal,
      required this.subtitulo,
      required this.miEstructura,
      required this.step});

  @override
  State<Bartittle> createState() => _BartittleState();
}

class _BartittleState extends State<Bartittle> {
  void _pintar() {
    setState(() {
      // Importante para que la UI se entere del cambio
      for (var m in widget.miEstructura) {
        // Convertimos el uid a int (si es String) para comparar
        int currentUid = int.parse(m["uid"].toString());

        // Si el UID es menor o igual al step actual, lo marcamos como activo
        if (currentUid <= widget.step) {
          m["now"] = true;
        } else {
          // Esto es vital: si retrocedes, los que quedan adelante se deben "despintar"
          m["now"] = false;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final grosario = context.watch<MisterioProvider>();
    final colorRead = context.watch<LecturaProvider>();
    final nvp = context.watch<NavigationProvider>();

    return GestureDetector(
        onTap: () async {
          if (await Vibration.hasVibrator()) {
            Vibration.vibrate(duration: 20, amplitude: 128);
          }
          _pintar();
          showModalBottomSheet(
            context: context,
            isScrollControlled: true, // Requerido para DraggableScrollableSheet
            backgroundColor:
                Colors.transparent, // Para ver los bordes redondeados
            builder: (context) => ListareprodSheet(
              grupo: grosario.misterioNow,
              miEstructura: widget.miEstructura,
              step: widget.step,
            ),
          );
        },
        child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withOpacity(0.08), // Sombra muy suave
                          blurRadius: 10, // Qué tan difuminada es
                          offset: const Offset(
                              0, 0), // EL TRUCO: -5 hace que la sombra suba
                        )
                      ],
                      color: colorRead.tittlecolor,
                      border: const Border(
                          top:
                              BorderSide(color: Color.fromARGB(23, 15, 15, 15)),
                          bottom: BorderSide(
                              color: Color.fromARGB(23, 15, 15, 15))),
                    ),
                    child: Container(
                      padding: EdgeInsets.only(bottom: 5, left: 10, right: 10),
                      height: 45,
                      width: double
                          .infinity, // 👈 Esto obliga a ocupar todo el ancho disponible
                      /*  margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5),*/ // Espacio opcional fuera de la barra
                      // Espacio interno
                      // Eliminamos el height fijo para que crezca si el texto es muy largo

                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: 15,
                          ),
                          /*Padding(
                            padding: EdgeInsets.only(top: 5, right: 5),
                            child: Icon(
                              size: 20,
                              Icons.more_horiz,
                              color: colorRead.fontcolort,
                            ),
                          ),*/
                          Expanded(
                            child: Text(
                              nvp.titulo,
                              maxLines: 1,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                overflow: TextOverflow.ellipsis,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: colorRead.fontcolort,
                              ),
                            ),
                          ),

                          // Botón de opciones

                          Padding(
                            padding: EdgeInsets.only(top: 5, right: 5),
                            child: Icon(
                              size: 35,
                              Icons.arrow_drop_up,
                              color: colorRead.fontcolort,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ))));
  }
}
