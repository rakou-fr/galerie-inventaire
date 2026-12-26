import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/item_model.dart';
import 'package:flutter/foundation.dart';

class GithubSyncService {
  final String owner;
  final String repo;
  final String token;

  // Cache mémoire pour éviter de re-télécharger les mêmes photos en boucle
  static final Map<String, Uint8List> _photoCache = {};

  GithubSyncService({
    required this.owner,
    required this.repo,
    required this.token,
  });

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github+json',
        'Content-Type': 'application/json',
      };

  String _fileUrl(String path) =>
      'https://api.github.com/repos/$owner/$repo/contents/$path';

  /// Récupère la liste des objets depuis inventory.json sur GitHub
  Future<List<ArtItem>> pullInventory() async {
    final res = await http.get(
      Uri.parse(_fileUrl('inventory.json')),
      headers: _headers,
    );

    if (res.statusCode == 404) return [];
    if (res.statusCode != 200) {
      throw Exception('Erreur lecture GitHub (${res.statusCode}): ${res.body}');
    }

    final body = jsonDecode(res.body);
    final rawBase64 = (body['content'] as String).replaceAll('\n', '');
    final jsonString = utf8.decode(base64Decode(rawBase64));
    final List<dynamic> list = jsonDecode(jsonString);

    return list.map((e) => ArtItem.fromJson(e)).toList();
  }

  /// Envoie toute la liste des objets vers inventory.json sur GitHub
  Future<void> pushInventory(List<ArtItem> items) async {
    final url = Uri.parse(_fileUrl('inventory.json'));

    String? sha;
    final existing = await http.get(url, headers: _headers);
    if (existing.statusCode == 200) {
      sha = jsonDecode(existing.body)['sha'] as String;
    }

    final jsonString = jsonEncode(items.map((e) => e.toJson()).toList());
    final encoded = base64Encode(utf8.encode(jsonString));

    final payload = {
      'message': 'sync: mise à jour inventaire (${items.length} pièces)',
      'content': encoded,
      if (sha != null) 'sha': sha,
    };

    final res = await http.put(
      url,
      headers: _headers,
      body: jsonEncode(payload),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Erreur écriture GitHub (${res.statusCode}): ${res.body}');
    }
  }

  /// Upload une photo locale vers photos/<nom>.jpg et retourne son chemin GitHub
  Future<String> uploadPhoto(String localPath, String itemId) async {
    final file = File(localPath);
    if (!file.existsSync()) return localPath;

    final bytes = await file.readAsBytes();
    final ext = localPath.split('.').last.toLowerCase();
    final safeExt = (ext == 'png' || ext == 'webp') ? ext : 'jpg';
    final remotePath =
        'photos/${itemId}_${DateTime.now().millisecondsSinceEpoch}.$safeExt';

    final res = await http.put(
      Uri.parse(_fileUrl(remotePath)),
      headers: _headers,
      body: jsonEncode({
        'message': 'photo: ajout pour $itemId',
        'content': base64Encode(bytes),
      }),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception('Erreur upload photo (${res.statusCode}): ${res.body}');
    }

    _photoCache[remotePath] = bytes;
    return remotePath;
  }

/// Télécharge les octets d'une photo depuis GitHub en RAW (gère les fichiers > 1 Mo)
  Future<Uint8List?> downloadPhotoBytes(String remotePath) async {
    if (_photoCache.containsKey(remotePath)) {
      return _photoCache[remotePath];
    }

    try {
      final url = _fileUrl(remotePath);
      final res = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/vnd.github.raw+json',
          'X-GitHub-Api-Version': '2022-11-28',
        },
      );

      if (res.statusCode != 200 || res.bodyBytes.isEmpty) {
        debugPrint(
          '[PHOTO] Erreur ${res.statusCode} pour $remotePath (bytes: ${res.bodyBytes.length})',
        );
        return null;
      }

      // Sécurité : si GitHub a quand même renvoyé du JSON au lieu des octets bruts
      final contentType = res.headers['content-type'] ?? '';
      if (contentType.contains('application/json')) {
        final body = jsonDecode(utf8.decode(res.bodyBytes));
        final rawBase64 =
            ((body['content'] as String?) ?? '').replaceAll('\n', '');
        if (rawBase64.isEmpty) {
          debugPrint('[PHOTO] JSON reçu mais content vide pour $remotePath');
          return null;
        }
        final bytes = base64Decode(rawBase64);
        _photoCache[remotePath] = bytes;
        return bytes;
      }

      final bytes = res.bodyBytes;
      _photoCache[remotePath] = bytes;
      return bytes;
    } catch (e) {
      debugPrint('[PHOTO] Exception pour $remotePath : $e');
      return null;
    }
  }
} 