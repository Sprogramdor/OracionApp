import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:intl/date_symbol_data_local.dart';
import 'package:mi_app_oraciones/app.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/providers/ttsprovider.dart';
import 'package:mi_app_oraciones/viewModel/sharedPreference.dart';
import 'package:provider/provider.dart';

/*void main() async {
  // Asegura que todo esté inicializado antes de que comience la aplicación
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting(
      'es', null); // Inicializa la localización para español

  await PreferencesViewModel().init();
  runApp(const MyApp());
}

*/
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es', null);
  await PreferencesViewModel().init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => OracionProvider()..cargarOraciones()),
        ChangeNotifierProvider(create: (_) => FuenteProvider()),
        ChangeNotifierProvider(create: (_) => TtsProvider()),
      ],
      child: const MyApp(),
    ),
  );
}
