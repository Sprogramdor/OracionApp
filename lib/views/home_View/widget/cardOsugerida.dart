import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/oracion.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/utils/transsic.dart';
import 'package:mi_app_oraciones/views/Oraciones_View/readOracion.dart';

class Cardosugerida extends StatefulWidget {
  final Oracion or;
  const Cardosugerida({super.key, required this.or});

  @override
  State<Cardosugerida> createState() => _CardosugeridaState();
}

class _CardosugeridaState extends State<Cardosugerida> {
  @override
  Widget build(BuildContext context) {
    final horario = widget.or.horario.split(":");
    return GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            AnimRoute.fade(page: Readoracion(or: widget.or)),
          );
        },
        child: Container(
            padding: EdgeInsets.all(16),
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 255, 255),
                borderRadius: BorderRadius.circular(16),
                border: BoxBorder.all(
                    style: BorderStyle.solid,
                    color: AppColors.inactive,
                    width: 2)),
            child: Stack(
              children: [
                Positioned.fill(
                    left: 5,
                    top: 35,
                    child: Text(
                      maxLines: 2,
                      widget.or.titulo,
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
                        Text(horario[0] + "H" + horario[1])
                      ],
                    ))
              ],
            )));
  }
}
