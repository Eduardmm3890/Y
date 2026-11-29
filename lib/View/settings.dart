import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/settings_controller.dart';
import 'package:y/l10n/app_localizations.dart';
import 'package:y/View/edit_profile.dart';
import 'package:y/View/y_colors.dart';

/// Vista Configuración (issue padre).
/// Tema (#31), Idioma (#32) y Editar perfil (#26) ya funcionan.
class Settings extends StatelessWidget {
  const Settings({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: SettingsController.instance,
      builder: (context, _) {
        Widget fila(
          IconData icono,
          String titulo,
          String descripcion, {
          VoidCallback? onTap,
        }) {
          return ListTile(
            leading: Icon(icono, color: YColors.secundario(context)),
            title: Text(
              titulo,
              style: TextStyle(color: YColors.texto(context)),
            ),
            subtitle: Text(
              descripcion,
              style: TextStyle(color: YColors.secundario(context)),
            ),
            onTap: onTap,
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
                onTap: () => _editarPerfil(context),
              ),
              Divider(height: 1, color: YColors.divisor(context)),
              // Issue #32
              fila(
                Icons.language,
                l10n.idioma,
                _nombreIdioma(l10n, SettingsController.instance.locale),
                onTap: () => _elegirIdioma(context),
              ),
              Divider(height: 1, color: YColors.divisor(context)),
              // Issue #31
              fila(
                Icons.brightness_6_outlined,
                l10n.tema,
                _nombreTema(l10n, SettingsController.instance.themeMode),
                onTap: () => _elegirTema(context),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Abre Editar perfil (#26) y avisa si se guardaron cambios.
Future<void> _editarPerfil(BuildContext context) async {
  final guardado = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (context) => const EditProfile()),
  );
  if (guardado == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.perfilActualizado)),
    );
  }
}

/// Texto del tema actual, para mostrarlo en la fila.
String _nombreTema(AppLocalizations l10n, ThemeMode modo) {
  switch (modo) {
    case ThemeMode.light:
      return l10n.temaClaro;
    case ThemeMode.dark:
      return l10n.temaOscuro;
    case ThemeMode.system:
      return l10n.temaSistema;
  }
}

/// Diálogo con las tres opciones de tema.
void _elegirTema(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;

  Widget opcion(String texto, ThemeMode modo) {
    final ajustes = SettingsController.instance;
    return ListTile(
      title: Text(texto),
      trailing: ajustes.themeMode == modo
          ? const Icon(Icons.check, color: YColors.azul)
          : null,
      onTap: () => ajustes.cambiarTema(modo),
    );
  }

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.tema),
      content: ListenableBuilder(
        listenable: SettingsController.instance,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            opcion(l10n.temaClaro, ThemeMode.light),
            opcion(l10n.temaOscuro, ThemeMode.dark),
            opcion(l10n.temaSistema, ThemeMode.system),
          ],
        ),
      ),
    ),
  );
}

/// Nombre del idioma actual, para mostrarlo en la fila.
String _nombreIdioma(AppLocalizations l10n, Locale? locale) {
  if (locale == null) {
    return l10n.temaSistema;
  }
  return locale.languageCode == 'en' ? 'English' : 'Español';
}

/// Diálogo con las opciones de idioma (Español, English y Sistema).
void _elegirIdioma(BuildContext context) {
  Widget opcion(String texto, Locale? nuevoLocale) {
    final ajustes = SettingsController.instance;
    return ListTile(
      title: Text(texto),
      trailing: ajustes.locale?.languageCode == nuevoLocale?.languageCode
          ? const Icon(Icons.check, color: YColors.azul)
          : null,
      onTap: () => ajustes.cambiarIdioma(nuevoLocale),
    );
  }

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(AppLocalizations.of(context)!.idioma),
      content: ListenableBuilder(
        listenable: SettingsController.instance,
        builder: (context, _) {
          final l10n = AppLocalizations.of(context)!;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              opcion(l10n.idiomaEspanol, const Locale('es')),
              opcion(l10n.idiomaIngles, const Locale('en')),
              opcion(l10n.idiomaSistema, null),
            ],
          );
        },
      ),
    ),
  );
}