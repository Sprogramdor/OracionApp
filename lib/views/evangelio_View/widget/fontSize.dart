import 'package:flutter/material.dart';

class sizeButtomSheet extends StatelessWidget {
  final Function(double) onFontSizeChanged;

  const sizeButtomSheet({super.key, required this.onFontSizeChanged});

  @override
  Widget build(BuildContext context) {
    double nuevoValor = 0;
    return Material(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
        ),
        color: Colors.white,
        child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Cambiar Tamaño de Letra',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        Navigator.pop(context); // Cerrar el BottomSheet
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ListTile(
                  title: const Text("Pequeño"),
                  onTap: () {
                    nuevoValor = 14;
                    onFontSizeChanged(nuevoValor);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text("Normal"),
                  onTap: () {
                    nuevoValor = 18;
                    onFontSizeChanged(nuevoValor);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text("Grande"),
                  onTap: () {
                    nuevoValor = 22;
                    onFontSizeChanged(nuevoValor);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text("Muy grande"),
                  onTap: () {
                    nuevoValor = 26;
                    onFontSizeChanged(nuevoValor);
                    Navigator.pop(context);
                  },
                ),
              ],
            )));
  }
}
