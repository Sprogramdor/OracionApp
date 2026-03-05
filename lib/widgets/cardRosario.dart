import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/grupomisterio.dart';
import 'package:mi_app_oraciones/providers/misterioprovider.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/views/Srosario_View/widget/Listareprod.dart';
import 'package:mi_app_oraciones/views/Srosario_View/widget/viewMisteriocontenido.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

class Cardrosario extends StatefulWidget {
  final String titulo;
  final String dias;
  final GrupoMisterio gm;
  // final String imagenUrl; // Puede ser asset o network

  const Cardrosario({
    super.key,
    required this.titulo,
    required this.dias,
    required this.gm,
    //  required this.imagenUrl
  });

  @override
  State<Cardrosario> createState() => _CardrosarioState();
}

class _CardrosarioState extends State<Cardrosario> {
  late MisterioProvider pmv;

  @override
  void initState() {
    super.initState();
    // WidgetsBinding asegura que el build termine antes de ejecutar esto
  }

  @override
  Widget build(BuildContext context) {
    pmv = context.watch<MisterioProvider>();
    final nvp = context.watch<NavigationProvider>();
    final ora = context.watch<OracionProvider>();

    return GestureDetector(
        onTap: () async {
          nvp.changePaso(0);
          nvp.changeStep(0); //nuevo

          nvp.changeIndex(0);
          nvp.changeController(true);
          nvp.changeTitle("Oraciones iniciales");
          print(widget.gm.misterios[0].orden);
          pmv.defmisterioselect = widget.gm;
          //  nvp.changeTitle(m['titulo']);
          ora.conflista(0);

          if (await Vibration.hasVibrator()) {
            Vibration.vibrate(duration: 20, amplitude: 128);
          }
          showModalBottomSheet(
            context: context,
            isScrollControlled: true, // Requerido para DraggableScrollableSheet
            backgroundColor:
                Colors.transparent, // Para ver los bordes redondeados
            builder: (context) => MisterioSheet(grupo: widget.gm),
          );
        },
        child: Container(
          width: 200,
          height: 295, // Ajusta el alto a tu gusto
          margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            image: DecorationImage(
              image: AssetImage(widget.gm
                  .imagenFondo), // Cambia a NetworkImage si vienen de internet
              fit: BoxFit.cover,
              // AQUÍ OSCURECEMOS LA IMAGEN
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.4), // 0.5 es el nivel de oscuridad
                BlendMode.darken,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end, // Texto abajo
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 5),
                Align(
                  alignment: Alignment.bottomLeft, // Días a la derecha
                  child: Text(
                    widget.dias,
                    style: const TextStyle(
                      color: Color.fromARGB(255, 255, 255, 255),
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
