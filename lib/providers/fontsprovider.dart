import 'package:flutter/material.dart';

class FuenteProvider extends ChangeNotifier {
  double fontSize = 16;
  double mediaQ = 1.2;

  void cambiarFuente(double nuevo) {
    fontSize = nuevo;

    switch (nuevo) {
      case 12:
        mediaQ = 1.0;
        break;
      case 16:
        mediaQ = 1.2;
        break;
      case 22:
        mediaQ = 1.6;
        break;
      case 26:
        mediaQ = 1.8;
        break;
      default:
        mediaQ = 1.2;
    }

    notifyListeners();
  }
}
