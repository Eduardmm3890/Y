import 'package:material_ui/material_ui.dart';

/// Tema claro/oscuro (issue #31) e idioma (issue #32).
class SettingsController extends ChangeNotifier {
  static final SettingsController instance = SettingsController._();
  SettingsController._();

  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale; // null = mismo idioma que el sistema (por defecto)

  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;

  void cambiarTema(ThemeMode modo) {
    if (modo == _themeMode) return;
    _themeMode = modo;
    notifyListeners();
  }

  void cambiarIdioma(Locale? locale) {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
  }
}
