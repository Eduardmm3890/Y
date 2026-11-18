import 'package:material_ui/material_ui.dart';

import 'View/home.dart';
import 'View/following.dart';
import 'View/login.dart';
import 'View/profile.dart';
import 'Controller/auth_controller.dart';

import 'package:y/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_config.dart';

void main() async {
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
    return MaterialApp(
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final List<String> titles = [l10n.inicio, l10n.siguiendo];
    final sesion = Supabase.instance.client.auth.currentUser;
    final nombre = sesion?.userMetadata?['username'] ?? sesion?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppConfig.appName,
          style: TextStyle(color: Colors.white, fontSize: 20.0),
        ),
        backgroundColor: Colors.blue,
        actions: [
          PopupMenuButton<String>(
            tooltip: nombre,
            onSelected: (value) async {
              if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Profile()),
                );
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
                child: Text(nombre, style: const TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _select, children: [Home(), Following()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _select,
        onDestinationSelected: (int index) {
          setState(() {
            _select = index;
          });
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
    );
  }
}
