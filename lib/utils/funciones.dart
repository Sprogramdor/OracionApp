import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mi_app_oraciones/viewModel/EventoViewModel.dart';

import 'package:mi_app_oraciones/viewModel/OracionViewModel.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Funciones {
  Future<void> verificarVersionYActualizar(SharedPreferences prefs) async {
    //final prefs = await SharedPreferences.getInstance();
    // final Oracionviewmodel orvm = Oracionviewmodel();
    const urlVersion =
        "https://raw.githubusercontent.com/Sprogramdor/oraciones_data/refs/heads/main/version.json";

    try {
      final resp = await http.get(Uri.parse(urlVersion));
      print("HTTP status: ${resp.statusCode}");
      print("Body: ${resp.body}");

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);

        // 🔹 Leer versiones remotas
        final oracionesRemota = data["oraciones_version"] ?? 0;
        final eventosRemota = data["eventos_version"] ?? 0;
        final santosRemota = data["santos_version"] ?? 0;
        final articuloRemota = data["articulo_version"] ?? 0;
        // 🔹 Leer versiones locales
        final oracionesLocal = prefs.getInt("oraciones_version") ?? 0;
        final eventosLocal = prefs.getInt("eventos_version") ?? 0;
        final santosLocal = prefs.getInt("santos_version") ?? 0;
        final articuloLocal = data["articulo_version"] ?? 0;

        print("LOCAL -> O:$oracionesLocal  E:$eventosLocal  S:$santosLocal");
        print(
            "REMOTO -> O:$oracionesRemota  E:$eventosRemota  S:$santosRemota");

        // 🔄 Verificar cambios por separado

        if (oracionesRemota != oracionesLocal) {
          print("🔄 Actualizar ORACIONES");
          //await orvm.descargarOraciones(oracionesRemota);
          await prefs.setInt("firsTimes", 0);
          await prefs.setInt("oraciones_version", oracionesRemota);
        }

        if (eventosRemota != eventosLocal) {
          print("🔄 Actualizar EVENTOS");
          await prefs.setInt("firsTimesE", 0);
          await prefs.setInt("eventos_version", eventosRemota);
        }

        if (santosRemota != santosLocal) {
          print("🔄 Actualizar SANTOS");
          await prefs.setInt("firsTimesS", 0);
          await prefs.setInt("santos_version", santosRemota);
        }
        if (articuloRemota != articuloLocal) {
          print("🔄 Actualizar Articulos");
          await prefs.setInt("firsTimesA", 0);
          await prefs.setInt("articulo_version", articuloRemota);
        }
      } else {
        print("❌ Error descargando version.json");
      }
    } catch (e) {
      print("⚠️ Error verificando versión: $e");
    }
  }

/*Future<void> verificarVersionYActualizarEventos(
      Eventoviewmodel orvm, SharedPreferences prefs) async {
    //final prefs = await SharedPreferences.getInstance();
    final Eventoviewmodel orvm = Eventoviewmodel();
    const urlVersion =
        "https://raw.githubusercontent.com/Sprogramdor/oraciones_data/refs/heads/main/version.json";

    try {
      final resp = await http.get(Uri.parse(urlVersion));
      print("HTTP status: ${resp.statusCode}");
      print("Body: ${resp.body}");

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);

        // 🔹 Leer versiones remotas
        final oracionesRemota = data["oraciones_version"] ?? 0;
        final eventosRemota = data["eventos_version"] ?? 0;
        final santosRemota = data["santos_version"] ?? 0;

        // 🔹 Leer versiones locales
        final oracionesLocal = prefs.getInt("oraciones_version") ?? 0;
        final eventosLocal = prefs.getInt("eventos_version") ?? 0;
        final santosLocal = prefs.getInt("santos_version") ?? 0;

        print("LOCAL -> O:$oracionesLocal  E:$eventosLocal  S:$santosLocal");
        print("REMOTO -> O:$oracionesRemota  E:$eventosRemota  S:$santosRemota");

        // 🔄 Verificar cambios por separado

        if (oracionesRemota != oracionesLocal) {
          print("🔄 Actualizar ORACIONES");
          //await orvm.descargarOraciones(oracionesRemota);
          await prefs.setInt("firsTimes", 0);
          await prefs.setInt("oraciones_version", oracionesRemota);
        }

        if (eventosRemota != eventosLocal) {
          print("🔄 Actualizar EVENTOS");
          await prefs.setInt("firsTimes", 0);
          await prefs.setInt("eventos_version", eventosRemota);
        }

        if (santosRemota != santosLocal) {
          print("🔄 Actualizar SANTOS");
          await prefs.setInt("firsTimes", 0);
          await prefs.setInt("santos_version", santosRemota);
        }
      } else {
        print("❌ Error descargando version.json");
      }
    } catch (e) {
      print("⚠️ Error verificando versión: $e");
    }
  }

*/
}
