import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';

class sizeButtomSheet extends StatefulWidget {
  final Function(double) onFontSizeChanged;
  final double currentFontSize;

  sizeButtomSheet(
      {super.key,
      required this.onFontSizeChanged,
      required this.currentFontSize});

  @override
  State<sizeButtomSheet> createState() => _sizeButtomSheetState();
}

class _sizeButtomSheetState extends State<sizeButtomSheet> {
  late double selectF;
  final pref = PreferencesViewModel();
  @override
  void initState() {
    super.initState();

    selectF = widget.currentFontSize;
  }

  void seleccionar(double v) {
    setState(() {
      selectF = v;
    });
    widget.onFontSizeChanged(v);
    pref.guardarPreferencia('FontSize', v);
    Navigator.pop(context);
  }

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
                  leading: selectF == 10
                      ? const Icon(Icons.check, color: AppColors.primaryColor)
                      : null,
                  title: Text(
                    "Pequeño",
                    style: TextStyle(
                        fontWeight: selectF == 10 ? FontWeight.bold : null),
                  ),
                  selected: selectF == 10,
                  onTap: () => seleccionar(10),
                  selectedColor: AppColors.primaryColor,
                ),
                ListTile(
                  title: Text("Normal",
                      style: TextStyle(
                          fontWeight: selectF == 18 ? FontWeight.bold : null)),
                  onTap: () => seleccionar(18),
                  selected: selectF == 18,
                  selectedColor: AppColors.primaryColor,
                  leading: selectF == 18
                      ? const Icon(Icons.check, color: AppColors.primaryColor)
                      : null,
                  //selectedTileColor: Colors.blueAccent,
                ),
                ListTile(
                  title: Text("Grande",
                      style: TextStyle(
                          fontWeight: selectF == 22 ? FontWeight.bold : null)),
                  onTap: () => seleccionar(22),
                  selectedColor: AppColors.primaryColor,
                  selected: selectF == 22,
                  leading: selectF == 22
                      ? const Icon(Icons.check, color: AppColors.primaryColor)
                      : null,
                ),
                ListTile(
                  title: Text("Muy grande",
                      style: TextStyle(
                          fontWeight: selectF == 26 ? FontWeight.bold : null)),
                  onTap: () => seleccionar(26),
                  selected: selectF == 26,
                  selectedColor: AppColors.primaryColor,
                  leading: selectF == 26
                      ? const Icon(Icons.check, color: AppColors.primaryColor)
                      : null,
                ),
              ],
            )));
  }
}
