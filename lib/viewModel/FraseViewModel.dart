import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mi_app_oraciones/models/frases.dart';
import 'package:mi_app_oraciones/models/grupomisterio.dart';

import 'package:path_provider/path_provider.dart'
    show getApplicationDocumentsDirectory;
import 'package:shared_preferences/shared_preferences.dart';

class Fraseviewmodel {
  Future<List<Frases>> obtenerTodasFrases() async {
    final rutas = [
      'assets/json/frases.json',
    ];

    final List<String> contenidos = [];
    for (String ruta in rutas) {
      contenidos.add(await rootBundle.loadString(ruta));
    }

    return await compute(_parseMisteriosIsolate, contenidos);
  }

  List<Frases> _parseMisteriosIsolate(List<String> contenidos) {
    final List<Frases> resultado = [];

    for (var contenido in contenidos) {
      try {
        final List<dynamic> lista = jsonDecode(contenido);

        for (var item in lista) {
          resultado.add(
            Frases.fromJson(item as Map<String, dynamic>),
          );
        }
      } catch (e) {
        debugPrint("Error parseando archivo: $e");
      }
    }

    return resultado;
  }
}
