import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart';

class Oracion {
  final String titulo;
  final String uid;
  final bool load;
  final List<dynamic> contenido;

  Oracion({
    required this.uid,
    required this.load,
    required this.titulo,
    required this.contenido,
  });

  factory Oracion.fromJson(Map<String, dynamic> json) {
    return Oracion(
      uid: json['uid'],
      titulo: json['title'],
      load: json['load'] ?? false, // por si no viene en el JSON
      contenido: json['contenido'], // 👈 esto es un List<dynamic>
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': titulo, 'load': load, 'uid': uid,
      'contenido': contenido, // 👈 se guarda igual
    };
  }
}
