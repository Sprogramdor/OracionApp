import 'package:mi_app_oraciones/models/misterio.dart';

class GrupoMisterio {
  final String nombre;
  final String dias;
  final String concepto;
  final String imagenFondo;
  final List<Misterio> misterios;

  GrupoMisterio({
    required this.nombre,
    required this.dias,
    required this.concepto,
    required this.imagenFondo,
    required this.misterios,
  });

  factory GrupoMisterio.fromJson(Map<String, dynamic> json) {
    return GrupoMisterio(
      nombre: json['nombre'] ?? '',
      dias: json['dias'] ?? '',
      concepto: json['concepto'] ?? '',
      imagenFondo: json['imagen_fondo'] ?? '',
      misterios:
          (json['misterios'] as List).map((m) => Misterio.fromJson(m)).toList(),
    );
  }
}
