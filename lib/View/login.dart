import 'package:material_ui/material_ui.dart';
import 'package:y/Controller/auth_controller.dart';
import 'package:y/app_config.dart';
import 'package:y/l10n/app_localizations.dart';
import 'package:y/View/auth_mensajes.dart';
import 'package:y/View/register.dart';
import 'package:y/View/y_colors.dart';

/// Vista Inicio de sesión (issue #42)
class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _Login();
}

class _Login extends State<Login> {
  final AuthController _auth = AuthController();
  final TextEditingController _correo = TextEditingController();
  final TextEditingController _contrasena = TextEditingController();
  bool _cargando = false;

  @override
  void dispose() {
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    if (_cargando) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() => _cargando = true);
    final resultado = await _auth.loginUser(_correo.text, _contrasena.text);
    if (!mounted) return;
    setState(() => _cargando = false);

    // Si salió bien, main.dart cambia a HomePage al detectar la sesión.
    if (resultado == AuthResult.ok) return;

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
                l10n.iniciaSesion,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: YColors.texto(context),
                ),
              ),
              const SizedBox(height: 24),
              _Campo(
                controlador: _correo,
                etiqueta: l10n.correoElectronico,
                teclado: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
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
                  onPressed: _iniciarSesion,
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
                          l10n.iniciarSesion,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Register()),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: YColors.azul,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.registrate,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Campo de texto con borde, igual para correo y contraseña.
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