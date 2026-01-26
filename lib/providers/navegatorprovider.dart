import 'package:flutter/material.dart';

/*class NavigationProvider with ChangeNotifier {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  void cambiarTab(int index) {
    _currentIndex = index;
    notifyListeners(); // Esto avisa a la app que debe redibujar el BottomBar y el Stack
  }
}*/
class NavigationProvider with ChangeNotifier {
  int _currentIndex = 0;
  bool _misterioMostrado = false; // 👈 El control de "un solo uso"

  int get currentIndex => _currentIndex;
  bool get misterioMostrado => _misterioMostrado;

  void cambiarTab(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  // Función para cuando el usuario pulsa el botón especial en el Home
  void irAMisterioEspecial() {
    _currentIndex = 3; // Pestaña de misterios
    _misterioMostrado = false; // Reset para que el "Trigger" se active
    notifyListeners();
  }

  void marcarComoMostrado() {
    _misterioMostrado = true;
    // No siempre hace falta notifyListeners aquí si solo es para control interno
  }
}
