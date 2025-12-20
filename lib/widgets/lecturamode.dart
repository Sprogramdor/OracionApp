import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/lecturamodeprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'package:provider/provider.dart';

class lecturaButtomSheet extends StatefulWidget {
  //final Function(double) onFontSizeChanged;
  final String nameColor;

  const lecturaButtomSheet({
    super.key,
    required this.nameColor,
  });

  @override
  State<lecturaButtomSheet> createState() => _lecturaButtomSheetState();
}

class _lecturaButtomSheetState extends State<lecturaButtomSheet> {
  // late double selectF;
  final pref = PreferencesViewModel();
  @override
  void initState() {
    super.initState();
  }

  void addSelect(int v, String n) {
    pref.guardarPreferencia(n, v);
  }

  @override
  Widget build(BuildContext context) {
    final fuente = context.watch<LecturaProvider>();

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
                      'Color de página',
                      style: TextStyle(
                        fontSize: 19,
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
                  leading: fuente.fontSize == 1
                      ? const Icon(Icons.check, color: AppColors.primaryColor)
                      : null,
                  title: Text(
                    "Modo Lectura",
                    style: TextStyle(
                        fontWeight:
                            fuente.fontSize == 1 ? FontWeight.bold : null),
                  ),
                  selected: fuente.fontSize == 1,
                  onTap: () {
                    fuente.cambiarColor(1);
                    addSelect(1, widget.nameColor);
                    Navigator.pop(context);
                  },
                  selectedColor: AppColors.primaryColor,
                ),
                ListTile(
                  title: Text("Modo Claro",
                      style: TextStyle(
                          fontWeight:
                              fuente.fontSize == 2 ? FontWeight.bold : null)),

                  onTap: () {
                    fuente.cambiarColor(2);
                    addSelect(fuente.fontSize, widget.nameColor);
                    Navigator.pop(context);
                  },
                  selected: fuente.fontSize == 2,
                  selectedColor: AppColors.primaryColor,
                  leading: fuente.fontSize == 2
                      ? const Icon(Icons.check, color: AppColors.primaryColor)
                      : null,
                  //selectedTileColor: Colors.blueAccent,
                ),
                ListTile(
                  title: Text("Modo Oscuro",
                      style: TextStyle(
                          fontWeight:
                              fuente.fontSize == 3 ? FontWeight.bold : null)),
                  onTap: () {
                    fuente.cambiarColor(3);
                    addSelect(fuente.fontSize, widget.nameColor);
                    Navigator.pop(context);
                  },
                  selectedColor: AppColors.primaryColor,
                  selected: fuente.fontSize == 3,
                  leading: fuente.fontSize == 3
                      ? const Icon(Icons.check, color: AppColors.primaryColor)
                      : null,
                ),
              ],
            )));
  }
}
