import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mi_app_oraciones/utils/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:android_intent_plus/flag.dart' as intent_flags;

/*class TtsProvider extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();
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
       
       

        return;
      }

      // Si no hay cache -> comprobar ahora
    } catch (e) {
      debugPrint('TTS init error: $e');
    } finally {
      _initialized = true;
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
}
*/
class TtsProvider extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();

  bool _initialized = false;
  bool _hasSpanish = false;
  bool _reproduce = false;
  bool get initialized => _initialized;
  bool get hasSpanish => _hasSpanish;
  bool get reproduce => _reproduce;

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

  /// Inicializar TTS
  Future<void> init() async {
    if (_initialized) return;
    try {
      await _tts.setSpeechRate(0.55);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      _flutterTtsHandlers(); // 👈 activar callbacks

      // Detectar español de inmediato
      _hasSpanish = await _checkSpanishInstalled();
      notifyListeners();
    } catch (e) {
      debugPrint("TTS init error: $e");
    }

    print("inicie voz");
    _initialized = true;
    notifyListeners();
  }

  // Llamar cuando empieza a hablar
  void _setReproduce(bool value) {
    _reproduce = value;
    notifyListeners(); // 👈 IMPORTANTE!
  }

  /// Verifica si existe algún idioma español en el dispositivo
  Future<bool> _checkSpanishInstalled() async {
    for (final lang in _spanishVariants) {
      try {
        final ok = await _tts.isLanguageAvailable(lang);
        if (ok == true) {
          await _tts.setLanguage(lang);
          debugPrint("✔ TTS español encontrado: $lang");
          return true;
        }
      } catch (_) {}
    }

    debugPrint("❌ No hay voz en español instalada");
    return false;
  }

  /// Llamar antes de hablar
  Future<bool> promptInstallIfNeeded(BuildContext context) async {
    _hasSpanish = await _checkSpanishInstalled();
    notifyListeners();

    if (_hasSpanish) return true;

    final openSettings = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.backgroundColor,
        title: const Text("Activa la Lectura de Oraciones"),
        content: const Text(
            "Para que la aplicación pueda leer las oraciones, debes configurar el paquete de voz de tu teléfono. \n\nPulsa Ir a Accesibilidad y busca la opción '"
            'Texto a Voz'
            "' para activarlo."),
        actions: [
          TextButton(
            onPressed: () async {
              _hasSpanish = await _checkSpanishInstalled();
              notifyListeners();
              Navigator.pop(context, false);
            },
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            style: const ButtonStyle(
                textStyle:
                    WidgetStatePropertyAll(TextStyle(color: Colors.white))),
            onPressed: () async {
              // Detectar español de inmediato
              _hasSpanish = await _checkSpanishInstalled();
              notifyListeners();
              tryopenTtsSettings(context);
            },
            child: const Text("ir a Accesibilidad"),
          ),
        ],
      ),
    );

    return openSettings ?? false;
  }

  /// Hablar
  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;

    try {
      await _tts.stop(); // detener previo
      _setReproduce(true); // 👈 cambiar icono

      await _tts.speak(text);
    } catch (e) {
      debugPrint("TTS speak error: $e");
      _setReproduce(false);
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    _setReproduce(false); // 👈 volver al icono original SIEMPRE
  }

  _flutterTtsHandlers() {
    _tts.setCompletionHandler(() {
      _setReproduce(false);
    });

    _tts.setCancelHandler(() {
      _setReproduce(false);
    });

    _tts.setPauseHandler(() {
      _setReproduce(false);
    });

    _tts.setContinueHandler(() {
      // opcional, por si reanuda
      _setReproduce(true);
    });

    _tts.setErrorHandler((msg) {
      _setReproduce(false);
    });
  }

  Future<void> tryopenTtsSettings(BuildContext context) async {
    if (!Platform.isAndroid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Funciona solo en Android.')),
      );
      return;
    }

    const intent = AndroidIntent(
      action: 'android.settings.ACCESSIBILITY_SETTINGS',
      flags: <int>[
        intent_flags.Flag.FLAG_ACTIVITY_NEW_TASK,
      ],
    );

    try {
      await intent.launch();
    } catch (e) {
      print('Error al abrir TTS: $e');
      /*ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir TTS.')),*/
    }
  }
}
