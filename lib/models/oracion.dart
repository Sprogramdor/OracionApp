class Oracion {
  final String titulo;
  final String uid;
  final bool load;
  final List<dynamic> contenido;
  final List<dynamic> contenidolatin; // 👈 ya no nullable

  Oracion({
    required this.uid,
    required this.load,
    required this.titulo,
    required this.contenido,
    List<dynamic>? contenidolatin, // 👈 opcional
  }) : contenidolatin = contenidolatin ?? [];

  factory Oracion.fromJson(Map<String, dynamic> json) {
    return Oracion(
      uid: json['uid'],
      titulo: json['title'],
      load: json['load'] ?? false,
      contenido: json['contenido'] ?? [],
      contenidolatin: json['contenidolatin'], // puede no venir
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': titulo,
      'load': load,
      'uid': uid,
      'contenido': contenido,
      if (contenidolatin.isNotEmpty)
        'contenidolatin': contenidolatin, // 👈 solo si existe
    };
  }
}
