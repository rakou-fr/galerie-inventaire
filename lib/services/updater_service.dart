import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

class UpdaterService {
  static const String _owner = 'rakou-fr';
  static const String _repo = 'galerie-inventaire';

  /// Vérifie si une release plus récente existe sur GitHub
  static Future<void> checkForUpdate(BuildContext context) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version; // ex: 0.1.0

      final url = Uri.parse(
        'https://api.github.com/repos/$_owner/$_repo/releases/latest',
      );
      final response = await http.get(url, headers: {
        'Accept': 'application/vnd.github+json',
      });

      if (response.statusCode != 200) {
        if (context.mounted) {
          _showSnack(context, 'Impossible de vérifier les mises à jour.');
        }
        return;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final latestTag = (data['tag_name'] as String? ?? '').replaceFirst('v', '');

      if (!_isNewerVersion(latestTag, currentVersion)) {
        if (context.mounted) {
          _showSnack(context, 'Application à jour (v$currentVersion).');
        }
        return;
      }

      final List<dynamic> assets = data['assets'] is List ? data['assets'] : [];
      final extension =
          Platform.isAndroid ? '.apk' : (Platform.isWindows ? '.exe' : '');
      Map<String, dynamic> asset = {};
      for (final item in assets) {
        if (item is Map<String, dynamic>) {
          final name = (item['name'] as String? ?? '').toLowerCase();
          if (extension.isNotEmpty && name.endsWith(extension)) {
            asset = item;
            break;
          }
        }
      }

      if (asset.isEmpty) {
        if (context.mounted) {
          _showSnack(
            context,
            'Nouvelle version v$latestTag trouvée, mais fichier $extension manquant.',
          );
        }
        return;
      }

      final downloadUrl = asset['browser_download_url'] as String;
      final fileName = asset['name'] as String;

      if (!context.mounted) return;
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Mise à jour disponible (v$latestTag)'),
          content: Text(
            'Voulez-vous télécharger et installer la version v$latestTag ?\n(Version actuelle : v$currentVersion)',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Plus tard'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Mettre à jour'),
            ),
          ],
        ),
      );

      if (confirm == true && context.mounted) {
        await _downloadAndInstall(context, downloadUrl, fileName);
      }
    } catch (e) {
      if (context.mounted) {
        _showSnack(context, 'Erreur mise à jour : $e');
      }
    }
  }

  static Future<void> _downloadAndInstall(
    BuildContext context,
    String downloadUrl,
    String fileName,
  ) async {
    _showSnack(context, 'Téléchargement en cours...');
    final response = await http.get(Uri.parse(downloadUrl));
    if (response.statusCode != 200) {
      if (context.mounted) _showSnack(context, 'Échec du téléchargement.');
      return;
    }

    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/$fileName';
    final file = File(filePath);
    await file.writeAsBytes(response.bodyBytes);

    if (Platform.isAndroid) {
      await OpenFilex.open(filePath);
    } else if (Platform.isWindows) {
      // Lance l'installeur en mode silencieux puis ferme l'app actuelle
      await Process.start(
        filePath,
        ['/SILENT', '/SUPPRESSMSGBOXES', '/NORESTART'],
        mode: ProcessStartMode.detached,
      );
      exit(0);
    }
  }

  static bool _isNewerVersion(String latest, String current) {
    final lParts = latest.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final cParts = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (var i = 0; i < 3; i++) {
      final l = i < lParts.length ? lParts[i] : 0;
      final c = i < cParts.length ? cParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return false;
  }

  static void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}