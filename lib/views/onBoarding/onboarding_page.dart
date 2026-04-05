import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:mi_app_oraciones/MainApp.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return IntroductionScreen(
      // 1. Configuración de las páginas
      pages: [
        PageViewModel(
          title: "Bienvenido a Paz y Bien",
          body:
              "Te acompañamos en tu camino de fe a través de nuestras herramientas de oración",
          image: _buildImage('anime3.gif', 170, 140, BoxFit.contain),
          decoration: _getPaginaStyle(35),
        ),
        PageViewModel(
          title: "Vida de Oración",
          body:
              "Encuentra el consuelo en la oración diaria. Accede a nuestra colección o guarda tus propias peticiones para tenerlas siempre a mano.",
          image: _buildImage('ob1.png', 300, 300, BoxFit.cover),
          decoration: _getPaginaStyle(65),
        ),
        PageViewModel(
          title: "Devoción al Rosario",
          body:
              "Vive los Misterios del Santo Rosario con una guía interactiva diseñada para acompañarte en tu momento de reflexión y paz.",
          image: _buildImage('ob3.png', 170, 280, BoxFit.fill),
          decoration: _getPaginaStyle(24),
        ),
        PageViewModel(
          title: "Alimento para el Alma",
          body:
              "Encuentra el Evangelio del día junto a reflexiones y frases seleccionadas para iluminar tu jornada con la luz de la Palabra.",
          image: _buildImage('ob4.png', 300, 330, BoxFit.cover),
          decoration: _getPaginaStyle(24),
        ),
        PageViewModel(
          title: "Camina con la Fe",
          body:
              "Mantente conectado con la liturgia. Conoce las celebraciones de la Iglesia y la vida de los santos que inspiran nuestro camino.",
          image: _buildImage('ob2.png', 200, 300, BoxFit.fill),
          decoration: _getPaginaStyle(24),
        ),
      ],

      next: CircleAvatar(
        radius: 25,
        backgroundColor: AppColors.primaryColor,
        child: const Icon(Icons.chevron_right, color: Colors.white, size: 26),
      ),
      nextStyle: TextButton.styleFrom(
        alignment: Alignment.center,
        backgroundColor: Colors.transparent,
        overlayColor: Colors.transparent,
      ),
      // 2. Acciones al terminar
      onDone: () => _finalizarOnboarding(context),
      onSkip: () => _finalizarOnboarding(context),
      globalBackgroundColor: Colors.white,
      // 3. Configuración de botones (Estética)
      showSkipButton: true,
      skip: const Text("Omitir",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),

      done: const Text("¡Empezar!",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

      // 4. Estilo de los puntos (Dots)
      dotsDecorator: DotsDecorator(
        size: const Size.square(10.0),
        activeSize: const Size(20.0, 10.0),
        activeColor: AppColors.primaryColor,
        color: Colors.black26,
        spacing: const EdgeInsets.symmetric(horizontal: 3.0),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25.0),
        ),
      ),
    );
  }

  // Widget auxiliar para las imágenes
  Widget _buildImage(String assetName, double hi, double we, BoxFit b) {
    return Image.asset(
      'assets/$assetName',
      width: we,
      height: hi,
      fit: b,
    );
  }

  // Estilo visual de las páginas
  PageDecoration _getPaginaStyle(double lt) {
    return PageDecoration(
      titleTextStyle: TextStyle(fontSize: 28.0, fontWeight: FontWeight.bold),
      bodyTextStyle:
          TextStyle(fontSize: 18.0, color: Color.fromARGB(255, 41, 41, 41)),
      imagePadding: EdgeInsets.fromLTRB(lt, 24, 24, 10),
      pageColor: Colors.white,
    );
  }

  void _finalizarOnboarding(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_visto', true); // Marcamos como visto

    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const Mainapp(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Configuramos una transición de desvanecimiento (Fade)
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          // Duración de la animación (500ms es el punto dulce)
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  void _irAlHome(BuildContext context) {
    // Aquí navegas a tu pantalla principal (Home)
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => Mainapp()));
  }
}
