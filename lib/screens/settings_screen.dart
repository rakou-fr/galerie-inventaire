import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  final Future<void> Function() onPull;
  final Future<void> Function() onPush;
  final bool isSyncing;

  const SettingsScreen({
    super.key,
    required this.onPull,
    required this.onPush,
    required this.isSyncing,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _ownerCtrl = TextEditingController();
  final _repoCtrl = TextEditingController();
  final _tokenCtrl = TextEditingController();
  bool _obscureToken = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _ownerCtrl.text = prefs.getString('gh_owner') ?? 'rakou-fr';
      _repoCtrl.text = prefs.getString('gh_repo') ?? 'galerie-data';
      _tokenCtrl.text = prefs.getString('gh_token') ?? '';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gh_owner', _ownerCtrl.text.trim());
    await prefs.setString('gh_repo', _repoCtrl.text.trim());
    await prefs.setString('gh_token', _tokenCtrl.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paramètres GitHub enregistrés.')),
      );
    }
  }

  @override
  void dispose() {
    _ownerCtrl.dispose();
    _repoCtrl.dispose();
    _tokenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Synchronisation GitHub',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Connecte l\'application à ton dépôt privé pour partager le stock entre le PC et le téléphone.',
                style: TextStyle(color: Colors.grey[700]),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _ownerCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Compte GitHub (owner)',
                          hintText: 'ex: rakou-fr',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _repoCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Dépôt privé des données',
                          hintText: 'ex: galerie-data',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _tokenCtrl,
                        obscureText: _obscureToken,
                        decoration: InputDecoration(
                          labelText: 'Token GitHub (Fine-grained PAT)',
                          hintText: 'github_pat_...',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureToken
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () =>
                                setState(() => _obscureToken = !_obscureToken),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _saveSettings,
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Enregistrer la configuration'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.isSyncing ? null : widget.onPull,
                      icon: const Icon(Icons.cloud_download_outlined),
                      label: const Text('Récupérer depuis GitHub'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.isSyncing ? null : widget.onPush,
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: const Text('Envoyer vers GitHub'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}