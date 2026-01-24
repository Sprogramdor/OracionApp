import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

class Cardcalendar extends StatefulWidget {
  const Cardcalendar({super.key});

  @override
  State<Cardcalendar> createState() => _CardcalendarState();
}

class _CardcalendarState extends State<Cardcalendar> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {},
        child: Container(
          decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(15)),
          height: 190,
          width: 150, //150
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                  padding: EdgeInsetsGeometry.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.calendar_month,
                        size: 53,
                      ),
                      Spacer(),
                      Text(
                        "5 Eventos Disponibles este Mes", //Sin Eventos por ahora
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 17,
                        ),
                      ),
                    ],
                  )),
              Positioned(
                  top: -2,
                  right: -7,
                  child: Container(
                    height: 20,
                    width: 20,
                    decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(60)),
                  )),
            ],
          ),
        ));
  }
}
