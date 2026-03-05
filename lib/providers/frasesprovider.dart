import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/frases.dart';
import 'package:mi_app_oraciones/models/grupomisterio.dart';
import 'package:mi_app_oraciones/viewModel/FraseViewModel.dart';

class Frasesprovider extends ChangeNotifier {
  final Fraseviewmodel _repository = Fraseviewmodel();

  List<Frases> _misterios = [];
  bool _cargando = false;
  bool _cargado = false;
  late Frases misterioSelect;
  // Getters para proteger la información
  List<Frases> get frasess => _misterios;
  bool get cargando => _cargando;
  bool get cargado => _cargado;
  // Lógica para obtener el misterio según el día
  Frases? get misterioDeHoy {
    if (_misterios.isEmpty) return null;
    // Aquí pondrías tu lógica de obtenerMisterioDelDia()
    // Por ahora retornamos el primero como ejemplo
    return _misterios[0];
  }

  set defmisterioselect(Frases gm) {
    misterioSelect = gm;
    notifyListeners();
  }

  Frases get misterioNow {
    return misterioSelect;
  }

  Future<void> inicializar2() async {
    _cargando = true;
    notifyListeners();

    _misterios = await _repository.obtenerTodasFrases();
    _misterios.shuffle();
    if (_misterios.isNotEmpty) {
      _cargado = true;
    }

    print("Lista de frases :  ${_misterios.length}");
    _cargando = false;
    notifyListeners();
  }

  Future<void> inicializar() async {
    _cargando = true;
    notifyListeners();

    // 1. Cargamos todos
    List<Frases> todos = await _repository.obtenerTodasFrases();

    _misterios = todos;
    _misterios.shuffle();
    print("Lista de frases :  ${_misterios.length}");
    ;
    if (_misterios.isNotEmpty) {
      _cargado = true;
    }
    _cargando = false;
    notifyListeners();
  }

  /// Función auxiliar para comparar el string del JSON con el día real
}
