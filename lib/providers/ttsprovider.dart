import 'package:flutter/material.dart';

class TtsProvider extends ChangeNotifier {
  /*final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool _hasSpanish = false;
  bool get hasSpanish => _hasSpanish;
  bool get initialized => _initialized;

  // Lista de variantes de español a probar
  static const List<String> _spanishVariants = [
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

  // Inicializar (llamar desde el init del app)
  Future<void> init() async {
    if (_initialized) return;
    try {
      // Opcionales: configurar parámetros por defecto
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);

      // Revisar cache primero
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getBool('tts_hasSpanish');
      if (cached != null) {
        _hasSpanish = cached;
        _initialized = true;
        notifyListeners();
        // aún así puedes intentar comprobar en background para actualizar cache
        _checkSpanishInBackground();
        return;
      }

      // Si no hay cache -> comprobar ahora
      await _checkSpanishAndCache();
    } catch (e) {
      debugPrint('TTS init error: $e');
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  // Fuerza la comprobación y guarda en cache
  Future<void> _checkSpanishAndCache() async {
    final prefs = await SharedPreferences.getInstance();
    final found = await _findAvailableSpanish();
    _hasSpanish = found;
    await prefs.setBool('tts_hasSpanish', found);
  }

  // Comprobación en background (no bloqueante)
  Future<void> _checkSpanishInBackground() async {
    final found = await _findAvailableSpanish();
    if (found != _hasSpanish) {
      _hasSpanish = found;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('tts_hasSpanish', found);
      notifyListeners();
    }
  }

  // Intenta cada variante y setea el idioma si encuentra uno
  Future<bool> _findAvailableSpanish() async {
    for (final lang in _spanishVariants) {
      try {
        final available = await _tts.isLanguageAvailable(lang);
        if (available == true) {
          await _tts.setLanguage(lang);
          debugPrint('TTS: using language $lang');
          return true;
        }
      } catch (_) {
        // ignora y sigue
      }
    }
    debugPrint('TTS: no spanish language found');
    return false;
  }

  // Abrir ajustes TTS (Android). En iOS mostrar dialog (no existe pantalla pública).
  Future<void> openTtsSettings(BuildContext context) async {
    if (Platform.isAndroid) {
      final intent = AndroidIntent(action: 'android.settings.TTS_SETTINGS');
      try {
        await intent.launch();
      } catch (e) {
        debugPrint('openTtsSettings error: $e');
        _showInstructionsDialog(context);
      }
    } else {
      _showInstructionsDialog(context, ios: true);
    }
  }

  void _showInstructionsDialog(BuildContext context, {bool ios = false}) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Configurar voz'),
        content: Text(ios
            ? 'En iOS, ve a Ajustes → General → Accesibilidad → Contenido hablado y descarga/activa una voz en español.'
            : 'Abre Ajustes → Texto a voz (o instala Google Text-to-Speech) y descarga una voz en español.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido')),
        ],
      ),
    );
  }

  // Llamar antes de hablar: si no hay español, muestra popup y sugiere instalar
  Future<bool> promptInstallIfNeeded(BuildContext context) async {
    if (_hasSpanish) return true; // todo ok

    // Mostrar popup claro y amigable
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Voz en español no encontrada'),
        content: const Text(
          'Para que la app lea las oraciones correctamente necesitas instalar una voz en español en tu dispositivo. '
          '¿Quieres abrir los ajustes ahora?',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Configurar')),
        ],
      ),
    );

    final open = result == true;
    if (open) {
      await openTtsSettings(context);
      // cuando regrese, re-check (no bloqueante)
      _checkSpanishInBackground();
    }
    return false;
  }

  // Hablar (asegúrate de llamar promptInstallIfNeeded antes si no confías en hasSpanish)
  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS speak error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  // Permite forzar recheck y limpiar cache si lo deseas
  Future<void> forceRecheck() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('tts_hasSpanish');
    await _checkSpanishAndCache();
    notifyListeners();
  }*/
}
