import 'package:flutter/material.dart';

class FuenteProvider extends ChangeNotifier {
  double fontSize = 18;
  double mediaQ = 1.6;

  bool oracionDiario = true;
  bool rosarioDiario = true;

  void cambiarFuente(double nuevo) {
    fontSize = nuevo;

    switch (nuevo) {
      case 16:
        mediaQ = 1.2;
        break;
      case 18:
        mediaQ = 1.8;
        break;
      case 22:
        mediaQ = 2;
        break;
      case 26:
        mediaQ = 2.4;
        break;
      default:
        mediaQ = 1.6;
    }

    notifyListeners();
  }

  void notificarOracion(bool v) {
    oracionDiario = v;
    print("notificaciones estan :${v} ");
    notifyListeners();
  }

  void notificarRosario(bool v) {
    rosarioDiario = v;
    print("notificaciones rosario estan :${v} ");
    notifyListeners();
  }
}
