import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

class LecturaProvider extends ChangeNotifier {
  int fontSize = 1;
  Color colorselect = AppColors.backgroundColor;
  Color fontcolort = AppColors.blackColor;

  void cambiarColor(int nuevo) {
    fontSize = nuevo;

    switch (nuevo) {
      case 1:
        colorselect = AppColors.calidoLectura;
        fontcolort = AppColors.blackColor;
        break;
      case 2:
        colorselect = AppColors.backgroundColor;
        fontcolort = AppColors.blackColor;
        break;
      case 3:
        colorselect = AppColors.negroLectura;
        fontcolort = Colors.white;

        break;
      default:
        colorselect = AppColors.backgroundColor;
        Color fontcolort = AppColors.blackColor;
    }

    notifyListeners();
  }
}
