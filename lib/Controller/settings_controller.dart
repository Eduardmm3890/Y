import 'package:material_ui/material_ui.dart';

/// Tema claro/oscuro (issue #31).
class SettingsController extends ChangeNotifier {
  static final SettingsController instance = SettingsController._();
  SettingsController._();

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void cambiarTema(ThemeMode modo) {
    if (modo == _themeMode) return;
    _themeMode = modo;
    notifyListeners();
  }
}