import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:mi_app_oraciones/utils/funciones.dart';
import 'package:collection/collection.dart';
import 'package:mi_app_oraciones/viewModel/OracionViewModel.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/oracion.dart';

class OracionProvider extends ChangeNotifier {
  List<Oracion> _oraciones = [];
  List<Oracion> get oraciones => _oraciones;
  int _filtro = 0;
  String _query = ''; // texto del buscador

  bool cargando = false;
  bool cargado = false;

  Timer? _relojTimer;
  Oracion? _oracionSugerida;
  Oracion? get oracionSugerida => _oracionSugerida;
  Oracion? _oracionAtualizada;
  Oracion? get oracionAct => _oracionAtualizada;

  final viewModel = Oracionviewmodel();

// Lista específica para el flujo actual (ej: Oraciones Iniciales)
  List<Oracion> _flujoActual = [];
  List<Oracion> _flujoActualm = [];
  List<Oracion> _flujoActualf = [];

  List<Oracion> _horarioOracion = [];
  int _indiceActual = 0;
  int _step = 0;

  int get indiceActual => _indiceActual;
  Oracion get oracionActual => _flujoActual[_indiceActual];
  bool get esUltimaOracion => _indiceActual == _flujoActual.length - 1;

  static OracionProvider? _instance; // Referencia estática
  static OracionProvider get instance => _instance!;

  OracionProvider() {
    _instance = this; // Se guarda a sí mismo al nacer
    _iniciarReloj();
  }
  // Actualiza toda la lista
  void setOraciones(List<Oracion> nuevas) {
    _oraciones = nuevas;
    notifyListeners();
  }

  Future<void> cargarOraciones() async {
    print("ejecuntando carga de oracion 1");
    cargando = true;
    cargado = false;
    notifyListeners();
    final locales = await viewModel.cargarOracionesDesdeArchivos2();

    // 2. Cargar desde internet (si hay internet)
    final online = await viewModel.obtenerOracionesSeguros();

    // viewModel.cargarOracionesOnline3();

    // 3. Combinar ambas listas
    _oraciones = [
      ...locales,
      ...online,
    ];
    cargando = false;
    cargado = true;

    notifyListeners();
  }

  Future<void> operaciones() async {
    if (_oraciones.isNotEmpty) {
      print("ejecutando por llena la lista uwu");
      configurarFlujoInicial();
      configurarFlujomedio();
      configurarFlujofinal();

      configurhorario();
    } else {
      print("ejecutando por false uwu");
      cargarOraciones();

      configurarFlujoInicial();
      configurarFlujomedio();
      configurarFlujofinal();

      configurhorario();
    }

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
      print("ejecuta primer cargado con if FT ");
      await prefs.setInt("firsTimes", 1);
    }

    if (_oraciones.isEmpty) {
      await cargarOraciones();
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
    print("ejecuta addoracio y cargaroraciones");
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
    print("ejecuta eliminar coon cargar ");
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
    print("size de oraciones rosario i > ${listaR.length}");

    return listaR;
  }

  List<Oracion> get oracionesRosarioM {
    // 1 Filtrar según chip
    List<Oracion> listaR = [];

    listaR = _flujoActualm;
    print("size de oraciones Media i > ${listaR.length}");
    return listaR;
  }

  List<Oracion> get oracionesRosarioF {
    // 1 Filtrar según chip
    List<Oracion> listaR = [];

    listaR = _flujoActualf;

    return listaR;
  }

  List<Oracion> get oracionesconHoras {
    // 1 Filtrar según chip
    List<Oracion> listaR = [];

    listaR = _horarioOracion;

    return listaR;
  }

  List<Oracion> get todoRosario {
// 1 Filtrar según chip
    List<Oracion> listaR = [];

    listaR = _flujoActual;
    print("todo rosario sin if: ${listaR.length}");
    if (_step == 0) {
      listaR = _flujoActual;
      print("todo rosario step 0: ${listaR.length}");
    }
    if (_step >= 1 && _step <= 5) {
      listaR = _flujoActualm;
      print("todo rosario step 1 -5: ${listaR.length}");
    }
    if (_step > 5) {
      listaR = _flujoActualf;
      print("todo rosario step 6: ${listaR.length}");
    }

    return listaR;
  }

  void conflista(int step) {
    _step = step;
    notifyListeners();
  }

  Oracion getActual() {
    List<Oracion> listaR = todoRosario;

    Oracion o = listaR[0];
    return o;
  }

  void configurhorario() {
    _horarioOracion = _oraciones.where((o) => o.horario.isNotEmpty).toList();
    print("deberia haber :5 hay  ${_horarioOracion.length}");
    notifyListeners();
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

  void configurarFlujomedio() {
    _flujoActualm.insert(0, obtenerOracionid("s4")!);
    _flujoActualm.insert(1, obtenerOracionid("s5")!);
    _flujoActualm.insert(2, obtenerOracionid("s5")!);
    _flujoActualm.insert(3, obtenerOracionid("s5")!);
    _flujoActualm.insert(4, obtenerOracionid("s5")!);
    _flujoActualm.insert(5, obtenerOracionid("s5")!);
    _flujoActualm.insert(6, obtenerOracionid("s5")!);
    _flujoActualm.insert(7, obtenerOracionid("s5")!);
    _flujoActualm.insert(8, obtenerOracionid("s5")!);
    _flujoActualm.insert(9, obtenerOracionid("s5")!);
    _flujoActualm.insert(10, obtenerOracionid("s5")!);
    _flujoActualm.insert(11, obtenerOracionid("s7")!);
    _flujoActualm.insert(12, obtenerOracionid("s8")!);
    _flujoActualm.insert(13, obtenerOracionid("s6")!);
    _flujoActualm.insert(14, obtenerOracionid("s15")!);
    _indiceActual = 0;
    notifyListeners();
  }

  void configurarFlujofinal() {
    _flujoActualf.insert(0, obtenerOracionid("s9")!);
    _flujoActualf.insert(1, obtenerOracionid("s10")!);
    _flujoActualf.insert(2, obtenerOracionid("s11")!);
    _flujoActualf.insert(3, obtenerOracionid("s14")!);
    _flujoActualf.insert(4, obtenerOracionid("s12")!);
    _flujoActualf.insert(5, obtenerOracionid("oracion_SMA")!);
    _flujoActualf.insert(6, obtenerOracionid("s16")!);
    _flujoActualf.insert(7, obtenerOracionid("s13")!);

    _indiceActual = 0;
    notifyListeners();
  }

  void _iniciarReloj() {
    // Primera verificación al abrir
    verificarHora();

    // Verificación constante cada minuto
    _relojTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      verificarHora();
    });
  }

  void verificarHora() {
    final ahora = DateTime.now();
    final horaActual = ahora.hour;

    // Buscamos si alguna oración coincide con la HORA actual
    final Oracion? encontrada = oracionesconHoras.cast<Oracion?>().firstWhere(
      (o) {
        if (o == null) return false;
        final partes = o.horario.split(':');
        return int.parse(partes[0]) == horaActual;
      },
      orElse: () => null,
    );

    // Solo notificamos si la oración cambió para ahorrar recursos
    if (_oracionSugerida?.titulo != encontrada?.titulo) {
      _oracionSugerida = encontrada;
      notifyListeners(); // Esto redibuja la Card automáticamente
      print("Cambio de oración detectado: ${_oracionSugerida?.titulo}");
    }
  }

  @override
  void dispose() {
    _relojTimer?.cancel();
    super.dispose();
  }
}
