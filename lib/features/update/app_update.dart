import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../auth/data/models.dart';
import '../auth/data/repositories.dart' show mapError;

/// Check for updates (Ken, 2026-12-26). The website publishes version.json
/// with every release: the newest version, what is new and the app file. (Not
/// GitHub's own address for this: it allows only 60 questions an hour for
/// everyone who shares an internet connection.) Nothing about the person or
/// the phone is sent.
const _repo = 'pitarde/dinas-garments';
final _latest = Uri.https('pitarde.github.io', '/dinas-garments/version.json');

class AppUpdate {
  const AppUpdate({
    required this.version,
    required this.notes,
    required this.url,
  });

  /// "1.0.2".
  final String version;

  /// What is new, as written with the release: English, and after a line with
  /// only "---" the same in Filipino.
  final String notes;

  /// The app file on GitHub.
  final Uri url;

  /// The lines of [notes] in [language]; English when there is no Filipino.
  List<String> notesIn(String language) {
    final parts = notes
        .replaceAll('\r', '')
        .split(RegExp(r'^\s*-{3,}\s*$', multiLine: true));
    final text = language == 'fil' && parts.length > 1 ? parts[1] : parts[0];
    return [
      for (final line in text.split('\n'))
        // "- Faster" and "* Faster" are list lines.
        if (line.replaceFirst(RegExp(r'^\s*[-*•]\s+'), '').trim()
            case final String t when t.isNotEmpty)
          t,
    ];
  }

  /// Reads version.json. Null when the release has no app file; only a
  /// file of our own repository is ever opened.
  static AppUpdate? fromJson(Map<String, dynamic> j) {
    final version = '${j['tag_name'] ?? ''}'.replaceFirst(RegExp('^v'), '');
    if (_numbers(version) == null) return null;
    for (final a in (j['assets'] as List? ?? const [])) {
      final m = a as Map<String, dynamic>;
      final url = Uri.tryParse('${m['browser_download_url']}');
      if (m['name'] == 'dinas-garments.apk' &&
          url != null &&
          url.scheme == 'https' &&
          url.host == 'github.com' &&
          url.path.startsWith('/$_repo/releases/download/')) {
        return AppUpdate(
          version: version,
          notes: '${j['body'] ?? ''}',
          url: url,
        );
      }
    }
    return null;
  }

  static List<int>? _numbers(String v) {
    final m = RegExp(r'^(\d+)\.(\d+)\.(\d+)').firstMatch(v);
    return m == null ? null : [for (var i = 1; i <= 3; i++) int.parse(m[i]!)];
  }

  /// Whether this is newer than [installed] (1.0.10 is newer than 1.0.9).
  bool newerThan(String installed) {
    final a = _numbers(version)!;
    final b = _numbers(installed) ?? const [0, 0, 0];
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i] > b[i];
    }
    return false;
  }
}

/// The version of the app on this phone, "1.0.1".
final installedVersionProvider = FutureProvider<String>(
  (ref) async => (await PackageInfo.fromPlatform()).version,
);

/// Tests give a pretend one.
final updateHttpProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Asks for the newest version. Throws [AppException] when it can't be known.
final latestUpdateProvider = Provider<Future<AppUpdate> Function()>(
  (ref) => () async {
    try {
      final r = await ref
          .read(updateHttpProvider)
          .get(_latest)
          .timeout(const Duration(seconds: 15));
      final update = r.statusCode == 200
          ? AppUpdate.fromJson(
              jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>,
            )
          : null;
      if (update == null) throw const AppException(AppError.generic);
      return update;
    } catch (e) {
      throw mapError(e);
    }
  },
);

/// Opens the app file in the phone's browser, which downloads it.
final openUpdateProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (url) => launchUrl(url, mode: LaunchMode.externalApplication),
);
