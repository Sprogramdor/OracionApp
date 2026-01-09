import 'package:flutter/material.dart';
import 'package:mi_app_oraciones/utils/colors.dart';

class RosarioFAQ extends StatelessWidget {
  const RosarioFAQ({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildQuestion(
          "¿Por qué rezar el Rosario?",
          "Es una síntesis del Evangelio. Al rezarlo, meditamos los momentos más importantes de la vida de Jesús y María, permitiendo que sus enseñanzas transformen nuestro corazón.",
        ),
        _buildQuestion(
          "¿Es necesario rezarlo todo de una vez?",
          "No. Aunque lo ideal es el Rosario completo, puedes rezar un misterio (una decena) en diferentes momentos del día. Dios valora la constancia y el amor puesto en cada Avemaría.",
        ),
        _buildQuestion(
          "¿Qué hago si me distraigo mucho?",
          "La distracción es natural. No te desanimes ni te culpes; simplemente, al darte cuenta, vuelve suavemente tu mente al misterio que estás rezando. La intención de estar con Dios es lo que cuenta.",
        ),
        _buildQuestion("¿Es obligatorio rezarlo todos los días?",
            "No es una obligación que genera pecado, pero es una invitación amorosa para obtener paz y protección."),
        _buildQuestion(
          "¿Por qué se repite tanto el Avemaría?",
          "La repetición actúa como un mantra de paz que aquieta la mente. Mientras los labios pronuncian el saludo del Ángel, el corazón se sumerge en la contemplación de la vida de Cristo.",
        ),
      ],
    );
  }

  Widget _buildQuestion(String pregunta, String respuesta) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inactive, width: 3),
      ),
      child: ExpansionTile(
        collapsedIconColor: AppColors.primaryColor,
        //iconColor: AppColors.primaryColor,
        shape: const Border(), // Quita la línea que sale al expandir
        title: Text(
          pregunta,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              respuesta,
              textAlign: TextAlign.justify,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
