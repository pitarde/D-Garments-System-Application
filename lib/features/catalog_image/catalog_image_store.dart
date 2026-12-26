import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/data/repositories.dart' show mapError;

/// The images of styles and operations (Ken, 2026-12-26). The Super Admin adds
/// them in the portal. A phone gets one only when someone taps View, and then
/// keeps it, so it opens without internet the next time. Another image has
/// another path, so an old copy is never shown.
class CatalogImageStore {
  CatalogImageStore({required this.folder, required this.download});

  final Future<Directory> Function() folder;
  final Future<Uint8List> Function(String path) download;

  static final _valid = RegExp(r'^([0-9a-f-]{36})/[0-9a-f-]{36}\.jpg$');

  /// The image at [path]. [again] = don't use the copy on the phone (it could
  /// not be shown). Throws an AppException.
  Future<Uint8List> read(String path, {bool again = false}) async {
    try {
      final id = _valid.firstMatch(path)?.group(1);
      if (id == null) throw const FormatException('image path');
      final dir = await folder();
      final file = File('${dir.path}/${path.replaceAll('/', '_')}');
      if (!again && file.existsSync()) return await file.readAsBytes();
      final bytes = await download(path).timeout(const Duration(seconds: 30));
      await _keep(dir, id, file, bytes);
      return bytes;
    } catch (e) {
      throw mapError(e);
    }
  }

  /// A full phone must not hide the image: keeping it may fail.
  Future<void> _keep(Directory dir, String id, File file, Uint8List b) async {
    try {
      await dir.create(recursive: true);
      // First beside it, so a stopped app never leaves half an image.
      final part = File('${file.path}.part');
      await part.writeAsBytes(b, flush: true);
      await part.rename(file.path);
      await for (final old in dir.list()) {
        final name = old.uri.pathSegments.last;
        if (old is File &&
            name.startsWith('${id}_') &&
            old.path != file.path &&
            name != file.uri.pathSegments.last) {
          await old.delete();
        }
      }
    } catch (_) {}
  }
}

final catalogImageStoreProvider = Provider<CatalogImageStore>(
  (ref) => CatalogImageStore(
    folder: () async => Directory(
      '${(await getApplicationSupportDirectory()).path}/catalog_images',
    ),
    download: (path) =>
        Supabase.instance.client.storage.from('catalog-images').download(path),
  ),
);
