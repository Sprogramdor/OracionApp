import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mi_app_oraciones/app.dart';
import 'package:mi_app_oraciones/screens/config.dart';
import 'package:mi_app_oraciones/screens/evangelio.dart';
import 'package:mi_app_oraciones/screens/eventos.dart';
import 'package:mi_app_oraciones/screens/home.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';

void main() async {
  // Asegura que todo esté inicializado antes de que comience la aplicación
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting(
      'es', null); // Inicializa la localización para español

  await PreferencesViewModel().init();
  runApp(const MyApp());
}
