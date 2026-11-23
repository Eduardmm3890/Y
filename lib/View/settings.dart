import 'package:material_ui/material_ui.dart';
import 'package:y/l10n/app_localizations.dart';
import 'package:y/View/y_colors.dart';

/// Vista Configuración (issue padre). Por ahora solo visual:
/// cada fila se conectará a su issue después.
class Settings extends StatelessWidget {
  const Settings({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    Widget fila(IconData icono, String titulo, String descripcion) {
      return ListTile(
        leading: Icon(icono, color: YColors.secundario(context)),
        title: Text(titulo, style: TextStyle(color: YColors.texto(context))),
        subtitle: Text(
          descripcion,
          style: TextStyle(color: YColors.secundario(context)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: YColors.fondo(context),
      appBar: AppBar(
        backgroundColor: YColors.fondo(context),
        foregroundColor: YColors.texto(context),
        title: Text(l10n.configuracion),
      ),
      body: ListView(
        children: [
          // Issue #26
          fila(
            Icons.person_outline,
            l10n.editarPerfil,
            l10n.editarPerfilDescripcion,
          ),
          Divider(height: 1, color: YColors.divisor(context)),
          // Issue #32
          fila(
            Icons.language,
            l10n.idioma,
            l10n.idiomaDescripcion,
          ),
          Divider(height: 1, color: YColors.divisor(context)),
          // Issue #31
          fila(
            Icons.brightness_6_outlined,
            l10n.tema,
            l10n.temaDescripcion,
          ),
        ],
      ),
    );
  }
}