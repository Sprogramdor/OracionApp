import 'dart:io';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:mi_app_oraciones/models/oracion.dart';

import 'package:path_provider/path_provider.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;

class Oracionviewmodel {
  late Oracion or2;

  Future<bool> guardarOracion({
    required String titulo,
    required Delta contenidoDelta,
    String? iduid,
    required bool bandera,
  }) async {
    try {
      String euid = iduid ?? '';

      String uid = bandera ? euid : const Uuid().v4();

      // Crear el mapa que representa la oración
      final Map<String, dynamic> oracion = {
        "title": titulo,
        'load': false,
        "contenido": contenidoDelta.toJson(),
        "uid": uid
      };

      // Obtener directorio de documentos
      final dir = await getApplicationDocumentsDirectory();
      final carpetaOraciones = Directory('${dir.path}/oraciones');

      // Crear carpeta si no existe
      if (!await carpetaOraciones.exists()) {
        await carpetaOraciones.create(recursive: true);
      }

      // Crear nombre de archivo (puedes usar un slug o algo simple)
      final nombreArchivo = '$uid.json';

      final archivo = File('${carpetaOraciones.path}/$nombreArchivo');

      // Escribir el archivo
      final jsonString = jsonEncode(oracion);
      await archivo.writeAsString(jsonString);

      print('✅ Oración guardada en: ${archivo.path}');

      print('codigo uid$uid');

      or2 = Oracion(
          uid: uid,
          load: false,
          titulo: titulo,
          contenido: contenidoDelta.toJson());

      print('desde API ${or2.load}');
      return true; // Todo bien
    } catch (e) {
      print('❌ Error guardando oración: $e');
      return false; // Algo falló
    }
  }

  Future<List<Oracion>> cargarOracionesDesdeArchivos2() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final oracionesDir = Directory('${baseDir.path}/oraciones');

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
    final List<Oracion> oraciones =
        await compute(_parseListaOraciones, contenidos);

    return oraciones;
  }

// ---- isolate parser ----
  List<Oracion> _parseListaOraciones(List<String> contenidos) {
    final List<Oracion> result = [];
    for (var c in contenidos) {
      final map = jsonDecode(c) as Map<String, dynamic>;
      result.add(Oracion.fromJson(map));
    }
    return result;
  }

  Future<bool> borrarOracionPorId(String id) async {
    final dir = await getApplicationDocumentsDirectory();
    final carpeta = Directory('${dir.path}/oraciones');
    bool bandera = false;
    if (await carpeta.exists()) {
      final archivo = File('${carpeta.path}/$id.json');

      if (await archivo.exists()) {
        await archivo.delete();
        bandera = true;
        print("Oración con id $id eliminada.");
      } else {
        print("No existe el archivo con id $id.");
      }
    } else {
      print("La carpeta no existe.");
    }

    return bandera;
  }

  Future<void> descargarOracionesoptmius(int v) async {
    final dir = await getApplicationDocumentsDirectory();
    final carpetaOraciones = Directory('${dir.path}/oraciones/online');

    if (!await carpetaOraciones.exists()) {
      await carpetaOraciones.create(recursive: true);
    }

    final url = Uri.parse(
        "https://raw.githubusercontent.com/Sprogramdor/oraciones_data/refs/heads/main/oraciones.json");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final contenido = response.body;
        final path = '${carpetaOraciones.path}/oraciones.json';

        // 🔥 Guardamos el archivo en un isolate
        await compute(_writeFileIsolate, {'path': path, 'data': contenido});

        // SharedPreferences mejor también en microtask
        Future.microtask(() async {
          final prefs = await SharedPreferences.getInstance();
          prefs.setInt("oraciones_version", v);
        });

        print("📥 Oraciones descargadas y guardadas.");
      } else {
        print("❌ Error al descargar oraciones");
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

  Future<List<Oracion>> cargarOracionesOnline3() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final file = File('${baseDir.path}/oraciones/online/oraciones.json');
    print("📄 Buscando archivo en: ${file.path}");

    if (!await file.exists()) {
      print("⚠️ No existe oraciones.json aún");
      return [];
    }

    try {
      final contenido = await file.readAsString();

      // 🔥 Mover el parseo completo al isolate
      final List<Oracion> result =
          await compute(_parseOracionesOnline, contenido);

      return result;
    } catch (e) {
      print("⚠️ Error leyendo oraciones.json: $e");
      return [];
    }
  }

// ---------- isolate function ----------
  List<Oracion> _parseOracionesOnline(String contenido) {
    final List<dynamic> data = jsonDecode(contenido);

    return data
        .map((e) => Oracion.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<Oracion>> obtenerOracionesSeguros() async {
    // 1. Intentar cargar lo que se descargó previamente
    List<Oracion> eventosDescargados = await cargarOracionesOnline3();

    if (eventosDescargados.isNotEmpty) {
      print("✅ Cargando oraciones desde memoria local (descargados)");
      return eventosDescargados;
    }

    // 2. Si no hay descargados, cargar desde Assets (El respaldo)
    try {
      print("📦 Cargando oraciones  desde Assets (Fallback)");
      final String contenidoAssets =
          await rootBundle.loadString('assets/json/oracionesbase.json');

      // Usamos el mismo isolate que ya tienes para no bloquear la UI
      final List<Oracion> eventosAssets =
          await compute(_parseOracionesOnline, contenidoAssets);

      return eventosAssets;
    } catch (e) {
      print("❌ Error crítico: Ni siquiera los assets oraciones cargaron: $e");
      return []; // El último recurso es una lista vacía
    }
  }
}
