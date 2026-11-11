import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/auth_controller.dart';
import 'package:y/app_config.dart';
import 'package:y/l10n/app_localizations.dart';
import 'package:y/View/auth_mensajes.dart';
import 'package:y/View/y_colors.dart';

/// Vista Registro (issue #41)
class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _Register();
}

class _Register extends State<Register> {
  final AuthController _auth = AuthController();
  final TextEditingController _usuario = TextEditingController();
  final TextEditingController _correo = TextEditingController();
  final TextEditingController _contrasena = TextEditingController();
  bool _cargando = false;

  @override
  void dispose() {
    _usuario.dispose();
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (_cargando) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() => _cargando = true);
    final resultado = await _auth.registerUser(
      _usuario.text,
      _correo.text,
      _contrasena.text,
    );
    if (!mounted) return;
    setState(() => _cargando = false);

    if (resultado == AuthResult.ok) {
      // main.dart cambia a HomePage al detectar la sesión;
      // aquí solo se cierra Registro para dejarla a la vista.
      Navigator.of(context).popUntil((ruta) => ruta.isFirst);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(resultado.texto(l10n))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: YColors.fondo(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  AppConfig.appName,
                  style: const TextStyle(fontSize: 24, color: YColors.azul),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                l10n.crearCuenta,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: YColors.texto(context),
                ),
              ),
              const SizedBox(height: 24),
              _Campo(
                controlador: _usuario,
                etiqueta: l10n.nombreUsuario,
                teclado: TextInputType.text,
              ),
              const SizedBox(height: 16),
              _Campo(
                controlador: _correo,
                etiqueta: l10n.correoElectronico,
                teclado: TextInputType.emailAddress,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.ayudaContrasena,
                style: TextStyle(
                  fontSize: 15,
                  color: YColors.secundario(context),
                ),
              ),
              const SizedBox(height: 8),
              _Campo(
                controlador: _contrasena,
                etiqueta: l10n.contrasena,
                teclado: TextInputType.visiblePassword,
                oculto: true,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _registrar,
                  style: FilledButton.styleFrom(
                    backgroundColor: YColors.azul,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: _cargando
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          l10n.registrarse,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Campo de texto con borde, igual para usuario, correo y contraseña.
class _Campo extends StatelessWidget {
  final TextEditingController controlador;
  final String etiqueta;
  final TextInputType teclado;
  final bool oculto;

  const _Campo({
    required this.controlador,
    required this.etiqueta,
    required this.teclado,
    this.oculto = false,
  });

  @override
  Widget build(BuildContext context) {
    final borde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(
        color: YColors.secundario(context).withValues(alpha: 0.5),
      ),
    );

    return TextField(
      controller: controlador,
      keyboardType: teclado,
      obscureText: oculto,
      cursorColor: YColors.azul,
      style: TextStyle(fontSize: 16, color: YColors.texto(context)),
      decoration: InputDecoration(
        hintText: etiqueta,
        hintStyle: TextStyle(color: YColors.secundario(context)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: borde,
        border: borde,
        focusedBorder: borde.copyWith(
          borderSide: const BorderSide(color: YColors.azul, width: 2),
        ),
      ),
    );
  }
}