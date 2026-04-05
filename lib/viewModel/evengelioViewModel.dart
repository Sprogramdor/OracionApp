import 'package:http/http.dart' as http;
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'dart:convert'; // Para UTF-8

import 'package:xml/xml.dart';

import '../models/evangelio.dart';

class EvengalioviewModel {
/*
  Future<List<Map<String, String>>> fetchRssFeed() async {
    final url =
        Uri.parse('https://www.vaticannews.va/es/evangelio-de-hoy.rss.xml');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final document = XmlDocument.parse(response.body);
      final items = document.findAllElements('item');

      return items.map((item) {
        final title = item.findElements('title').first.text;
        final link = item.findElements('guid').first.text;
        final description = item.findElements('description').first.text;

        return {
          'title': title,
          'link': link,
          'description': description,
        };
      }).toList();
    } else {
      throw Exception('Error al cargar el RSS');
    }
  }

  EvangelioData? evangelio;
  bool isLoading = true;
  String? error;

  Future<void> fetchEvangelioDelDia() async {
    final now = DateTime.now();
    final dia = now.day;
    final mes = now.month;

    try {
      isLoading = true;
      error = null;

      //  final url =Uri.parse("https://www.vaticannews.va/es/evangelio-de-hoy.rss.xml");
      final url =
          Uri.parse("https://rss.evangelizo.org/rss/v2/evangelizo_rss-sp.xml");

      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception("Error de red: ${response.statusCode}");
      }

      final decoded = utf8.decode(response.bodyBytes);
      final document = XmlDocument.parse(decoded);

      final items = document.findAllElements("item");

      for (final item in items) {
        final pubDate = item.getElement("pubDate")?.innerText.trim();

        if (pubDate != null) {
          final dateParts =
              pubDate.split(' '); // Wed, 14 May 2025 00:00:00 +0200
          if (dateParts.length >= 4) {
            final itemDia = int.tryParse(dateParts[1]);
            final itemMes = _monthStringToInt(dateParts[2]);

            if (itemDia == dia && itemMes == mes) {
              final description =
                  item.getElement("description")?.innerText.trim() ?? "";
              final contenido = _separarDescripcion(description);
              evangelio = contenido;
              break;
            }
          }
        }
      }

      if (evangelio == null) {
        throw Exception("No se encontró contenido para la fecha actual.");
      }
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
    }
  }

  EvangelioData _separarDescripcion(String descripcionHtml) {
    const marcadorEvangelio = '<p>Lectura del santo';
    final indexEvangelio = descripcionHtml.indexOf(marcadorEvangelio);

    if (indexEvangelio == -1) {
      return EvangelioData(
        lecturaDelDia: descripcionHtml,
        santoEvangelio: '',
        reflexion: '',
      );
    }

    final lectura = descripcionHtml.substring(0, indexEvangelio);
    final resto = descripcionHtml.substring(indexEvangelio);

    // Buscar el final del patrón de reflexión (1992)</p>) RegExp(r'\d{4}\)</i></p>');

    // (1992)</i></p>)   RegExp(r'\d{4}\)(?:<\/\w+>)*<\/p>');
    //Etiquetas con atributos complejos --- regexFinReflexion = RegExp(r'\d{4}\)(?:<\/[^>]+>)*<\/p>');
    final regexFinReflexion = RegExp(r'\d{4}\)(?:<\/\w+>)*<\/p>');
    final matchFin = regexFinReflexion.firstMatch(resto);

    if (matchFin == null) {
      print("❌ No se encontró el patrón de fin de reflexión (año)</p>");
      return EvangelioData(
        lecturaDelDia: lectura,
        santoEvangelio: resto,
        reflexion: '',
      );
    }

    final indexFinReflexion = matchFin.end;

    // Buscar el <p> anterior a ese final para encontrar el inicio de la reflexión
    final inicioBusqueda = resto.substring(0, indexFinReflexion);
    final indexInicioReflexion = inicioBusqueda.lastIndexOf('<p>');

    if (indexInicioReflexion == -1) {
      print("❌ No se encontró <p> anterior al fin de reflexión");
      return EvangelioData(
        lecturaDelDia: lectura,
        santoEvangelio: resto,
        reflexion: '',
      );
    }

    final evangelio = resto.substring(0, indexInicioReflexion);
    final reflexion = resto.substring(indexInicioReflexion);

    print("✅ Reflexión correctamente separada");
    print("📌 Reflexión inicia en: $indexInicioReflexion");
    print("📌 Reflexión termina en: $indexFinReflexion");

    return EvangelioData(
      lecturaDelDia: lectura,
      santoEvangelio: evangelio,
      reflexion: reflexion,
    );
  }

  int _monthStringToInt(String mes) {
    const meses = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };
    return meses[mes] ?? 0;
  }





*/
  EvangelioData? evangelio;
  bool isLoading = true;
  String? error;

  Future<void> fetchEvangelioDelDia() async {
    final now = DateTime.now();
    final dia = now.day.toString(); // "26"
    // Mapeo de meses en español para coincidir con el XML
    final meses = [
      "Enero",
      "Febrero",
      "Marzo",
      "Abril",
      "Mayo",
      "Junio",
      "Julio",
      "Agosto",
      "Septiembre",
      "Octubre",
      "Noviembre",
      "Diciembre"
    ];
    final mesNombre = meses[now.month - 1]; // "Marzo"

    try {
      isLoading = true;
      error = null;
      evangelio = null; // Reiniciar antes de buscar

      final url =
          Uri.parse("https://rss.evangelizo.org/v2/evangelizo_rss-sp.xml");
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception("Error de red: ${response.statusCode}");
      }

      final decoded = utf8.decode(response.bodyBytes);
      final document = XmlDocument.parse(decoded);
      final items = document.findAllElements("item");

      // Variables para guardar lo que encontremos
      String? lectioTexto;
      String? evangelioTexto;

      for (final item in items) {
        final title = item.getElement("title")?.innerText ?? "";
        final category = item.getElement("category")?.innerText ?? "";

        // 1. Validar si el item es de HOY
        if (title.contains(dia) &&
            title.toLowerCase().contains(mesNombre.toLowerCase())) {
          // --- NUEVA LÓGICA PARA EXTRAER LA CITA ---
          // Dividimos el título por los ":"
          // Partes[0] = "Jueves, 26 De Marzo "
          // Partes[1] = " Libro de Génesis 17,3-9. "
          List<String> partesTitulo = title.split(':');
          String citaBiblica = "";

          if (partesTitulo.length > 1) {
            citaBiblica = partesTitulo[1].trim(); // Limpiamos espacios extra
          }
          // -----------------------------------------

          // 2. Filtrar categorías y concatenar la cita al inicio
          if (category == "LECTIO 1") {
            final cuerpoLectura =
                item.getElement("description")?.innerText.trim() ?? "";
            // Agregamos la cita, un salto de línea doble y el cuerpo
            lectioTexto = "$citaBiblica\n\n$cuerpoLectura";
          } else if (category == "EVANGELIUM") {
            final cuerpoEvangelio =
                item.getElement("description")?.innerText.trim() ?? "";
            // Agregamos la cita, un salto de línea doble y el cuerpo
            evangelioTexto = "$citaBiblica\n\n$cuerpoEvangelio";
          }
        }
      }

      // 3. Formatear el resultado final
      if (lectioTexto != null || evangelioTexto != null) {
        // Aquí usas tu lógica de 'EvangelioData' o '_separarDescripcion'
        // Por ejemplo, si quieres combinar ambos:
        final descripcionCompleta =
            "${lectioTexto ?? ''}\n\n${evangelioTexto ?? ''}";

        // Si tu clase EvangelioData tiene campos separados, asígnale los valores:
        evangelio = EvangelioData(
            lecturaDelDia: lectioTexto ?? "",
            santoEvangelio: evangelioTexto ?? "",
            reflexion: ""
            // ... otros campos
            );
      }

      if (evangelio == null) {
        throw Exception("No se encontraron lecturas para hoy.");
      }
    } catch (e) {
      error = e.toString();
      print("Error: $e");
    } finally {
      isLoading = false;
      // Si estás en un StatefulWidget, recuerda llamar a setState(() {});
    }
  }

//---------------------------------------------------------------------
  Future<void> inicializarEvangelio() async {
    final prefs = PreferencesViewModel();
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    final savedFecha = prefs.obtenerPreferencia('fechaSave');
    final evengaliosaved = prefs.obtenerPreferencia('data_evangelio');
    final lecturasaved = prefs.obtenerPreferencia('data_lectura');

    if (savedFecha == today && evengaliosaved != null && lecturasaved != null) {
      print('Entre a la verficacion y cargar de objeto');
      print(evengaliosaved.toString());
      // Cargar local
      evangelio = EvangelioData(
          lecturaDelDia: lecturasaved,
          santoEvangelio: evengaliosaved,
          reflexion: 'reflexion');

      isLoading = false;
    } else {
      print('llamnado a la web uwu');
      // Llamar a la web
      await fetchEvangelioDelDia();
      // Y guardar lo nuevo
      prefs.guardarPreferencia('fechaSave', today);
      prefs.guardarPreferencia('data_evangelio', evangelio!.santoEvangelio);
      prefs.guardarPreferencia('data_lectura', evangelio!.lecturaDelDia);
    }
  }
}
