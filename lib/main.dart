import 'dart:async';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/item_model.dart';
import 'screens/compta_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stock_screen.dart';
import 'services/github_sync_service.dart';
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
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF6D4C41),
        scaffoldBackgroundColor: const Color(0xFFF7F5F2),
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  String _version = '...';
  bool _isSyncing = false;
  Timer? _syncTimer;
  List<ArtItem> _items = List<ArtItem>.from(initialMockInventory);

  @override
  void initState() {
    super.initState();
    _loadVersion();
    _pullFromGithub(silent: true);
    _syncTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) {
        if (!_isSyncing) _pullFromGithub(silent: true);
      },
    );
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _version = info.version);
  }

  Future<GithubSyncService?> _getSyncService() async {
    final prefs = await SharedPreferences.getInstance();
    final owner = prefs.getString('gh_owner') ?? '';
    final repo = prefs.getString('gh_repo') ?? '';
    final token = prefs.getString('gh_token') ?? '';
    if (owner.isEmpty || repo.isEmpty || token.isEmpty) return null;
    return GithubSyncService(owner: owner, repo: repo, token: token);
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pullFromGithub({bool silent = false}) async {
    final service = await _getSyncService();
    if (service == null) {
      if (!silent) _showMessage('Configure d\'abord ton token dans Réglages.');
      return;
    }
    setState(() => _isSyncing = true);
    try {
      final remote = await service.pullInventory();
      if (mounted) {
        setState(() => _items = remote);
        if (!silent) _showMessage('Stock récupéré (${remote.length} pièces).');
      }
    } catch (e) {
      if (!silent) _showMessage('Erreur synchro : $e');
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _pushToGithub({bool silent = false}) async {
    final service = await _getSyncService();
    if (service == null) {
      if (!silent) _showMessage('Configure d\'abord ton token dans Réglages.');
      return;
    }
    setState(() => _isSyncing = true);
    try {
      // 1. Upload des nouvelles photos locales avant d'envoyer le JSON
      final syncedItems = <ArtItem>[];
      for (final item in _items) {
        final newPhotoPaths = <String>[];
        for (final path in item.photoPaths) {
          if (path.startsWith('photos/')) {
            newPhotoPaths.add(path);
          } else {
            final uploadedPath = await service.uploadPhoto(path, item.id);
            newPhotoPaths.add(uploadedPath);
          }
        }
        syncedItems.add(item.copyWith(photoPaths: newPhotoPaths));
      }

      if (mounted) {
        setState(() => _items = syncedItems);
      }

      // 2. Envoi de inventory.json avec les chemins GitHub à jour
      await service.pushInventory(syncedItems);
      if (!silent) _showMessage('Stock et photos envoyés sur GitHub.');
    } catch (e) {
      if (!silent) _showMessage('Erreur envoi : $e');
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  void _addItem(ArtItem item) {
    setState(() => _items.insert(0, item));
    _pushToGithub(silent: true);
  }

  void _updateItem(ArtItem updated) {
    setState(() {
      final i = _items.indexWhere((e) => e.id == updated.id);
      if (i != -1) _items[i] = updated;
    });
    _pushToGithub(silent: true);
  }

  void _deleteItem(String id) {
    setState(() {
      _items.removeWhere((e) => e.id == id);
    });
    _pushToGithub(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Galerie Inventaire',
      'Gestion du stock',
      'Comptabilité',
      'Réglages',
    ];
    final pages = [
      HomeScreen(items: _items),
      StockScreen(
        items: _items,
        onAdd: _addItem,
        onUpdate: _updateItem,
        onDelete: _deleteItem,
      ),
      ComptaScreen(items: _items),
      SettingsScreen(
        onPull: () => _pullFromGithub(),
        onPush: () => _pushToGithub(),
        isSyncing: _isSyncing,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 800;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              titles[_index],
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            actions: [
              if (_isSyncing)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton.icon(
                  onPressed: () => UpdaterService.checkForUpdate(context),
                  icon: const Icon(Icons.system_update, size: 18),
                  label: Text('v$_version'),
                ),
              ),
            ],
          ),
          body: isDesktop
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _index,
                      onDestinationSelected: (i) => setState(() => _index = i),
                      labelType: NavigationRailLabelType.all,
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.dashboard_outlined),
                          selectedIcon: Icon(Icons.dashboard),
                          label: Text('Accueil'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.inventory_2_outlined),
                          selectedIcon: Icon(Icons.inventory_2),
                          label: Text('Stock'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.account_balance_outlined),
                          selectedIcon: Icon(Icons.account_balance),
                          label: Text('Compta'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.settings_outlined),
                          selectedIcon: Icon(Icons.settings),
                          label: Text('Réglages'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: pages[_index]),
                  ],
                )
              : pages[_index],
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard),
                      label: 'Accueil',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.inventory_2_outlined),
                      selectedIcon: Icon(Icons.inventory_2),
                      label: 'Stock',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.account_balance_outlined),
                      selectedIcon: Icon(Icons.account_balance),
                      label: 'Compta',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.settings_outlined),
                      selectedIcon: Icon(Icons.settings),
                      label: 'Réglages',
                    ),
                  ],
                ),
        );
      },
    );
  }
}