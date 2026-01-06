import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:mi_app_oraciones/models/eventos.dart';
import 'package:mi_app_oraciones/models/santo.dart';
import 'package:mi_app_oraciones/utils/funciones.dart';
import 'package:mi_app_oraciones/viewModel/EventoViewModel.dart';
import 'package:mi_app_oraciones/viewModel/SantoViewModel.dart';

import 'package:shared_preferences/shared_preferences.dart';

class Santosprovider extends ChangeNotifier {
  List<Santos> _eventos = [];
  List<Santos> get oraciones => _eventos;
  int _filtro = 0;
  String _query = ''; // texto del buscador

  bool cargando = false;
  bool cargado = false;

  //String mes = DateFormat.MMMM('es_ES').format(DateTime.now());

  int mes = DateTime.now().month;
  int dia = DateTime.now().day; // 1 - 31
  // Resultado: diciembre

  final viewModel = Santoviewmodel();
  // Actualiza toda la lista
  void setOraciones(List<Santos> nuevas) {
    _eventos = nuevas;
    notifyListeners();
  }

  Future<void> cargarOraciones() async {
    cargando = true;
    cargado = false;
    notifyListeners();

    // 2. Cargar desde internet (si hay internet)
    final online = await viewModel.cargarEventosOnline();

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
    final oracionesLocal = prefs.getInt("santos_version") ?? 0;
    await viewModel.descargarEventosoptmius(oracionesLocal);

    final ft = prefs.getInt("firsTimesS") ?? 0;
    await cargarOraciones();
    if (ft == 0) {
      await prefs.setInt("firsTimesS", 1);
      print("--- mi primera vez uwu");
    } else {
      print("no es mi primera vez uwu");
    }

    notifyListeners();
  }

  List<Santos> get oracionesFiltradas {
    // 1 Filtrar según chip
    List<Santos> lista = [];

    lista = _eventos.where((o) => o.mes == mes && o.dia == dia).toList();

    return lista;
  }
}
