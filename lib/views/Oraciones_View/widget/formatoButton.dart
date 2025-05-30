import 'package:flutter/material.dart';

class Formatobutton extends StatelessWidget {
  final IconData icono;
  final String texto;
  final VoidCallback onTap;

  const Formatobutton({
    super.key,
    required this.icono,
    required this.texto,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icono, color: Colors.grey[700]),
          onPressed: onTap,
        ),
        Text(texto, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }
}
