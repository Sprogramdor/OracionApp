class Articulo {
  final String titulo;
  final String subtitulo;
  final bool load;
  String recomendacion;
  final String imag;
  final String contenido;
  final List<dynamic> listado; // 👈 ya no nullable

  Articulo({
    required this.subtitulo,
    required this.load,
    required this.titulo,
    required this.contenido,
    this.recomendacion = '', // Valor por defecto si no se pasa
    this.imag = '', // Valor por defecto si no se pasa
    List<dynamic>? listado, // 👈 opcional
  }) : listado = listado ?? [];

  factory Articulo.fromJson(Map<String, dynamic> json) {
    return Articulo(
      subtitulo: json['subtitulo'],
      titulo: json['titulo'],
      load: json['load'] ?? true,
      contenido: json['contenido'] ?? '',
      recomendacion: json['recomendacion'] ?? '',
      imag: json['imag'] ?? '',
      listado: json['listado'], // puede no venir
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'titulo': titulo,
      'load': load,
      'subtitulo': subtitulo,
      'contenido': contenido,
      'recomendacion': recomendacion,
      'imag': imag,
      if (listado.isNotEmpty) 'listado': listado, // 👈 solo si existe
    };
  }
}
