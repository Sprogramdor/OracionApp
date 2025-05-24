import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mi_app_oraciones/screens/evangelio.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert'; // Para UTF-8

import 'package:xml/xml.dart';

import '../models/evangelio.dart';

class EvengalioviewModel {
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

      final url =
          Uri.parse("https://www.vaticannews.va/es/evangelio-de-hoy.rss.xml");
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

    // Buscar el último <p> en el resto (para identificar inicio de la reflexión)
    final indexUltimoP = resto.lastIndexOf('<p>');

    if (indexUltimoP == -1 || indexUltimoP < 50) {
      // Si no hay <p> o es demasiado cerca del inicio, asumimos sin reflexión
      return EvangelioData(
        lecturaDelDia: lectura,
        santoEvangelio: resto,
        reflexion: '',
      );
    }

    final evangelio = resto.substring(0, indexUltimoP);
    final reflexion = resto.substring(indexUltimoP);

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

  Future<void> inicializarEvangelio() async {
    final prefs = PreferencesViewModel();
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    final savedFecha = prefs.obtenerPreferencia('fechaSave');
    final evengaliosaved = prefs.obtenerPreferencia('data_evangelio');
    final lecturasaved = prefs.obtenerPreferencia('data_lectura');

    if (savedFecha == today && evengaliosaved != null && lecturasaved != null) {
      print('Entre a la verficacion y cargar de objeto');
      print(lecturasaved.length);
      // Cargar local
      evangelio = EvangelioData(
          lecturaDelDia: lecturasaved,
          santoEvangelio: evengaliosaved,
          reflexion: 'reflexion');

      isLoading = false;
      //evangelio = Evangelio.fromJson(jsonData);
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
