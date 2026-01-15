import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

class LecturaProvider extends ChangeNotifier {
  int fontSize = 2;
  Color colorselect = AppColors.backgroundColor;
  Color fontcolort = AppColors.blackColor;
  Color stepcolor = AppColors.stepcolor1;
  Color tittlecolor = AppColors.stepcolor1;
  Color switchkcolor = AppColors.stepcolor1;
  Color fontcolortS = AppColors.blackColor;
  void cambiarColor(int nuevo) {
    fontSize = nuevo;

    switch (nuevo) {
      case 1:
        colorselect = AppColors.calidoLectura;
        fontcolort = AppColors.blackColor;
        stepcolor = AppColors.stepcolor1;
        tittlecolor = const Color.fromARGB(108, 177, 174, 174);
        switchkcolor = const Color.fromARGB(214, 96, 95, 95);
        fontcolortS = const Color.fromARGB(255, 255, 255, 255);
        break;
      case 2:
        colorselect = AppColors.backgroundColor;
        fontcolort = AppColors.blackColor;
        stepcolor = AppColors.stepcolor2;
        tittlecolor = const Color.fromARGB(226, 255, 255, 255);
        switchkcolor = const Color.fromARGB(185, 14, 124, 198);
        fontcolortS = AppColors.whiteColor;
        break;
      case 3:
        colorselect = AppColors.negroLectura;
        fontcolort = Colors.white;
        stepcolor = AppColors.stepcolor1;
        tittlecolor = AppColors.stepcolor1;
        switchkcolor =
            AppColors.whiteColor; // const Color.fromARGB(142, 10, 10, 10);
        fontcolortS =
            AppColors.blackColor; //const Color.fromARGB(255, 255, 255, 255);
        break;
      default:
        colorselect = AppColors.backgroundColor;
        Color fontcolort = AppColors.blackColor;
    }

    notifyListeners();
  }
}
