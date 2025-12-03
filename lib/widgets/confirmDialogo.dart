import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

class Confirmdialogo extends StatelessWidget {
  final String mensaje;
  final String textoBotonAccion;
  final VoidCallback onAceptar;

  const Confirmdialogo({
    super.key,
    required this.mensaje,
    required this.textoBotonAccion,
    required this.onAceptar,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      content: Text(mensaje),
      contentTextStyle:
          const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
      actions: [
        TextButton(
          style: const ButtonStyle(
              overlayColor:
                  WidgetStatePropertyAll(Color.fromARGB(255, 218, 217, 217)),
              backgroundColor: WidgetStatePropertyAll(Colors.white),
              foregroundColor: WidgetStatePropertyAll(AppColors.primaryColor)),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancelar"),
        ),
        ElevatedButton(
          style: const ButtonStyle(
              overlayColor:
                  WidgetStatePropertyAll(Color.fromARGB(255, 218, 217, 217)),
              backgroundColor: WidgetStatePropertyAll(AppColors.primaryColor),
              foregroundColor: WidgetStatePropertyAll(Colors.white)),
          onPressed: () {
            Navigator.of(context).pop();
            onAceptar();
          },
          child: Text(textoBotonAccion),
        ),
      ],
    );
  }
}
