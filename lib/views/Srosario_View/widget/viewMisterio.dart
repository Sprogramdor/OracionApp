import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/grupomisterio.dart';
// Asegúrate de importar tus modelos
// import 'package:tu_app/models/misterio_model.dart';

class DetalleMisterioSheet extends StatelessWidget {
  final GrupoMisterio grupo;

  const DetalleMisterioSheet({super.key, required this.grupo});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6, // Altura inicial (60% de la pantalla)
      minChildSize: 0.4, // Altura mínima
      maxChildSize: 0.95, // Altura máxima al deslizar todo
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            // Filtro oscuro sobre la imagen de fondo
            /*9  image: DecorationImage(
              image: AssetImage('assets/r22.png'),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.7), // Oscurecemos la imagen
                BlendMode.darken,
              ),
            ),*/
          ),
          child: Column(
            children: [
              // Pequeña barra superior para indicar que se puede arrastrar
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),

              // Título del grupo (Gozosos, etc)
              Text(
                grupo.nombre,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                grupo.dias,
                style: const TextStyle(color: Colors.black, fontSize: 16),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                child: Divider(color: Colors.white24),
              ),

              // Lista de los 5 misterios
              Expanded(
                child: ListView.builder(
                  controller: scrollController, // MUY IMPORTANTE
                  itemCount: grupo.misterios.length,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  itemBuilder: (context, index) {
                    final m = grupo.misterios[index];
                    return Card(
                      color: Colors.white.withOpacity(0.1), // Card translúcida
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: BorderSide(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.white24,
                          child: Text(
                            "${m.id}",
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          m.nombre,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          m.descripcion,
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 13),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
