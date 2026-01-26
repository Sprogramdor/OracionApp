import 'package:flutter/material.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:intl/intl.dart';
import 'package:mi_app_oraciones/models/eventos.dart';
import 'package:mi_app_oraciones/utils/funciones.dart';
import 'package:mi_app_oraciones/viewModel/EventoViewModel.dart';

import 'package:mi_app_oraciones/viewModel/OracionViewModel.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/oracion.dart';

class Eventosprovider extends ChangeNotifier {
  List<Eventos> _eventos = [];
  List<Eventos> get oraciones => _eventos;
  int _filtro = 0;
  String _query = ''; // texto del buscador

  bool cargando = false;
  bool cargado = false;

  String mes = DateFormat.MMMM('es_ES').format(DateTime.now());
  int dia = DateTime.now().day;

  // Resultado: diciembre

  final viewModel = Eventoviewmodel();
  // Actualiza toda la lista
  void setOraciones(List<Eventos> nuevas) {
    _eventos = nuevas;
    notifyListeners();
  }

  Future<void> cargarOraciones() async {
    cargando = true;
    cargado = false;
    notifyListeners();

    // 2. Cargar desde internet (si hay internet)
    final online = await viewModel.cargarEventosOnline();
    print("MES:::" + mes);
    // 3. Combinar ambas listas
    _eventos = [
      ...online,
    ];
    cargando = false;
    cargado = true;
    notifyListeners();
  }

  Future<void> descaOraciones() async {
    final prefs = await SharedPreferences.getInstance();

    await Funciones().verificarVersionYActualizar(prefs);
    final oracionesLocal = prefs.getInt("eventos_version") ?? 0;
    await viewModel.descargarEventosoptmius(oracionesLocal);

    final ft = prefs.getInt("firsTimesE") ?? 0;
    await cargarOraciones();
    if (ft == 0) {
      await prefs.setInt("firsTimesE", 1);
    } else {
      print("no es mi primera vez uwu");
    }

    notifyListeners();
  }

  void setFiltro(int f) {
    _filtro = f;
    notifyListeners();
  }

  void setQuery(String text) {
    _query = text.toLowerCase();
    notifyListeners();
  }

  List<Eventos> get oracionesFiltradas {
    // 1 Filtrar según chip
    List<Eventos> lista = [];

    lista = _eventos
        .where((o) => o.mes.toLowerCase().contains(mes.toLowerCase()))
        .toList();

    // 2 Filtro del buscador
    if (_query.isNotEmpty) {
      lista = _eventos
          .where((o) => o.mes.toLowerCase().contains(_query.toLowerCase()))
          .toList();
      print(_query);
    }

    lista.sort((a, b) => a.dia.compareTo(b.dia));

    return lista;
  }

  List<Eventos> get eventNow {
    // 1 Filtrar según chip
    List<Eventos> lista = [];

    lista = _eventos
        .where((o) => o.mes.toLowerCase().contains(mes.toLowerCase()))
        .toList();

    return lista;
  }

// Cambiamos el tipo de retorno a Eventos? (con signo de interrogación)
  Eventos? get eventNowData {
    try {
      return _eventos.firstWhere(
        (o) => o.mes.toLowerCase().contains(mes.toLowerCase()) && o.dia == dia,
      );
    } catch (e) {
      return null; // Si no hay coincidencia, devuelve null en lugar de romper la app
    }
  }
}
