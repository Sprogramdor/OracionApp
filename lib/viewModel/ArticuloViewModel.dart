import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mi_app_oraciones/models/articulo.dart';

import 'package:mi_app_oraciones/models/eventos.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/models/santo.dart';
import 'package:path_provider/path_provider.dart'
    show getApplicationDocumentsDirectory;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:http/http.dart' as http;

class Articuloviewmodel {
  Future<List<Articulo>> cargarEventosfromArchivos() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final oracionesDir = Directory('${baseDir.path}/Articulo');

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
    final List<Articulo> oraciones =
        await compute(_parseListaEventos, contenidos);

    return oraciones;
  }

// ---- isolate parser ----
  List<Articulo> _parseListaEventos(List<String> contenidos) {
    final List<Articulo> result = [];
    for (var c in contenidos) {
      final map = jsonDecode(c) as Map<String, dynamic>;
      result.add(Articulo.fromJson(map));
    }
    return result;
  }

  Future<void> descargarEventosoptmius(int v) async {
    final dir = await getApplicationDocumentsDirectory();
    final carpetaOraciones = Directory('${dir.path}/Articulo');

    if (!await carpetaOraciones.exists()) {
      await carpetaOraciones.create(recursive: true);
    }

    final url = Uri.parse(
        "https://raw.githubusercontent.com/Sprogramdor/oraciones_data/refs/heads/main/Articulo.json");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final contenido = response.body;
        final path = '${carpetaOraciones.path}/Articulo.json';

        // 🔥 Guardamos el archivo en un isolate
        await compute(_writeFileIsolate, {'path': path, 'data': contenido});

        // SharedPreferences mejor también en microtask
        Future.microtask(() async {
          final prefs = await SharedPreferences.getInstance();
          prefs.setInt("Articulo_version", v);
        });

        print("📥 Articulo descargadas y guardadas.");
      } else {
        print("❌ Error al descargar Articulo");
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

  Future<List<Articulo>> cargarEventosOnline() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final file = File('${baseDir.path}/Articulo/Articulo.json');
    print("📄 Buscando archivo en: ${file.path}");

    if (!await file.exists()) {
      print("⚠️ No existe Articulo.json aún");
      return [];
    }

    try {
      final contenido = await file.readAsString();

      // 🔥 Mover el parseo completo al isolate
      final List<Articulo> result =
          await compute(_parseEventosOnline, contenido);

      return result;
    } catch (e) {
      print("⚠️ Error leyendo Articulo.json: $e");
      return [];
    }
  }

// ---------- isolate function ----------
  List<Articulo> _parseEventosOnline(String contenido) {
    final List<dynamic> data = jsonDecode(contenido);

    return data
        .map((e) => Articulo.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<Articulo>> obtenerEventosSeguros() async {
    // 1. Intentar cargar lo que se descargó previamente
    List<Articulo> eventosDescargados = await cargarEventosOnline();

    if (eventosDescargados.isNotEmpty) {
      print("✅ Cargando eventos desde memoria local (descargados)");
      return eventosDescargados;
    }

    // 2. Si no hay descargados, cargar desde Assets (El respaldo)
    try {
      print("📦 Cargando eventos desde Assets (Fallback)");
      final String contenidoAssets =
          await rootBundle.loadString('assets/articulo_default.json');

      // Usamos el mismo isolate que ya tienes para no bloquear la UI
      final List<Articulo> eventosAssets =
          await compute(_parseEventosOnline, contenidoAssets);

      return eventosAssets;
    } catch (e) {
      print("❌ Error crítico: Ni siquiera los assets cargaron: $e");
      return []; // El último recurso es una lista vacía
    }
  }
}
