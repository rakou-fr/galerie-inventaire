import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/github_sync_service.dart';

class GithubPhotoImage extends StatefulWidget {
  final String path;
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const GithubPhotoImage({
    super.key,
    required this.path,
    this.width = 56,
    this.height = 56,
    this.borderRadius,
  });

  @override
  State<GithubPhotoImage> createState() => _GithubPhotoImageState();
}

class _GithubPhotoImageState extends State<GithubPhotoImage> {
  Future<Uint8List?>? _bytesFuture;

  @override
  void initState() {
    super.initState();
    _initIfRemote();
  }

  @override
  void didUpdateWidget(covariant GithubPhotoImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _initIfRemote();
    }
  }

  void _initIfRemote() {
    debugPrint('[PHOTO WIDGET] path reçue = "${widget.path}"');
    if (widget.path.startsWith('photos/')) {
      _bytesFuture = _loadRemoteBytes(widget.path);
    } else {
      _bytesFuture = null;
    }
  }

  Future<Uint8List?> _loadRemoteBytes(String remotePath) async {
    final prefs = await SharedPreferences.getInstance();
    final owner = prefs.getString('gh_owner') ?? '';
    final repo = prefs.getString('gh_repo') ?? '';
    final token = prefs.getString('gh_token') ?? '';
    if (owner.isEmpty || repo.isEmpty || token.isEmpty) {
      debugPrint('[PHOTO WIDGET] Config GitHub manquante !');
      return null;
    }

    final service = GithubSyncService(owner: owner, repo: repo, token: token);
    return service.downloadPhotoBytes(remotePath);
  }

  Widget _placeholder([IconData icon = Icons.image_outlined]) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: const Color(0xFFF0EBE5),
        borderRadius: widget.borderRadius ?? BorderRadius.circular(8),
      ),
      child: Icon(icon, color: const Color(0xFF8D6E63)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? BorderRadius.circular(8);

    // 1. Photo sur GitHub
    if (widget.path.startsWith('photos/')) {
      return FutureBuilder<Uint8List?>(
        future: _bytesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                color: const Color(0xFFF0EBE5),
                borderRadius: radius,
              ),
              child: const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          final bytes = snapshot.data;
          if (bytes == null) return _placeholder(Icons.broken_image_outlined);
          return ClipRRect(
            borderRadius: radius,
            child: Image.memory(
              bytes,
              width: widget.width,
              height: widget.height,
              fit: BoxFit.cover,
            ),
          );
        },
      );
    }

    // 2. Photo locale
    final file = File(widget.path);
    if (file.existsSync()) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.file(
          file,
          width: widget.width,
          height: widget.height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              _placeholder(Icons.broken_image_outlined),
        ),
      );
    }

    return _placeholder(Icons.broken_image_outlined);
  }
}