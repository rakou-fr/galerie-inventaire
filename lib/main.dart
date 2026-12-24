import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'services/updater_service.dart';

void main() {
  runApp(const GalerieApp());
}

class GalerieApp extends StatelessWidget {
  const GalerieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Galerie Inventaire',
      theme: ThemeData(colorSchemeSeed: Colors.brown, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _version = '...';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _version = info.version);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Galerie Inventaire')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Version installée : v$_version', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => UpdaterService.checkForUpdate(context),
              icon: const Icon(Icons.system_update),
              label: const Text('Vérifier les mises à jour'),
            ),
          ],
        ),
      ),
    );
  }
}