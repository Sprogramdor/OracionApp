import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:mi_app_oraciones/models/articulo.dart';
import 'package:mi_app_oraciones/models/eventos.dart';
import 'package:mi_app_oraciones/models/santo.dart';
import 'package:mi_app_oraciones/utils/funciones.dart';
import 'package:mi_app_oraciones/viewModel/ArticuloViewModel.dart';
import 'package:mi_app_oraciones/viewModel/EventoViewModel.dart';
import 'package:mi_app_oraciones/viewModel/SantoViewModel.dart';

import 'package:shared_preferences/shared_preferences.dart';

class Articulosprovider extends ChangeNotifier {
  List<Articulo> _eventos = [];
  List<Articulo> get oraciones => _eventos;
  int _filtro = 0;
  String _query = ''; // texto del buscador

  bool cargando = false;
  bool cargado = false;

  //String mes = DateFormat.MMMM('es_ES').format(DateTime.now());

  int mes = DateTime.now().month;
  int dia = DateTime.now().day; // 1 - 31
  // Resultado: diciembre

  final viewModel = Articuloviewmodel();
  // Actualiza toda la lista
  void setOraciones(List<Articulo> nuevas) {
    _eventos = nuevas;
    notifyListeners();
  }

  Future<void> cargarOraciones() async {
    cargando = true;
    cargado = false;
    notifyListeners();

    // 2. Cargar desde internet (si hay internet)
    // final online = await viewModel.cargarEventosOnline();

    final online = await viewModel.obtenerEventosSeguros();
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
    final oracionesLocal = prefs.getInt("articulo_version") ?? 0;
    await viewModel.descargarEventosoptmius(oracionesLocal);

    final ft = prefs.getInt("firsTimesA") ?? 0;
    await cargarOraciones();
    if (ft == 0) {
      await prefs.setInt("firsTimesA", 1);
      print("--- mi primera vez uwu");
    } else {
      print("no es mi primera vez uwu");
    }

    notifyListeners();
  }

  List<Articulo> get oracionesFiltradas {
    // 1 Filtrar según chip
    List<Articulo> lista = [];

    lista = _eventos;

    return lista;
  }
}
