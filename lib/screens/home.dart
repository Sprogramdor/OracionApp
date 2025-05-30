import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int opcionSeleccionada = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Contenido principal
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 30),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 25.5),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre de oración',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color:
                          AppColors.primaryColor, // Aquí el color que quieras
                      width: 2.0,
                    ),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    // terminoBusqueda = value;
                  });
                },
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 25.5),
              child: Row(
                children: [
                  ChoiceChip(
                    showCheckmark:
                        false, // <-- aquí le dices que no muestre el check
                    avatar: null,
                    selectedColor: Color.fromARGB(255, 187, 113, 17),
                    backgroundColor: Colors.white,
                    label: Text(
                      "Todas las Oraciones",
                      style: TextStyle(
                        color: opcionSeleccionada == 0
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                    selected: opcionSeleccionada == 0,
                    onSelected: (bool selected) {
                      setState(() {
                        opcionSeleccionada = 0;
                      });
                    },
                  ),
                  SizedBox(width: 5),
                  ChoiceChip(
                    showCheckmark:
                        false, // <-- aquí le dices que no muestre el check
                    selectedColor: Color.fromARGB(255, 187, 113, 17),
                    backgroundColor: Colors.white,
                    label: Text(
                      "Oraciones Guardadas",
                      style: TextStyle(
                        color: opcionSeleccionada == 1
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                    selected: opcionSeleccionada == 1,
                    onSelected: (bool selected) {
                      setState(() {
                        opcionSeleccionada = 1;
                      });
                    },
                  ),
                ],
              ),
            ),
            // Aquí podrías colocar la lista de oraciones filtradas
            /*Expanded(
                child: ListView.builder(
                  itemCount: oracionesFiltradas.length,
                  itemBuilder: (context, index) {
                    final oracion = oracionesFiltradas[index];
                    return ListTile(
                      title: Text(oracion.titulo),
                      subtitle: Text(oracion.url),
                    );
                  },
                ),
              )*/
          ],
        ),

        // Botón flotante
        Positioned(
          bottom: 20,
          right: 20,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  const Color.fromARGB(255, 209, 133, 18), // color de fondo
              elevation: 6, // sombra
              padding:
                  EdgeInsets.symmetric(horizontal: 20, vertical: 14), // tamaño
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15), // bordes redondos
              ),
            ),
            onPressed: () {
              // acción del botón
              Navigator.pushNamed(context, '/Noracion');
            },
            child: Row(
              children: [
                Icon(Icons.add, color: Colors.white),
                SizedBox(width: 8),
                Text("Nueva oración", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
