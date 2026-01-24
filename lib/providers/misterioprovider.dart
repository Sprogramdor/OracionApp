import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/grupomisterio.dart';
import 'package:mi_app_oraciones/viewModel/RosarioViewModel.dart';

class MisterioProvider extends ChangeNotifier {
  final Rosarioviewmodel _repository = Rosarioviewmodel();

  List<GrupoMisterio> _misterios = [];
  bool _cargando = false;
  late GrupoMisterio misterioSelect;
  // Getters para proteger la información
  List<GrupoMisterio> get misterios => _misterios;
  bool get cargando => _cargando;

  // Lógica para obtener el misterio según el día
  GrupoMisterio? get misterioDeHoy {
    if (_misterios.isEmpty) return null;
    // Aquí pondrías tu lógica de obtenerMisterioDelDia()
    // Por ahora retornamos el primero como ejemplo
    return _misterios[0];
  }

  set defmisterioselect(GrupoMisterio gm) {
    misterioSelect = gm;
    notifyListeners();
  }

  GrupoMisterio get misterioNow {
    return misterioSelect;
  }

  Future<void> inicializar2() async {
    _cargando = true;
    notifyListeners();

    _misterios = await _repository.obtenerTodosLosMisterios();

    print("Lista de misterios:  ${_misterios.length}");
    _cargando = false;
    notifyListeners();
  }

  Future<void> inicializar() async {
    _cargando = true;
    notifyListeners();

    // 1. Cargamos todos
    List<GrupoMisterio> todos = await _repository.obtenerTodosLosMisterios();

    // 2. Identificamos cuál toca hoy
    int hoy = DateTime.now().weekday; // 1 = Lunes, 7 = Domingo

    // 3. Reordenamos la lista
    // Movemos al principio el que coincida con el día actual
    todos.sort((a, b) {
      bool aEsHoy = _esMisterioDeHoy(a.dias, hoy);
      bool bEsHoy = _esMisterioDeHoy(b.dias, hoy);

      if (aEsHoy) return -1; // 'a' va primero
      if (bEsHoy) return 1; // 'b' va primero
      return 0;
    });

    _misterios = todos;
    print("Misterio en posición 0: ${_misterios[0].nombre}");

    _cargando = false;
    notifyListeners();
  }

  /// Función auxiliar para comparar el string del JSON con el día real
  bool _esMisterioDeHoy(String diasJson, int diaSemana) {
    final texto = diasJson.toLowerCase();

    switch (diaSemana) {
      case DateTime.monday:
        return texto.contains("lunes");
      case DateTime.tuesday:
        return texto.contains("martes");
      case DateTime.wednesday:
        return texto.contains("miércoles") || texto.contains("miercoles");
      case DateTime.thursday:
        return texto.contains("jueves");
      case DateTime.friday:
        return texto.contains("viernes");
      case DateTime.saturday:
        return texto.contains("sábado") || texto.contains("sabado");
      case DateTime.sunday:
        return texto.contains("domingo");
      default:
        return false;
    }
  }
}
