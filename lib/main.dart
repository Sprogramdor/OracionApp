import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:intl/date_symbol_data_local.dart';
import 'package:mi_app_oraciones/app.dart';
import 'package:mi_app_oraciones/models/frases.dart';
import 'package:mi_app_oraciones/providers/articulosprovider.dart';
import 'package:mi_app_oraciones/providers/eventosprovider.dart';
import 'package:mi_app_oraciones/providers/fontsprovider.dart';
import 'package:mi_app_oraciones/providers/frasesprovider.dart';
import 'package:mi_app_oraciones/providers/lecturamodeprovider.dart';
import 'package:mi_app_oraciones/providers/misterioprovider.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/providers/oracionprovider.dart';
import 'package:mi_app_oraciones/providers/santosprovider.dart';
import 'package:mi_app_oraciones/providers/ttsprovider.dart';
import 'package:mi_app_oraciones/services/notification_service.dart';

import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

// Cargamos las preferencias antes de lanzar la app
  final prefs = await SharedPreferences.getInstance();
  final bool yaVisto = prefs.getBool('onboarding_visto') ?? false;

  await Future.wait([
    initializeDateFormatting('es', null),
// Inicializamos el servicio de notificaciones
    NotificationService.init()
  ]);

// 2. Bloquea la orientación
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp, // Vertical normal
    DeviceOrientation.portraitDown, // Vertical invertido (opcional)
  ]).then((_) {
    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
              create: (_) => OracionProvider()..cargarOraciones()),
          ChangeNotifierProvider(create: (_) => FuenteProvider()),
          ChangeNotifierProvider(create: (_) => LecturaProvider()),
          ChangeNotifierProvider(create: (_) => Eventosprovider()),
          ChangeNotifierProvider(create: (_) => Santosprovider()),
          ChangeNotifierProvider(create: (_) => TtsProvider()),
          ChangeNotifierProvider(create: (_) => MisterioProvider()),
          ChangeNotifierProvider(create: (_) => NavigationProvider()),
          ChangeNotifierProvider(create: (_) => Articulosprovider()),
          ChangeNotifierProvider(create: (_) => Frasesprovider()),
        ],
        child: MyApp(mostrarOnboarding: !yaVisto),
      ),
    );
  });
}
