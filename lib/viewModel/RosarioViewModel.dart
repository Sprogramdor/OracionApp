import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mi_app_oraciones/models/grupomisterio.dart';

import 'package:path_provider/path_provider.dart'
    show getApplicationDocumentsDirectory;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:http/http.dart' as http;

class Rosarioviewmodel {
  Future<List<GrupoMisterio>> obtenerTodosLosMisterios() async {
    final rutas = [
      'assets/json/gozosos.json',
      'assets/json/dolorosos.json',
      'assets/json/luminosos.json',
      'assets/json/gloriosos.json',
    ];

    final List<String> contenidos = [];
    for (String ruta in rutas) {
      contenidos.add(await rootBundle.loadString(ruta));
    }

    return await compute(_parseMisteriosIsolate, contenidos);
  }

  /// ---- FUNCIÓN GLOBAL PARA EL ISOLATE ----
  /// Se debe poner fuera de la clase o como estática
  List<GrupoMisterio> _parseMisteriosIsolate(List<String> contenidos) {
    final List<GrupoMisterio> resultado = [];

    for (var contenido in contenidos) {
      try {
        final Map<String, dynamic> mapa = jsonDecode(contenido);
        // Usamos el modelo GrupoMisterio que creamos antes
        resultado.add(GrupoMisterio.fromJson(mapa));
      } catch (e) {
        debugPrint("Error parseando un archivo: $e");
      }
    }

    return resultado;
  }
}
