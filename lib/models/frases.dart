class Frases {
  final String titulo;
  final String subtitulo;
  final bool load;
  final String contenido;

  Frases({
    required this.subtitulo,
    required this.load,
    required this.titulo,
    required this.contenido,
  });

  factory Frases.fromJson(Map<String, dynamic> json) {
    return Frases(
      subtitulo: json['subtitulo'] ?? '',
      titulo: json['titulo'] ?? '',
      load: json['load'] ?? true,
      contenido: json['contenido'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'titulo': titulo,
      'load': load,
      'subtitulo': subtitulo,
      'contenido': contenido,
    };
  }
}
