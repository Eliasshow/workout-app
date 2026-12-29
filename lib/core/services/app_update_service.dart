import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

class AppUpdateService {
  static const String _repoOwner = 'Eliasshow';
  static const String _repoName = 'workout-app';

  // Cole aqui o seu token do GitHub (github_pat_...) com permissão Contents: Read-only
  static const String _githubToken = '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';

  static Future<void> checkForUpdate(BuildContext context) async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      final info = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(info.buildNumber) ?? 1;

      final client = HttpClient();
      final uri = Uri.parse(
        'https://api.github.com/repos/$_repoOwner/$_repoName/releases/latest',
      );
      final request = await client.getUrl(uri);
      request.headers.set('User-Agent', 'workout-app');
      request.headers.set('Accept', 'application/vnd.github+json');
      if (_githubToken.isNotEmpty && _githubToken != 'COLE_SEU_TOKEN_AQUI') {
        request.headers.set('Authorization', 'Bearer $_githubToken');
      }

      final response = await request.close();
      if (response.statusCode != 200) return;

      final body = await response.transform(utf8.decoder).join();
      final data = jsonDecode(body);
      if (data is! Map) return;

      final tagName = (data['tag_name']?.toString() ?? '').replaceFirst('v', '');
      final parts = tagName.split('+');
      final remoteBuild = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

      if (remoteBuild <= currentBuild) return;

      final assets = data['assets'];
      String? assetApiUrl;
      if (assets is List) {
        for (final item in assets) {
          if (item is Map) {
            final name = item['name']?.toString() ?? '';
            if (name.endsWith('.apk')) {
              assetApiUrl = item['url']?.toString();
              break;
            }
          }
        }
      }

      if (assetApiUrl == null || !context.mounted) return;

      _showUpdateDialog(context, tagName, assetApiUrl);
    } catch (_) {
      // Ignora falhas silenciosamente se estiver sem internet
    }
  }

  static void _showUpdateDialog(
    BuildContext context,
    String newVersion,
    String assetUrl,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.system_update_rounded, color: Color(0xFFF97316)),
            SizedBox(width: 10),
            Text(
              'Atualização Disponível',
              style: TextStyle(color: Colors.white, fontSize: 17),
            ),
          ],
        ),
        content: Text(
          'A versão $newVersion do app já está pronta. Deseja baixar e atualizar agora?',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Depois',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF97316),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _downloadAndInstall(context, assetUrl);
            },
            child: const Text(
              'Atualizar Agora',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> _downloadAndInstall(
    BuildContext context,
    String assetUrl,
  ) async {
    final progressNotifier = ValueNotifier<double>(0.0);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: ValueListenableBuilder<double>(
          valueListenable: progressNotifier,
          builder: (_, progress, __) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Baixando atualização...',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: progress > 0 ? progress : null,
                color: const Color(0xFFF97316),
                backgroundColor: Colors.white12,
              ),
              const SizedBox(height: 10),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(assetUrl));
      request.headers.set('User-Agent', 'workout-app');
      request.headers.set('Accept', 'application/octet-stream');
      if (_githubToken.isNotEmpty && _githubToken != 'COLE_SEU_TOKEN_AQUI') {
        request.headers.set('Authorization', 'Bearer $_githubToken');
      }

      final response = await request.close();
      final totalBytes = response.contentLength;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/workout_app_update.apk');
      final sink = file.openWrite();

      int received = 0;
      await for (final chunk in response) {
        sink.add(chunk);
        received += chunk.length;
        if (totalBytes > 0) {
          progressNotifier.value = received / totalBytes;
        }
      }
      await sink.close();

      if (context.mounted) Navigator.pop(context);
      await OpenFilex.open(file.path);
    } catch (_) {
      if (context.mounted) Navigator.pop(context);
    }
  }
}