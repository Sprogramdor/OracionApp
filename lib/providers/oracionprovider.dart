import 'package:flutter/material.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:mi_app_oraciones/utils/funciones.dart';
import 'package:collection/collection.dart';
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

// Lista específica para el flujo actual (ej: Oraciones Iniciales)
  List<Oracion> _flujoActual = [];
  int _indiceActual = 0;

  int get indiceActual => _indiceActual;
  Oracion get oracionActual => _flujoActual[_indiceActual];
  bool get esUltimaOracion => _indiceActual == _flujoActual.length - 1;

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

    configurarFlujoInicial();
    notifyListeners();
  }

  Future<void> descaOraciones() async {
    final prefs = await SharedPreferences.getInstance();

    await Funciones().verificarVersionYActualizar(prefs);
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

  Oracion? obtenerOracionid(String uidBuscado) {
    for (var oracion in _oraciones) {
      if (oracion.uid == uidBuscado) {
        return oracion; // En cuanto lo encuentra, se sale y lo devuelve
      }
    }
    return null; // Si termina el ciclo y no encontró nada, devuelve nulo
  }

  List<Oracion> get oracionesRosario {
    // 1 Filtrar según chip
    List<Oracion> listaR = [];

    listaR = _flujoActual;

    return listaR;
  }

  void configurarFlujoInicial() {
    _flujoActual.insert(0, obtenerOracionid("s1")!);
    _flujoActual.insert(1, obtenerOracionid("s2")!);
    _flujoActual.insert(2, obtenerOracionid("s3")!);
    _flujoActual.insert(3, obtenerOracionid("s4")!);
    _flujoActual.insert(4, obtenerOracionid("s5")!);
    _indiceActual = 0;
    notifyListeners();
  }

  void siguiente(BuildContext context) {
    if (_indiceActual < _flujoActual.length - 1) {
      _indiceActual++;
      notifyListeners();
    } else {
      // 🚩 AQUÍ el truco: Si es la última, saltamos a la otra pantalla
      Navigator.pushReplacementNamed(context, '/misterios');
    }
  }

  void anterior() {
    if (_indiceActual > 0) {
      _indiceActual--;
      notifyListeners();
    }
  }
}
