import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:mi_app_oraciones/models/eventos.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/models/santo.dart';
import 'package:path_provider/path_provider.dart'
    show getApplicationDocumentsDirectory;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:http/http.dart' as http;

class Santoviewmodel {
  Future<List<Santos>> cargarEventosfromArchivos() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final oracionesDir = Directory('${baseDir.path}/santos');

    if (!await oracionesDir.exists()) {
      await oracionesDir.create(recursive: true);
    }

    // Usar la versión asíncrona (NO listSync)
    final files = await oracionesDir
        .list()
        .where((f) => f is File && f.path.endsWith('.json'))
        .toList();

    // Leer todo el contenido de archivos
    final List<String> contenidos = [];
    for (var file in files) {
      final contenido = await (file as File).readAsString();
      contenidos.add(contenido);
    }

    // Parsear en isolate
    final List<Santos> oraciones =
        await compute(_parseListaEventos, contenidos);

    return oraciones;
  }

// ---- isolate parser ----
  List<Santos> _parseListaEventos(List<String> contenidos) {
    final List<Santos> result = [];
    for (var c in contenidos) {
      final map = jsonDecode(c) as Map<String, dynamic>;
      result.add(Santos.fromJson(map));
    }
    return result;
  }

  Future<void> descargarEventosoptmius(int v) async {
    final dir = await getApplicationDocumentsDirectory();
    final carpetaOraciones = Directory('${dir.path}/santos');

    if (!await carpetaOraciones.exists()) {
      await carpetaOraciones.create(recursive: true);
    }

    final url = Uri.parse(
        "https://raw.githubusercontent.com/Sprogramdor/oraciones_data/refs/heads/main/santos.json");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final contenido = response.body;
        final path = '${carpetaOraciones.path}/santos.json';

        // 🔥 Guardamos el archivo en un isolate
        await compute(_writeFileIsolate, {'path': path, 'data': contenido});

        // SharedPreferences mejor también en microtask
        Future.microtask(() async {
          final prefs = await SharedPreferences.getInstance();
          prefs.setInt("santos_version", v);
        });

        print("📥 santos descargadas y guardadas.");
      } else {
        print("❌ Error al descargar santos");
      }
    } catch (e) {
      print("⚠️ Error: $e");
    }
  }

// -------- isolate function --------
  void _writeFileIsolate(Map<String, String> payload) {
    final file = File(payload['path']!);
    file.writeAsStringSync(payload['data']!);
  }

  Future<List<Santos>> cargarEventosOnline() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final file = File('${baseDir.path}/santos/santos.json');
    print("📄 Buscando archivo en: ${file.path}");

    if (!await file.exists()) {
      print("⚠️ No existe santos.json aún");
      return [];
    }

    try {
      final contenido = await file.readAsString();

      // 🔥 Mover el parseo completo al isolate
      final List<Santos> result = await compute(_parseEventosOnline, contenido);

      return result;
    } catch (e) {
      print("⚠️ Error leyendo santos.json: $e");
      return [];
    }
  }

// ---------- isolate function ----------
  List<Santos> _parseEventosOnline(String contenido) {
    final List<dynamic> data = jsonDecode(contenido);

    return data
        .map((e) => Santos.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
