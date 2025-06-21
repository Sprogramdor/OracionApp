import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/translations.dart'
    show
        FlutterQuillLocalizations,
        GlobalCupertinoLocalizations,
        GlobalMaterialLocalizations,
        GlobalWidgetsLocalizations;
import 'package:mi_app_oraciones/MainApp.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/oraciones_View/newOracion.dart';

import 'screens/config.dart';
import 'screens/evangelio.dart';
import 'screens/eventos.dart';
import 'screens/home.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Material App',
        initialRoute: '/',
        routes: {
          '/Noracion': (context) => Neworacion(),
        },
        onGenerateRoute: (settings) {
          //Manejo de error en rutas
          return MaterialPageRoute(builder: (context) => Home());
        },
        locale: const Locale('es'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          FlutterQuillLocalizations.delegate, // ✅ necesario
        ],
        supportedLocales: FlutterQuillLocalizations.supportedLocales,
        home: Mainapp(),
        theme: ThemeData(
          textSelectionTheme: TextSelectionThemeData(
              cursorColor: Colors.black, // 👈 cursor
              selectionColor: const Color.fromARGB(
                  83, 241, 192, 146), // 👈 color al seleccionar texto
              selectionHandleColor: AppColors.primaryColor),
          primaryColor: AppColors.primaryColor,
          elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor)),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: AppColors.primaryColor,
                width: 2.0,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey), // sin foco
            ),
            //labelStyle: TextStyle(color: AppColors.primaryColor),
            floatingLabelStyle: TextStyle(color: AppColors.primaryColor),
            focusColor: AppColors.primaryColor,
          ),
          dropdownMenuTheme: const DropdownMenuThemeData(
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white, // 👈 Fondo del campo desplegable
            ),
          ),
          canvasColor: Colors.white,
        ));
  }
}
