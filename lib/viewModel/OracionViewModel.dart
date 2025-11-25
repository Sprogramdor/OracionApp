import 'dart:io';
import 'dart:convert';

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

      String uid = bandera ? euid : Uuid().v4();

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

      print('codigo uid' + uid);

      or2 = Oracion(
          uid: uid,
          load: false,
          titulo: titulo,
          contenido: contenidoDelta.toJson());

      print('desde API ' + or2.load.toString());
      return true; // Todo bien
    } catch (e) {
      print('❌ Error guardando oración: $e');
      return false; // Algo falló
    }
  }

  Future<List<Oracion>> cargarOracionesDesdeArchivos() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final oracionesDir = Directory('${baseDir.path}/oraciones');

    // Asegúrate de que la carpeta exista
    if (!await oracionesDir.exists()) {
      await oracionesDir.create(recursive: true); // crea si no existe
    }

    final files = oracionesDir.listSync(); // 👈 archivos dentro de /oraciones

    final List<Oracion> oraciones = [];

    for (var file in files) {
      if (file is File && file.path.endsWith('.json')) {
        final contenido = await file.readAsString();
        final Map<String, dynamic> json = jsonDecode(contenido);
        oraciones.add(Oracion.fromJson(json));
      }
    }
    return oraciones;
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

  Future<void> descargarOraciones(int v) async {
    final dir = await getApplicationDocumentsDirectory();
    final carpetaOraciones = Directory('${dir.path}/oraciones/online');
    print("📁 Carpeta oraciones: ${carpetaOraciones.path}");

    if (!await carpetaOraciones.exists()) {
      await carpetaOraciones.create(recursive: true);
    }

    final url = Uri.parse(
        "https://raw.githubusercontent.com/Sprogramdor/oraciones_data/refs/heads/main/oraciones.json");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // Guardar archivo en la carpeta local
        final archivo = File('${carpetaOraciones.path}/oraciones.json');
        await archivo.writeAsString(response.body);

        // Actualizar versión local
        final prefs = await SharedPreferences.getInstance();
        prefs.setInt(
            "oraciones_version", v); // <- pones la que venga del servidor

        print("📥 Oraciones descargadas y guardadas.");
      } else {
        print("❌ Error al descargar oraciones");
      }
    } catch (e) {
      print("⚠️ Error: $e");
    }
  }

  Future<List<Oracion>> cargarOracionesOnlinez() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final file = File('${baseDir.path}/oraciones/online/oraciones.json');
    print("📄 Buscando archivo en: ${file.path}");

    if (!await file.exists()) {
      print("⚠️ No existe oraciones.json aún");
      return [];
    }

    try {
      final contenido = await file.readAsString();
      final data = jsonDecode(contenido);

      // 👉 Si viene como { "oraciones": [ ... ] }
      if (data is Map<String, dynamic> && data.containsKey("oraciones")) {
        final lista = data["oraciones"] as List;
        return lista.map((e) => Oracion.fromJson(e)).toList();
      }

      // 👉 Si viene como lista directa: [ {...}, {...} ]
      if (data is List) {
        return data.map((e) => Oracion.fromJson(e)).toList();
      }

      print("⚠️ Formato inesperado en oraciones.json");
      return [];
    } catch (e) {
      print("⚠️ Error leyendo oraciones.json: $e");
      return [];
    }
  }

  Future<List<Oracion>> cargarOracionesOnline() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final file = File('${baseDir.path}/oraciones/online/oraciones.json');
    print("📄 Buscando archivo en: ${file.path}");

    if (!await file.exists()) {
      print("⚠️ No existe oraciones.json aún");
      return [];
    }

    try {
      final contenido = await file.readAsString();
      final data = jsonDecode(contenido);

      // 👉 Imprime el contenido crudo del archivo
      print("📄 Contenido crudo de oraciones.json:\n$contenido");

      // 👉 También puedes decodificarlo y ver tipo y estructura

      print("🔹 Tipo de data: ${data.runtimeType}");
      print("🔹 Contenido decodificado: $data");

      if (data is List) {
        return data
            .map((e) => Oracion.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      print("⚠️ Formato inesperado en oraciones.json");
      return [];
    } catch (e) {
      print("⚠️ Error leyendo oraciones.json: $e");
      return [];
    }
  }
}
