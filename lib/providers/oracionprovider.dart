import 'package:flutter/material.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:mi_app_oraciones/utils/funciones.dart';

import 'package:mi_app_oraciones/viewModel/OracionViewModel.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/oracion.dart';

class OracionProvider extends ChangeNotifier {
  /*List<Oracion> _oraciones = [];

  List<Oracion> get oraciones => _oraciones;

  void setOraciones(List<Oracion> nuevas) {
    _oraciones = nuevas;
    notifyListeners();
  }

  void actualizarOracion(Oracion oracionEditada) {
    final index = _oraciones.indexWhere((o) => o.uid == oracionEditada.uid);
    if (index != -1) {
      _oraciones[index] = oracionEditada;
      notifyListeners();
    }
    print(oracionEditada.titulo);
  }*/

  List<Oracion> _oraciones = [];
  List<Oracion> get oraciones => _oraciones;
  int _filtro = 0;
  String _query = ''; // texto del buscador

  bool cargando = false;
  bool cargado = false;

  final viewModel = Oracionviewmodel();
  // Actualiza toda la lista
  void setOraciones(List<Oracion> nuevas) {
    _oraciones = nuevas;
    notifyListeners();
  }

  Future<void> cargarOraciones() async {
    cargando = true;
    cargado = false;
    notifyListeners();
    final locales = await viewModel.cargarOracionesDesdeArchivos2();

    // 2. Cargar desde internet (si hay internet)
    final online = await viewModel.cargarOracionesOnline3();

    // 3. Combinar ambas listas
    _oraciones = [
      ...locales,
      ...online,
    ];
    cargando = false;
    cargado = true;
    notifyListeners();
  }

  Future<void> descaOraciones() async {
    final prefs = await SharedPreferences.getInstance();

    await Funciones().verificarVersionYActualizar(viewModel, prefs);
    final oracionesLocal = prefs.getInt("oraciones_version") ?? 0;
    await viewModel.descargarOracionesoptmius(oracionesLocal);

    final ft = prefs.getInt("firsTimes") ?? 0;

    if (ft == 0) {
      await cargarOraciones();
      await prefs.setInt("firsTimes", 1);
    }

    notifyListeners();
  }

  Future<bool> addOracion(Oracion o, Delta contenidoDelta, bool bandera) async {
    bool br = await viewModel.guardarOracion(
        titulo: o.titulo,
        contenidoDelta: contenidoDelta,
        bandera: bandera,
        iduid: o.uid);
    await cargarOraciones();
    notifyListeners();
    return br;
  }

  void setFiltro(int f) {
    _filtro = f;
    notifyListeners();
  }

  void setQuery(String text) {
    _query = text.toLowerCase();
    notifyListeners();
  }

  Future<bool> eliminarOracion(String id) async {
    bool bandera = await viewModel.borrarOracionPorId(id);

    await cargarOraciones();
    notifyListeners();
    return bandera;
  }

  List<Oracion> get oracionesFiltradas {
    // 1 Filtrar según chip
    List<Oracion> lista = [];

    if (_filtro == 0) {
      lista = List.from(_oraciones);
    } else if (_filtro == 1) {
      lista = _oraciones.where((o) => o.load == false).toList();
    }

    // 2 Filtro del buscador
    if (_query.isNotEmpty) {
      lista =
          lista.where((o) => o.titulo.toLowerCase().contains(_query)).toList();
    }

    lista.sort(
        (a, b) => a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase()));

    return lista;
  }
}
