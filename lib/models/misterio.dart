class Misterio {
  final int id;
  final String nombre;
  final String descripcion;
  final String imagen;
  final String orden;

  Misterio({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.imagen,
    required this.orden,
  });

  factory Misterio.fromJson(Map<String, dynamic> json) {
    return Misterio(
      id: json['id'],
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      imagen: json['imagen'] ?? '',
      orden: json['orden'] ?? '',
    );
  }
}
