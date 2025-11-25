import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'package:provider/provider.dart';

class sizeButtomSheet extends StatefulWidget {
  //final Function(double) onFontSizeChanged;
  final String nameFontSize;

  sizeButtomSheet({
    super.key,
    required this.nameFontSize,
  });

  @override
  State<sizeButtomSheet> createState() => _sizeButtomSheetState();
}

class _sizeButtomSheetState extends State<sizeButtomSheet> {
  // late double selectF;
  final pref = PreferencesViewModel();
  @override
  void initState() {
    super.initState();
  }

  void addSelect(double v, String n) {
    pref.guardarPreferencia(n, v);
    // Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final fuente = context.watch<FuenteProvider>();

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
                  leading: fuente.fontSize == 12
                      ? const Icon(Icons.check, color: AppColors.primaryColor)
                      : null,
                  title: Text(
                    "Pequeño",
                    style: TextStyle(
                        fontWeight:
                            fuente.fontSize == 12 ? FontWeight.bold : null),
                  ),
                  selected: fuente.fontSize == 12,
                  onTap: () {
                    fuente.cambiarFuente(12);
                    addSelect(fuente.fontSize, widget.nameFontSize);
                    Navigator.pop(context);
                  },
                  selectedColor: AppColors.primaryColor,
                ),
                ListTile(
                  title: Text("Normal",
                      style: TextStyle(
                          fontWeight:
                              fuente.fontSize == 16 ? FontWeight.bold : null)),

                  onTap: () {
                    fuente.cambiarFuente(16);
                    addSelect(fuente.fontSize, widget.nameFontSize);
                    Navigator.pop(context);
                  },
                  selected: fuente.fontSize == 16,
                  selectedColor: AppColors.primaryColor,
                  leading: fuente.fontSize == 16
                      ? const Icon(Icons.check, color: AppColors.primaryColor)
                      : null,
                  //selectedTileColor: Colors.blueAccent,
                ),
                ListTile(
                  title: Text("Grande",
                      style: TextStyle(
                          fontWeight:
                              fuente.fontSize == 22 ? FontWeight.bold : null)),
                  onTap: () {
                    fuente.cambiarFuente(22);
                    addSelect(fuente.fontSize, widget.nameFontSize);
                    Navigator.pop(context);
                  },
                  selectedColor: AppColors.primaryColor,
                  selected: fuente.fontSize == 22,
                  leading: fuente.fontSize == 22
                      ? const Icon(Icons.check, color: AppColors.primaryColor)
                      : null,
                ),
                ListTile(
                  title: Text("Muy grande",
                      style: TextStyle(
                          fontWeight:
                              fuente.fontSize == 26 ? FontWeight.bold : null)),
                  onTap: () {
                    fuente.cambiarFuente(26);
                    addSelect(fuente.fontSize, widget.nameFontSize);
                    Navigator.pop(context);
                  },
                  selected: fuente.fontSize == 26,
                  selectedColor: AppColors.primaryColor,
                  leading: fuente.fontSize == 26
                      ? const Icon(Icons.check, color: AppColors.primaryColor)
                      : null,
                ),
              ],
            )));
  }
/*
  @override
  Widget build(BuildContext context) {
    final fuente = context.read<FuenteProvider>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: Text("Pequeña"),
          onTap: () {
            fuente.cambiarFuente(10);
            Navigator.pop(context);
          },
        ),
        ListTile(
          title: Text("Normal"),
          onTap: () {
            fuente.cambiarFuente(16);
            Navigator.pop(context);
          },
        ),
        ListTile(
          title: Text("Grande"),
          onTap: () {
            fuente.cambiarFuente(22);
            Navigator.pop(context);
          },
        ),
        ListTile(
          title: Text("Gigante"),
          onTap: () {
            fuente.cambiarFuente(26);
            Navigator.pop(context);
          },
        ),
      ],
    );
  }*/
}
