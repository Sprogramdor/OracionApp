import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/santo.dart';
import 'package:mi_app_oraciones/views/eventos_View/postal.dart';

class Config extends StatefulWidget {
  const Config({super.key});

  @override
  State<Config> createState() => _ConfigState();
}

Santos s = Santos(
    url: "",
    nombre: "San Benito de Nursia,San Benito de Nursia",
    descrip:
        "San Benito de Nursia fue un monje italiano, fundador de la Orden Benedictina y autor de la Regla de San Benito, base del monacato occidental. Es conocido como patrono de Europa y protector contra el mal.",
    patronazgo:
        "Europa, estudiantes, monjes, protección contra el mal y los venenos",
    orden:
        "Orden de San Benito (Benedictinos) Orden de San Benito (Benedictinos) ",
    mes: 7,
    dia: 11);

class _ConfigState extends State<Config> {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: TarjetaSantoCompartir(
        santo: s,
      ),
    );
  }
}
