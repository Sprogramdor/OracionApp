import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/eventos.dart';

import 'package:mi_app_oraciones/providers/lecturamodeprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

import 'package:provider/provider.dart';

class eventoViewSheet extends StatefulWidget {
  //final Function(double) onFontSizeChanged;
  final Eventos eve;

  const eventoViewSheet({
    super.key,
    required this.eve,
  });

  @override
  State<eventoViewSheet> createState() => _eventoViewSheetState();
}

class _eventoViewSheetState extends State<eventoViewSheet> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
        // Usamos ConstrainedBox para que no ocupe toda la pantalla si el texto es corto
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height *
                0.8, // Máximo 80% de la pantalla
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // Se ajusta al contenido
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabecera: Icono, Fecha y Cerrar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_sharp,
                        size: 25,
                        color: AppColors.primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        widget.eve.dia == 0
                            ? "Fecha movible" // Texto sugerido en lugar de vacío
                            : "${widget.eve.dia} ${widget.eve.mes}",
                        style: const TextStyle(
                          color: AppColors.primaryColor,
                          fontWeight: FontWeight.w400,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Título
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  widget.eve.titulo,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // DESCRIPCIÓN CON SCROLL
              Flexible(
                // Permite que la columna maneje el espacio sobrante
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Text(
                    widget.eve.descrip,
                    textAlign: TextAlign.justify,
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.5, // Mejora la legibilidad del párrafo
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
