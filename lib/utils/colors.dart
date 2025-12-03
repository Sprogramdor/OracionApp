import 'package:flutter/material.dart';

class AppColors {
  // Colores principales
  static const Color primaryColor =
      Color.fromARGB(255, 19, 139, 237); // Color primario
  static const Color secondaryColor =
      Color.fromARGB(255, 85, 139, 88); //Color(0xFF81C784); // Color secundario
  static const Color tertiaryColor = Color(0xFF5C65FF); // Color terciario
  static const Color backgroundColor = Color(0xFFF5F5F5); // Color de fondo
  static const Color bgPrimaryColor = Color(0xFF7454FF); // Color de fondo

  // Feedback
  static const Color successColor =
      Color.fromARGB(255, 15, 129, 19); // Color para éxito
  static const Color warningColor = Color(0xFFFB8C00); // Color para warning
  static const Color errorColor = Color(0xFFB00020); // Color para errores
  static const Color inactivedColor = Color(0xFF979797); // Color para inactivos

  static const Color inactive = Color(0xFFC8D8F1);
  static const Color active = Color.fromARGB(255, 235, 246, 251);
  // Colores neutros
  static const Color whiteColor = Color(0xFFFFFFFF); // Color blanco
  static const Color blackColor = Color(0xFF000000); // Color black

  // Colores de texto
  static const Color textColor = Color(0xFF000000); // Color de texto
  static const Color textTipColor = Color(0xFF525252);
  static const Color overlaydelete = Color.fromARGB(255, 255, 153, 153);

  // Colores de texto de feedback
  static const Color textSnack = Color(0xFFFFFFFF);
  static const Color textSnackWarning = Color(0xFFFFFFFF);
  static const Color textSnackError = Color(0xFFFFFFFF);
}
