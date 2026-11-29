import 'package:material_ui/material_ui.dart';

import 'View/home.dart';
import 'View/following.dart';
import 'View/login.dart';
import 'View/profile.dart';
import 'Controller/auth_controller.dart';
import 'Model/db.dart';
import 'View/post_card.dart' show Avatar;
import 'View/y_colors.dart';

import 'package:y/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_config.dart';
import 'View/settings.dart';
import 'View/search_users.dart';
import 'View/follow_requests.dart';
import 'Controller/settings_controller.dart';

void main() async {
  // Necesario antes de usar plugins (SharedPreferences) antes de runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Carga el tema y el idioma guardados en el teléfono (#33).
  await SettingsController.instance.cargar();

  await Supabase.initialize(
    url: AppConfig.dbURL,
    publishableKey: AppConfig.publishableKey,
    // // Cierre de sesión automatico temporal por motivo de pruebas y por falta de una función de cierre de sesión
    // authOptions: FlutterAuthClientOptions(
    //   localStorage: const EmptyLocalStorage(),
    // ),
  );

  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainApp();
}

class _MainApp extends State<MainApp> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SettingsController.instance,
      builder: (context, _) => MaterialApp(
        themeMode: SettingsController.instance.themeMode,
        theme: ThemeData(brightness: Brightness.light),
        darkTheme: ThemeData(brightness: Brightness.dark),
        locale: SettingsController.instance.locale,
        // Los delegados de Material/Cupertino/Widgets deben ser los de material_ui
        // (la app usa package:material_ui); los que genera gen-l10n son los de
        // flutter_localizations y no sirven para los widgets de material_ui.
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,

        home: StreamBuilder<AuthState>(
          stream: Supabase.instance.client.auth.onAuthStateChange,
          builder: (context, snapshot) {
            final sesion = snapshot.hasData
                ? snapshot.data!.session
                : Supabase.instance.client.auth.currentSession;
            return sesion == null ? const Login() : HomePage();
          },
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePage();
}

class _HomePage extends State<HomePage> {
  int _select = 0;

  /// Permite pedirle a la pestaña Siguiendo que recargue sus posts (#20).
  final GlobalKey<FollowingState> _siguiendoKey = GlobalKey<FollowingState>();
  String? _avatarUserId;
  Future<String?>? _avatarUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final List<String> titles = [l10n.inicio, l10n.siguiendo];
    final sesion = Supabase.instance.client.auth.currentUser;
    final nombre = sesion?.userMetadata?['username'] ?? sesion?.email ?? '';
    final userId = sesion?.id;
    if (_avatarUserId != userId) {
      _avatarUserId = userId;
      _avatarUrl = userId == null
          ? Future<String?>.value(null)
          : DB().profileImageUrlForUser(userId);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppConfig.appName,
          style: TextStyle(color: Colors.white, fontSize: 20.0),
        ),
        backgroundColor: Colors.blue,
        actions: [
          // Búsqueda de usuarios (#51)
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            tooltip: l10n.buscarUsuarios,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SearchUsers()),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: nombre,
            onSelected: (value) async {
              if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Profile()),
                );
              } else if (value == 'requests') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FollowRequests(),
                  ),
                );
              } else if (value == 'settings') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Settings()),
                );
                // Al volver de Configuración, recarga la foto del menú por si cambió (#26).
                if (mounted) setState(() => _avatarUserId = null);
              } else if (value == 'logout') {
                await AuthController().logoutUser();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_outline, size: 18),
                    const SizedBox(width: 10),
                    Text(l10n.verPerfil),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'requests',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_add_alt_outlined, size: 18),
                    const SizedBox(width: 10),
                    Text(l10n.solicitudesSeguimiento),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'settings',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.settings_outlined, size: 18),
                    const SizedBox(width: 10),
                    Text(l10n.configuracion),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.logout, size: 18),
                    const SizedBox(width: 10),
                    Text(AppLocalizations.of(context)!.cerrarSesion),
                  ],
                ),
              ),
            ],
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FutureBuilder<String?>(
                  future: _avatarUrl,
                  builder: (context, snapshot) => Avatar(
                    nombre: nombre,
                    color: Colors.white,
                    radio: 18,
                    imagenUrl: snapshot.data,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _select,
        children: [Home(), Following(key: _siguiendoKey)],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: YColors.fondo(context),
          indicatorColor: YColors.azul.withValues(alpha: 0.16),
          iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? YColors.azul
                  : YColors.secundario(context),
            ),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected)
                  ? YColors.azul
                  : YColors.secundario(context),
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _select,
          onDestinationSelected: (int index) {
            setState(() {
              _select = index;
            });
            // Siguiendo se recarga cada vez que se abre su pestaña (#20).
            if (index == 1) _siguiendoKey.currentState?.recargar();
          },
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: titles[0],
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: titles[1],
            ),
          ],
        ),
      ),
    );
  }
}