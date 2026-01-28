import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/articulo.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:mi_app_oraciones/views/home_View/widget/Explorarview.dart';

class Cardexplorar extends StatefulWidget {
  final Articulo art;
  const Cardexplorar({super.key, required this.art});

  @override
  State<Cardexplorar> createState() => _CardexplorarState();
}

void _mostrarTodo(BuildContext context, Articulo e) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // OBLIGATORIO para DraggableScrollableSheet
    backgroundColor: Colors.transparent,
    builder: (context) => Explorarview(
      eve: e,
    ),
  );
}

class _CardexplorarState extends State<Cardexplorar> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          _mostrarTodo(context, widget.art);
        },
        child: Container(
            margin: EdgeInsets.all(5),
            // padding: EdgeInsets.all(16),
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
                  child: Opacity(
                    opacity: 0.3, // 0.1 es muy suave, 1.0 es total
                    child: Image.asset(
                      'assets/fcard1.png',
                      fit: BoxFit.cover, // Para que llene todo el cuadro
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                      //  color: AppColors.bgPrimaryColor,
                      margin: EdgeInsets.all(15),
                      width: 150,
                      child: Padding(
                          padding: EdgeInsetsGeometry.only(top: 16),
                          child: Text(
                            textAlign: TextAlign.left,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            widget.art.titulo,
                            style: TextStyle(
                              fontSize: 20,
                            ),
                          ))),
                ),
                /*   Positioned(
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
                    )),*/
                Positioned(
                    bottom: 5,
                    right: -3,
                    child: Icon(
                      size: 32,
                      Icons.chevron_right_outlined,
                      color: AppColors.primaryColor,
                    ))
              ],
            )));
  }
}
