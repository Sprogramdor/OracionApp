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
  Color crux = AppColors.blackColor;
  Color stepnow = AppColors.blackColor;
  Color steps = AppColors.blackColor;
  Color stepOk = AppColors.blackColor;
  Color barraBotones = AppColors.whiteColor;
  bool esOscuro = false;

  void cambiarColor(int nuevo) {
    fontSize = nuevo;

    switch (nuevo) {
      case 1:
        colorselect = AppColors.calidoLectura;
        fontcolort = AppColors.blackColor;
        stepcolor = const Color.fromARGB(174, 128, 183, 222);
        tittlecolor = const Color.fromARGB(108, 177, 174, 174);
        switchkcolor = const Color.fromARGB(214, 96, 95, 95);
        fontcolortS = const Color.fromARGB(255, 255, 255, 255);
        crux = AppColors.blackColor;
        stepnow = AppColors.blackColor;
        steps = AppColors.blackColor;
        stepOk = AppColors.primaryColor;
        barraBotones = AppColors.whiteColor;
        esOscuro = false;
        break;
      case 2:
        colorselect = AppColors.backgroundColor;
        fontcolort = AppColors.blackColor;
        stepcolor = const Color.fromARGB(174, 128, 183, 222);
        tittlecolor = const Color.fromARGB(226, 255, 255, 255);
        switchkcolor = Colors.white;
        fontcolortS = AppColors.blackColor;
        crux = AppColors.blackColor;
        stepnow = AppColors.blackColor;
        steps = AppColors.blackColor;
        stepOk = AppColors.primaryColor;
        barraBotones = AppColors.whiteColor;
        esOscuro = false;
        break;
      case 3:
        barraBotones = AppColors.blackColor;
        esOscuro = true;
        colorselect = AppColors.negroLectura;
        fontcolort = Colors.white;
        stepcolor = const Color.fromARGB(174, 128, 183, 222);
        tittlecolor = AppColors.stepcolor1;
        switchkcolor =
            AppColors.whiteColor; // const Color.fromARGB(142, 10, 10, 10);
        fontcolortS =
            AppColors.blackColor; //const Color.fromARGB(255, 255, 255, 255);
        crux = AppColors.whiteColor;
        stepnow = AppColors.blackColor;
        steps = AppColors.blackColor;
        stepOk = const Color.fromARGB(255, 43, 144, 210);
        break;

      case 4:
        //modo oscuroooo
        barraBotones = AppColors.blackColor;
        esOscuro = true;

        break;

      case 5:
        //modo claro
        barraBotones = AppColors.whiteColor;
        esOscuro = false;

        break;
      default:
        colorselect = AppColors.backgroundColor;
        Color fontcolort = AppColors.blackColor;
    }

    notifyListeners();
  }
}
