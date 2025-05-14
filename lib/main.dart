import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/screens/config.dart';
import 'package:mi_app_oraciones/screens/evangelio.dart';
import 'package:mi_app_oraciones/screens/eventos.dart';
import 'package:mi_app_oraciones/screens/home.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int pagindex = 0;

  List<Widget> _pags = [Home(), Evangelio(), Eventos(), Config()];
  List<String> titulos = ['Oraciones', 'Evangelio', 'Eventos', 'Configuracion'];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Material App',
      home: Scaffold(
        appBar: AppBar(
          title: Text(titulos[pagindex]),
          titleTextStyle: TextStyle(
              fontSize: 30, color: Colors.black, fontWeight: FontWeight.bold),
        ),
        body: _pags[pagindex],
        bottomNavigationBar: BottomNavigationBar(
            backgroundColor: Colors.white, // o el color que tú uses
            selectedItemColor: Colors.blueAccent, // color cuando está activo
            unselectedItemColor: Colors.grey, // color cuando no está activo
            onTap: (index) {
              setState(() {
                pagindex = index;
              });
            },
            currentIndex: pagindex,
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.book_fill), label: "oraciones"),
              BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.bubble_middle_bottom_fill),
                  label: "Evangelio"),
              BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.calendar_today), label: "Eventos"),
              BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.gear_alt_fill), label: "Perfil")
            ]),
      ),
    );
  }
}
