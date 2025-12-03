import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class BottomSheetEliminar extends StatelessWidget {
  final VoidCallback onEliminar;
  final String titulo;
  final String descripcion;

  const BottomSheetEliminar({
    super.key,
    required this.onEliminar,
    this.titulo = "Eliminar elemento",
    this.descripcion =
        "¿Estás seguro que deseas eliminarla?\n Esta acción no se puede deshacer.",
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20), // 🔥 BORDES REDONDEADOS
        ),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).padding.bottom + 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 📌 TÍTULO
          Text(
            titulo,
            style: TextStyle(
              fontSize: width * 0.05,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 10),

          // 📄 DESCRIPCIÓN
          Text(
            descripcion,
            style: TextStyle(
              fontSize: width * 0.04,
              color: Colors.grey[700],
            ),
          ),

          const SizedBox(height: 25),

          // 🔚 BOTONES
          Row(
            children: [
              // ❌ CANCELAR – gris suave
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.grey.shade300),
                    backgroundColor: const Color.fromARGB(255, 208, 206, 206),
                    overlayColor: Colors.grey.shade300.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10), // 🔥 bordes
                    ),
                  ),
                  child: Text(
                    "Cancelar",
                    style: TextStyle(
                      fontSize: width * 0.04,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // 🗑 ELIMINAR – rojo suave
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onEliminar();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.red.shade600,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10), // 🔥 bordes
                    ),
                  ),
                  child: Text(
                    "Eliminar",
                    style: TextStyle(
                      fontSize: width * 0.04,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
