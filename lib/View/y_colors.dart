import 'package:material_ui/material_ui.dart';

/// Colores de Y definidos en la guía visual (Figma).
/// Los que cambian con el tema se piden con el contexto para que
/// funcionen en claro y en oscuro.
class YColors {
  static const Color azul = Color(0xFF2196F3);
  static const Color rosaLike = Color(0xFFF91880);

  static bool _oscuro(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color fondo(BuildContext context) =>
      _oscuro(context) ? const Color(0xFF000000) : const Color(0xFFFFFFFF);

  static Color texto(BuildContext context) =>
      _oscuro(context) ? const Color(0xFFE7E9EA) : const Color(0xFF0F1419);

  static Color secundario(BuildContext context) =>
      _oscuro(context) ? const Color(0xFF71767B) : const Color(0xFF536471);

  static Color divisor(BuildContext context) =>
      _oscuro(context) ? const Color(0xFF2F3336) : const Color(0xFFEFF3F4);
}
