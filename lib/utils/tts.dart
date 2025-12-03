import 'package:flutter_tts/flutter_tts.dart';

class TTSManager {
  final FlutterTts tts = FlutterTts();
  bool ttsReady = false;
  Future<void> init() async {
    await tts.setSpeechRate(0.47);
    await tts.setVolume(1.0);
    await tts.setPitch(1.0);

    await _configurarIdioma();
  }

  Future<void> _configurarIdioma() async {
    // Lista ampliada de idiomas español
    List<String> posiblesIdiomas = [
      "es-ES",
      "es-MX",
      "es-US",
      "es-AR",
      "es-CO",
      "es-CL",
      "es-PE",
      "es-VE",
      "es-419",
      "es",
    ];

    for (String idioma in posiblesIdiomas) {
      try {
        bool disponible = await tts.isLanguageAvailable(idioma);
        if (disponible) {
          print("✔ Idioma encontrado: $idioma");
          await tts.setLanguage(idioma);
          return;
        }
      } catch (_) {}
    }

    // Si NO existe ninguno
    print("❌ Ningún idioma español disponible. Abriendo instalación...");
    // await tts.openInstallTtsEngine();
  }

  Future<void> speak(String texto) async {
    try {
      await tts.speak(texto);
    } catch (e) {
      print("❌ Error hablando: $e");
    }
  }

  Future<void> stop() async {
    await tts.stop();
  }
}
