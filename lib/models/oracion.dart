class Oracion {
  final String titulo;
  final String uid;
  final bool load;
  String recomendacion;
  final String horario;
  final List<dynamic> contenido;
  final List<dynamic> contenidolatin; // 👈 ya no nullable

  Oracion({
    required this.uid,
    required this.load,
    required this.titulo,
    required this.contenido,
    this.recomendacion = '', // Valor por defecto si no se pasa
    this.horario = '', // Valor por defecto si no se pasa
    List<dynamic>? contenidolatin, // 👈 opcional
  }) : contenidolatin = contenidolatin ?? [];

  factory Oracion.fromJson(Map<String, dynamic> json) {
    return Oracion(
      uid: json['uid'],
      titulo: json['title'],
      load: json['load'] ?? false,
      contenido: json['contenido'] ?? [],
      recomendacion: json['recomendacion'] ?? '',
      horario: json['horario'] ?? '',
      contenidolatin: json['contenidolatin'], // puede no venir
    );
  }

  String recom(String v) {
    recomendacion = v;
    return recomendacion;
  }

  Map<String, dynamic> toJson() {
    return {
      'title': titulo,
      'load': load,
      'uid': uid,
      'contenido': contenido,
      'recomendacion': recomendacion,
      'horario': horario,
      if (contenidolatin.isNotEmpty)
        'contenidolatin': contenidolatin, // 👈 solo si existe
    };
  }
}
