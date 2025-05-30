import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/MainApp.dart';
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
        home: Mainapp());
  }
}
