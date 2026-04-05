import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:mi_app_oraciones/models/grupomisterio.dart';
import 'package:mi_app_oraciones/models/misterio.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/misterioprovider.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'package:mi_app_oraciones/views/Srosario_View/readOracionG.dart';
import 'package:provider/provider.dart';

class OracionSugeridaView extends StatefulWidget {
  // final dynamic grupo; // Cambia 'dynamic' por tu modelo GrupoMisterio

  final Oracion ors;
  final bool bandera;

  OracionSugeridaView({super.key, required this.ors, required this.bandera});

  @override
  State<OracionSugeridaView> createState() => _OracionSugeridaViewState();
}

class _OracionSugeridaViewState extends State<OracionSugeridaView> {
  late String titulo;

  late String det;
  bool v = false;
  @override
  Widget build(BuildContext context) {
    final nvp = context.read<NavigationProvider>();
    final prefs = PreferencesViewModel();
    titulo = widget.ors.titulo;
    det = "";

    return Container(
      // Evita que el modal sea más alto que el 80% de la pantalla
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize:
            MainAxisSize.min, // Esto hace que el modal abrace el contenido
        children: [
          // 1. El "handle" (la rayita gris superior)
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 20),
              height: 4,
              width: 50,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          // 2. Contenido flexible que puede scrollear
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Recomendación",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    widget.ors.recomendacion,
                    textAlign: TextAlign.justify,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 20),

                  // El Checkbox
                  Visibility(
                      visible: widget.bandera,
                      child: CheckboxListTile(
                        activeColor: AppColors.primaryColor,
                        title: const Text(
                            "No mostrar Recomendaciones"), // El texto va aquí
                        subtitle: v
                            ? Padding(
                                padding: EdgeInsetsGeometry.only(top: 6),
                                child: RichText(
                                  // textAlign: TextAlign.start,
                                  text: TextSpan(
                                    style: TextStyle(
                                      color: const Color.fromARGB(
                                          255, 119, 119, 119),
                                      fontSize: 15,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: "Para mostrarla otra vez: ",
                                      ),
                                      TextSpan(
                                        text:
                                            "Ajustes > Rosario > Ver Recomendaciones",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                                ))
                            : null, // Opcional
                        value: v, // Tu variable booleana
                        onChanged: (bool? newValue) {
                          setState(() {
                            v = newValue ?? false; // Actualizas el estado
                          });
                        },
                        controlAffinity: ListTileControlAffinity
                            .leading, // Para poner el checkbox a la izquierda
                      )),

                  //

                  const SizedBox(
                      height: 20), // Espacio final para que el botón no tape
                ],
              ),
            ),
          ),

          // 3. Botón de "Aceptar" fijo al fondo
          Padding(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    AppColors.primaryColor, // Cambia por AppColors.primaryColor
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: () {
                if (widget.bandera) {
                  prefs.guardarPreferencia("recomendacionV", v);
                  nvp.changeVa(v);
                  print("Guarde preference desde modal if  > $v");
                }
                print("Valor deel preference Recomendacion > $v");
                Navigator.pop(context);
              },
              child: const Text("Aceptar",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
