import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/models/eventos.dart';
import 'package:mi_app_oraciones/providers/eventosprovider.dart';
import 'package:mi_app_oraciones/providers/navegatorprovider.dart';
import 'package:mi_app_oraciones/providers/santosprovider.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:provider/provider.dart';

class Cardcalendar extends StatefulWidget {
  const Cardcalendar({super.key});

  @override
  State<Cardcalendar> createState() => _CardcalendarState();
}

bool bandera = false;
int day = 0;

String vercontenido(Eventosprovider ep) {
  if (ep.eventNowData != null) {
    bandera = true;
    day = ep.eventNowData!.dia;
    return "Hoy ${ep.eventNowData!.dia} ${ep.eventNowData!.mes} \n${ep.eventNowData!.titulo} ";
  } else {
    bandera = false;
    if (ep.eventNow.length > 0) {
      return "${ep.eventNow.length} Eventos Disponibles este Mes";
    } else {
      return "Sin Eventos por ahora";
    }
  }
}

class _CardcalendarState extends State<Cardcalendar> {
  @override
  Widget build(BuildContext context) {
    final lsp = context.watch<Eventosprovider>();

    return GestureDetector(
        onTap: () {
          Provider.of<NavigationProvider>(context, listen: false).cambiarTab(4);
        },
        child: Container(
          decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(15),
              border: BoxBorder.all(
                  style: BorderStyle.solid,
                  width: 2,
                  color: AppColors.inactive)),
          height: 190,
          width: 145, //150
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                  padding: EdgeInsetsGeometry.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!bandera && day == 0)
                        Icon(
                          Icons.calendar_month,
                          size: 53,
                        ),
                      if (bandera && day != 0) iconoCalendarioDinamico(day),
                      Spacer(),
                      Text(
                        maxLines: 3, // Limitas las líneas
                        overflow: TextOverflow.ellipsis,
                        vercontenido(lsp), //
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 17,
                        ),
                      ),
                    ],
                  )),
              if (!vercontenido(lsp).contains("Sin Eventos por ahora"))
                Positioned(
                    top: -2,
                    right: -4,
                    child: Container(
                      height: 12,
                      width: 12,
                      decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 245, 95, 85),
                          borderRadius: BorderRadius.circular(60)),
                    )),
              Positioned(
                  bottom: 15,
                  right: 1,
                  child: Icon(
                    Icons.chevron_right_outlined,
                    color: AppColors.primaryColor,
                  ))
            ],
          ),
        ));
  }

  Widget iconoCalendarioDinamico(int day) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // 1. El icono de base (el marco del calendario)
        const Icon(
          Icons
              .calendar_today, // O Icons.calendar_month para que sea más robusto
          size: 53,
          color: AppColors.primaryColor,
        ),

        // 2. El número del día
        Positioned(
          bottom:
              10, // Ajusta este valor según el tamaño del icono para centrar el número
          child: Text(
            day.toString(),
            style: TextStyle(
              fontSize: 16, // Tamaño pequeño para que quepa dentro
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
            ),
          ),
        ),
      ],
    );
  }
}
