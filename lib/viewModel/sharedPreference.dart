import 'package:shared_preferences/shared_preferences.dart';

class PreferencesViewModel {
  // Singleton
  static final PreferencesViewModel _instance =
      PreferencesViewModel._internal();

  factory PreferencesViewModel() => _instance;

  PreferencesViewModel._internal();

  late SharedPreferences _prefs;
  final Map<String, dynamic> _cache = {}; // Cache en memoria
  String _currentUid = 'sinuser'; // UID del usuario actual

  /// Inicializar `SharedPreferences`
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _currentUid = _prefs.getString('currentUid') ?? 'sinuser';
    print("🔄 Inicializando PreferencesViewModel...");
    // Cargar preferencias en memoria
    for (String key in _prefs.getKeys()) {
      if (key.startsWith(_currentUid)) {
        _cache[key] = _prefs.get(key);
      }
    }
  }

  Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await init();
    }
  }

  /// Establecer el UID del usuario
  Future<void> establecerUid(String uid) async {
    _currentUid = uid;
    await _prefs.setString('currentUid', uid);
    _cache.clear(); // Limpiar el caché actual

    // Cargar las preferencias del nuevo UID
    for (String key in _prefs.getKeys()) {
      if (key.startsWith(uid)) {
        _cache[key] = _prefs.get(key);
      }
    }
  }

  /// Guardar una preferencia específica del usuario
  Future<void> guardarPreferencia(String clave, dynamic valor) async {
    String fullKey = '$_currentUid-$clave';
    _cache[fullKey] = valor;

    if (valor is bool) {
      await _prefs.setBool(fullKey, valor);
    } else if (valor is int) {
      await _prefs.setInt(fullKey, valor);
    } else if (valor is double) {
      await _prefs.setDouble(fullKey, valor);
    } else if (valor is String) {
      await _prefs.setString(fullKey, valor);
    } else if (valor is List<String>) {
      await _prefs.setStringList(fullKey, valor);
    } else {
      throw Exception("Tipo de dato no soportado: ${valor.runtimeType}");
    }
  }

  /// Obtener una preferencia específica del usuario
  T? obtenerPreferencia<T>(String clave) {
    String fullKey = '$_currentUid-$clave';
    return _cache[fullKey] as T?;
  }

  /// Eliminar una preferencia específica del usuario
  Future<void> eliminarPreferencia(String clave) async {
    String fullKey = '$_currentUid-$clave';
    _cache.remove(fullKey);
    await _prefs.remove(fullKey);
  }

  /// Cerrar sesión del usuario y borrar preferencias
  Future<void> cerrarSesion() async {
    for (String key in _prefs.getKeys()) {
      if (key.startsWith(_currentUid)) {
        await _prefs.remove(key);
      }
    }
    _cache.clear();
    await establecerUid('sinuser'); // Restablecer al usuario predeterminado
  }

  /// Incrementar contador de pulsaciones de un botón
  /*Future<void> incrementarContador(String buttonName) async {
    String key = 'buttonClicks-$buttonName';
    int currentCount = obtenerPreferencia<int>(key) ?? 0;
    await guardarPreferencia(key, currentCount + 1);
  }

  /// Obtener el contador de pulsaciones de un botón
  int obtenerContador(String buttonName) {
    String key = 'buttonClicks-$buttonName';
    return obtenerPreferencia<int>(key) ?? 0;
  }

  /// Restablecer el contador de pulsaciones de un botón
  Future<void> restablecerContador(String buttonName) async {
    String key = 'buttonClicks-$buttonName';
    await guardarPreferencia(key, 0);
  }*/
}
