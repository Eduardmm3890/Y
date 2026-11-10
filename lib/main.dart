import 'package:material_ui/material_ui.dart';

import 'View/home.dart';
import 'View/following.dart';

import 'package:y/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_config.dart';

void main() async {
  await Supabase.initialize(
    url: AppConfig.dbURL,
    publishableKey: AppConfig.publishableKey,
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
      home: HomePage(),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppConfig.appName,
          style: TextStyle(color: Colors.white, fontSize: 20.0),
        ),
        backgroundColor: Colors.blue,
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
