import 'package:flutter/material.dart';
import 'p7.dart';
import 'p8.dart';
import 'api.dart';
import 'notes.dart';
import 'auth.dart';
import 'device.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MaterialApp(
    title: 'Tugas Flutter',
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    routes: {
      '/': (_) => const Menu(),
      '/about': (_) => const AboutPage(),
    },
  ));
}

class Menu extends StatelessWidget {
  const Menu({super.key});
  @override
  Widget build(BuildContext context) {
    final pages = <String, Widget>{
      'P7 Navigasi & Lifecycle': const HomePage(),
      'P8 State Management': const CounterMenu(),
      'P9-P10 REST API (P14 state)': const ApiPage(),
      'P11 Catatan Lokal': const NotesPage(),
      'P12 Login': const AuthGate(),
      'P13 Device Lab': const DevicePage(),
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Tugas Flutter P7-P14')),
      body: ListView(children: [
        for (final e in pages.entries)
          ListTile(
            title: Text(e.key),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => go(context, e.value),
          ),
      ]),
    );
  }
}

Future<T?> go<T>(BuildContext c, Widget page) =>
    Navigator.push<T>(c, MaterialPageRoute(builder: (_) => page));

void snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));
