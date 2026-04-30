import 'package:flutter/material.dart';

class NavigationProvider with ChangeNotifier {
  int _currentIndex = 0; // del buttonNavegation
  int _rIndex = 0;
  int _currentStep = 0;
  int _currentPaso = 0;
  bool _currentVa = false;
  String _titulo = "Oraciones iniciales";
  bool _tutorial = false;
  bool _tutorial2 = false;
  bool _tutorial3 = false;
  bool _prefSV = false;
  bool _tutorialreco = false;

  bool get tutorial => _tutorial;
  bool get tutorial2 => _tutorial2;
  bool get tutorial3 => _tutorial3;
  bool get tutorialreco => _tutorialreco;
  bool get prefSV => _prefSV;

  bool get currentVa => _currentVa;
  bool _misterioMostrado = false; // 👈 El control de "un solo uso"
  bool _controllervalue = false;
  int get currentIndex => _currentIndex;
  int get rIndex => _rIndex;
  String get titulo => _titulo;
  int get currentStepp => _currentStep;
  int get currentPaso => _currentPaso;
  bool get misterioMostrado => _misterioMostrado;
  bool get controllervalue => _controllervalue;

  void changeStep(int s) {
    _currentStep = s;
    notifyListeners();
  }

  void changeVa(bool s) {
    _currentVa = s;
    notifyListeners();
  }

  void changepreSV(bool s) {
    _prefSV = s;
    notifyListeners();
  }

  void changeTuto(bool s) {
    _tutorial = s;
    notifyListeners();
  }

  void changeTuto2(bool s) {
    _tutorial2 = s;
    notifyListeners();
  }

  void changeTuto3(bool s) {
    _tutorial3 = s;
    notifyListeners();
  }

  void changerecomens(bool s) {
    _tutorialreco = s;
    notifyListeners();
  }

  void changePaso(int s) {
    _currentPaso = s;
    notifyListeners();
  }

  void changeTitle(String s) {
    _titulo = s;
    notifyListeners();
  }

  void changeIndex(int s) {
    _rIndex = s;
    notifyListeners();
  }

  void changeController(bool s) {
    _controllervalue = s;
    notifyListeners();
  }

  void reset() {
    _currentStep = 0;
    notifyListeners();
  }

  void cambiarTab(int index) {
    _currentIndex = index;
    _misterioMostrado = true;
    notifyListeners();
  }

  // Función para cuando el usuario pulsa el botón especial en el Home
  void irAMisterioEspecial() {
    _currentIndex = 2; // Pestaña de misterios
    _misterioMostrado = false; // Reset para que el "Trigger" se active
    notifyListeners();
  }

  void marcarComoMostrado() {
    _misterioMostrado = true;

    // No siempre hace falta notifyListeners aquí si solo es para control interno
  }

  @override
  void dispose() {
    super.dispose();
    _currentPaso = 0;
    _currentStep = 0;
  }
}
