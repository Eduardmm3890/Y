import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tema claro/oscuro (issue #31), idioma (issue #32) y
/// persistencia local de ambos (issue #33).
class SettingsController extends ChangeNotifier {
  static final SettingsController instance = SettingsController._();
  SettingsController._();

  // Claves con las que se guarda cada preferencia en el teléfono.
  static const String _claveTema = 'theme_mode';
  static const String _claveIdioma = 'locale';

  // Idiomas que la app soporta; evita aplicar un valor guardado inválido.
  static const List<String> _idiomasSoportados = ['es', 'en'];

  SharedPreferences? _prefs;

  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale; // null = mismo idioma que el sistema (por defecto)

  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;

  /// Lee las preferencias guardadas. Se llama una sola vez en main(),
  /// antes de runApp, para que la app arranque ya con el tema e idioma elegidos.
  Future<void> cargar() async {
    _prefs = await SharedPreferences.getInstance();

    final temaGuardado = _prefs!.getString(_claveTema);
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == temaGuardado,
      orElse: () => ThemeMode.system,
    );

    final idiomaGuardado = _prefs!.getString(_claveIdioma);
    _locale = _idiomasSoportados.contains(idiomaGuardado)
        ? Locale(idiomaGuardado!)
        : null;
  }

  void cambiarTema(ThemeMode modo) {
    if (modo == _themeMode) return;
    _themeMode = modo;
    _prefs?.setString(_claveTema, modo.name);
    notifyListeners();
  }

  void cambiarIdioma(Locale? locale) {
    if (locale == _locale) return;
    _locale = locale;
    if (locale == null) {
      // "Igual que el sistema": no se guarda nada.
      _prefs?.remove(_claveIdioma);
    } else {
      _prefs?.setString(_claveIdioma, locale.languageCode);
    }
    notifyListeners();
  }
}