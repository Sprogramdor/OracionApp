import 'package:flutter/material.dart';

class FuenteProvider extends ChangeNotifier {
  double fontSize = 18;
  double mediaQ = 1.6;
  double sizeboxR = 50;
  bool oracionDiario = true;
  bool rosarioDiario = true;

  void cambiarFuente(double nuevo) {
    fontSize = nuevo;

    switch (nuevo) {
      case 16:
        mediaQ = 1.2;
        sizeboxR = 50;
        break;
      case 18:
        mediaQ = 1.8;
        sizeboxR = 90;
        break;
      case 22:
        mediaQ = 2;
        sizeboxR = 100;
        break;
      case 26:
        mediaQ = 2.4;
        sizeboxR = 120;
        break;
      default:
        mediaQ = 1.6;
        sizeboxR = 50;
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
