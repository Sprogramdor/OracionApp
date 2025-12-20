class Eventos {
  final String uid;
  final String titulo;
  final String descrip;
  final String mes;
  final int dia;

  Eventos(
      {required this.uid,
      required this.titulo,
      required this.descrip,
      required this.mes,
      required this.dia});

  // ignore: empty_constructor_bodies
  factory Eventos.fromJson(Map<String, dynamic> json) {
    return Eventos(
      uid: json['uid'],
      titulo: json['titulo'],
      descrip: json['descrip'] ?? "",
      mes: json['mes'] ?? "",
      dia: json['dia'] ?? 0, // puede no venir
    );
  }
}
