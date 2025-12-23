class Santos {
  final String uid;
  final String nombre;
  final String descrip;
  final int mes;
  final String orden;
  final String patronazgo;
  final int dia;

  Santos(
      {required this.uid,
      required this.nombre,
      required this.descrip,
      required this.patronazgo,
      required this.orden,
      required this.mes,
      required this.dia});

  // ignore: empty_constructor_bodies
  factory Santos.fromJson(Map<String, dynamic> json) {
    return Santos(
      uid: json['uid'],
      nombre: json['titulo'],
      descrip: json['descrip'] ?? "",
      orden: json['orden'] ?? "",
      patronazgo: json['patronazgo'] ?? "",
      mes: json['mes'] ?? 0,
      dia: json['dia'] ?? 0, // puede no venir
    );
  }
}
