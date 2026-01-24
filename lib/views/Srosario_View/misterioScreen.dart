import 'package:flutter/material.dart';

class Misterioscreen extends StatefulWidget {
  const Misterioscreen({super.key});

  @override
  State<Misterioscreen> createState() => _MisterioscreenState();
}

class _MisterioscreenState extends State<Misterioscreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: Text("hola mundo"),
      ),
    );
  }
}
