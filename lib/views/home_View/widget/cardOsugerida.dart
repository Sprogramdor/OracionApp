import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

class Cardosugerida extends StatefulWidget {
  const Cardosugerida({super.key});

  @override
  State<Cardosugerida> createState() => _CardosugeridaState();
}

class _CardosugeridaState extends State<Cardosugerida> {
  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.all(16),
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
            color: const Color.fromARGB(255, 255, 255, 255),
            borderRadius: BorderRadius.circular(16),
            border: BoxBorder.all(
                style: BorderStyle.solid, color: AppColors.inactive, width: 2)),
        child: const Stack(
          children: [
            Positioned.fill(
                left: 5,
                top: 35,
                child: Text(
                  maxLines: 2,
                  "Nombre de la Oración Nombre de la Oración Nombre de la Oración",
                  style: TextStyle(
                    fontSize: 16,
                  ),
                )),
            Positioned(
                top: 3,
                right: 10,
                child: Row(
                  children: [
                    Icon(
                      Icons.alarm,
                      size: 20,
                      color: AppColors.inactivedColor,
                    ),
                    SizedBox(
                      width: 2,
                    ),
                    Text("15:00 PM")
                  ],
                ))
          ],
        ));
  }
}
