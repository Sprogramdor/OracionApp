import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

class Cardexplorar extends StatefulWidget {
  const Cardexplorar({super.key});

  @override
  State<Cardexplorar> createState() => _CardexplorarState();
}

class _CardexplorarState extends State<Cardexplorar> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {},
        child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.circular(15),
                border: BoxBorder.all(
                    style: BorderStyle.solid,
                    color: AppColors.inactive,
                    width: 2)),
            height: 190,
            width: 200, //250
            child: Stack(
              children: [
                Positioned.fill(
                    child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            width: 130,
                            child: Text(
                              "Ya rezaste el Santo Rosario Hoy?",
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.bold),
                            )),
                        Spacer(),
                        Text(
                          "Ver Misterio",
                          style: TextStyle(fontSize: 16),
                        )
                      ],
                    ),
                  ],
                )),
                Positioned(
                    top: 5,
                    right: -2,
                    child: Image.asset(
                      'assets/rosario.png',
                      color: const Color.fromARGB(255, 255, 255, 255)
                          .withOpacity(0.1),
                      colorBlendMode: BlendMode.dstATop,
                      width: 150,
                      height: 160,
                      fit: BoxFit.contain,
                    )),
                Positioned(
                    bottom: 5,
                    right: -2,
                    child: Icon(
                      Icons.chevron_right_outlined,
                      color: AppColors.primaryColor,
                    ))
              ],
            )));
  }
}
