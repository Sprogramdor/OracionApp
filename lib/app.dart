import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
/*import 'package:flutter_quill/translations.dart'
    show
        FlutterQuillLocalizations,
        GlobalCupertinoLocalizations,
        GlobalMaterialLocalizations,
        GlobalWidgetsLocalizations;*/
import 'package:mi_app_oraciones/MainApp.dart';
import 'package:mi_app_oraciones/providers/lecturamodeprovider.dart';
import 'package:mi_app_oraciones/screens/eventos.dart';
import 'package:mi_app_oraciones/screens/inicio.dart';
import 'package:mi_app_oraciones/screens/srosario.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/onBoarding/onboarding_page.dart';
import 'package:mi_app_oraciones/views/oraciones_View/newOracion.dart';

import 'package:flutter_quill_extensions/flutter_quill_extensions.dart';
import 'package:provider/provider.dart';

import 'screens/Oraciones.dart';
import 'views/Oraciones_View/readOracion.dart';

class MyApp extends StatefulWidget {
  final bool mostrarOnboarding;

  const MyApp({super.key, required this.mostrarOnboarding});

  @override
  State<MyApp> createState() => _MyAppState();
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return Consumer<LecturaProvider>(
      builder: (context, provider, child) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
            systemNavigationBarColor:
                provider.barraBotones, // El valor por defecto
            systemNavigationBarIconBrightness:
                provider.esOscuro ? Brightness.light : Brightness.dark,
            statusBarColor: Colors.transparent,
          ));
        });

        return MaterialApp(
            navigatorKey:
                navigatorKey, // <--- Ahora el navigatorKey tiene el contexto
            debugShowCheckedModeBanner: false,
            title: 'Paz y Bien',
            initialRoute: '/',
            routes: {
              '/evento': (context) => const Eventos(),
              '/Noracion': (context) => const Neworacion(
                    edit: false,
                  ),
              '/Roracion': (context) => Readoracion(
                    or: null,
                  )
            },
            onGenerateRoute: (settings) {
              //Manejo de error en rutas
              return MaterialPageRoute(builder: (context) => const Home());
            },
            locale: const Locale('es'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              FlutterQuillLocalizations.delegate,
            ],
            /* localizationsDelegates:  [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
         // FlutterQuillLocalizations.delegate, // ✅ necesario
        ],*/
            supportedLocales: FlutterQuillLocalizations.supportedLocales,
            home: widget.mostrarOnboarding
                ? const OnboardingPage()
                : const Mainapp(),
            theme: ThemeData(
              textTheme: const TextTheme(),
              textSelectionTheme: const TextSelectionThemeData(
                  cursorColor: AppColors.primaryColor, // 👈 cursor
                  selectionColor: Color.fromARGB(
                      255, 171, 214, 243), // 👈 color al seleccionar texto
                  selectionHandleColor: AppColors.primaryColor),
              primaryColor: AppColors.primaryColor,
              elevatedButtonTheme: ElevatedButtonThemeData(
                  style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                          color: Color.fromARGB(255, 255, 255, 255)),
                      backgroundColor: AppColors.primaryColor)),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryColor, // texto
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.primaryColor,
                    width: 2.0,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.grey), // sin foco
                ),
                //labelStyle: TextStyle(color: AppColors.primaryColor),
                floatingLabelStyle:
                    const TextStyle(color: AppColors.primaryColor),
                focusColor: AppColors.primaryColor,
              ),
            ));
      },
    );
  }
}
