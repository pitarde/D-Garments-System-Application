import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../auth/data/models.dart';
import '../auth/data/repositories.dart' show mapError;
import 'app_update.dart';
import 'update_installer.dart';

/// The update inside the app (Ken, 2026-12-26): it downloads while the person
/// keeps working; then Update closes the app and installs the new one.
sealed class UpdateState {
  const UpdateState();
}

class UpdateIdle extends UpdateState {
  const UpdateIdle();
}

class UpdateDownloading extends UpdateState {
  const UpdateDownloading(this.version, this.percent);
  final String version;

  /// 0 to 100; null = the size is not known.
  final int? percent;
}

/// The download stopped; what is there already is kept.
class UpdateStopped extends UpdateState {
  const UpdateStopped(this.version, this.error);
  final String version;
  final AppError error;
}

class UpdateReady extends UpdateState {
  const UpdateReady(
    this.version,
    this.path, {
    this.mustAllow = false,
    this.problem,
  });
  final String version;
  final String path;

  /// The phone still has to allow this app to install updates.
  final bool mustAllow;

  /// Why the last try did not work.
  final InstallResult? problem;
}

class UpdateInstalling extends UpdateState {
  const UpdateInstalling(this.version);
  final String version;
}

/// Where the app file is kept until it is installed. Tests give their own.
final updateFolderProvider = Provider<Future<Directory> Function()>(
  (ref) =>
      () async =>
          Directory('${(await getApplicationSupportDirectory()).path}/updates'),
);

final updateControllerProvider =
    NotifierProvider<UpdateController, UpdateState>(UpdateController.new);

class UpdateController extends Notifier<UpdateState> {
  /// Another number = the running download must stop.
  int _run = 0;
  AppUpdate? _update;

  @override
  UpdateState build() {
    ref.onDispose(() => _run++);
    return const UpdateIdle();
  }

  static final _name = RegExp(r'^dinas-garments-(\d+\.\d+\.\d+)\.apk$');

  /// When the app opens: an update that was downloaded but not installed is
  /// offered again; files of versions that are installed now are deleted.
  Future<void> restore() async {
    final run = _run;
    try {
      final dir = await ref.read(updateFolderProvider)();
      if (!dir.existsSync()) return;
      final installed = await ref.read(installedVersionProvider.future);
      for (final f in dir.listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        final version = _name.firstMatch(name)?.group(1);
        if (version != null && isNewer(version, installed)) {
          if (run == _run && state is UpdateIdle) {
            state = UpdateReady(version, f.path);
          }
        } else if (version != null ||
            !isNewer(
              name
                  .replaceFirst('dinas-garments-', '')
                  .replaceFirst('.apk.part', ''),
              installed,
            )) {
          f.deleteSync();
        }
      }
    } catch (_) {
      // Nothing to offer; Check for updates still works.
    }
  }

  /// Starts the download of [update], or goes on where it stopped.
  Future<void> download(AppUpdate update) async {
    if (state is UpdateDownloading || state is UpdateInstalling) return;
    final run = ++_run;
    _update = update;
    final version = update.version;
    state = UpdateDownloading(version, 0);
    try {
      final dir = await ref.read(updateFolderProvider)();
      await dir.create(recursive: true);
      final file = File('${dir.path}/dinas-garments-$version.apk');
      final part = File('${file.path}.part');
      for (final old in dir.listSync().whereType<File>()) {
        if (old.path.split(RegExp(r'[/\\]')).last !=
            part.path.split(RegExp(r'[/\\]')).last) {
          old.deleteSync();
        }
      }
      if (run != _run) return;
      if (!await _get(update.url, part, version, run)) return;
      await part.rename(file.path);
      if (run != _run) return;
      state = UpdateReady(version, file.path);
    } catch (e) {
      if (run != _run) return;
      state = UpdateStopped(version, mapError(e).error);
    }
  }

  /// False = cancelled meanwhile.
  Future<bool> _get(Uri url, File part, String version, int run) async {
    var have = part.existsSync() ? part.lengthSync() : 0;
    final request = http.Request('GET', url);
    if (have > 0) request.headers['Range'] = 'bytes=$have-';
    final answer = await ref
        .read(updateHttpProvider)
        .send(request)
        .timeout(const Duration(seconds: 30));
    if (answer.statusCode == 416) {
      // What is kept does not fit the file: start again next time.
      part.deleteSync();
      throw const AppException(AppError.generic);
    }
    if (answer.statusCode == 200) have = 0; // the whole file comes again
    if (answer.statusCode != 200 && answer.statusCode != 206) {
      throw const AppException(AppError.generic);
    }
    final length = answer.contentLength;
    final total = length == null ? null : have + length;
    final out = part.openSync(
      mode: have > 0 ? FileMode.append : FileMode.write,
    );
    try {
      await for (final bytes in answer.stream.timeout(
        const Duration(seconds: 30),
      )) {
        if (run != _run) return false;
        out.writeFromSync(bytes);
        have += bytes.length;
        final percent = total == null || total == 0
            ? null
            : (have * 100 ~/ total).clamp(0, 100);
        final now = state;
        if (now is! UpdateDownloading || now.percent != percent) {
          state = UpdateDownloading(version, percent);
        }
      }
    } finally {
      out.closeSync();
    }
    if (run != _run) return false;
    if (total != null && have != total) {
      throw const AppException(AppError.noInternet);
    }
    return true;
  }

  Future<void> tryAgain() async {
    final update = _update;
    if (update != null) await download(update);
  }

  /// Stops the download, or puts the message away. What was downloaded stays,
  /// so a next time goes on from there.
  void hide() {
    _run++;
    state = const UpdateIdle();
  }

  /// Closes the app and installs. The first time the phone must allow it: the
  /// setting opens, and [resumed] goes on when the person comes back.
  Future<void> install() async {
    final ready = state;
    if (ready is! UpdateReady) return;
    final installer = ref.read(updateInstallerProvider);
    try {
      if (!await installer.allowed()) {
        final asked = ready.mustAllow;
        state = UpdateReady(ready.version, ready.path, mustAllow: true);
        if (asked) await installer.openSetting();
        return;
      }
      state = UpdateInstalling(ready.version);
      final result = await installer.install(ready.path);
      if (state is! UpdateInstalling) return;
      state = UpdateReady(
        ready.version,
        ready.path,
        problem: result == InstallResult.cancelled ? null : result,
      );
    } catch (_) {
      state = UpdateReady(
        ready.version,
        ready.path,
        problem: InstallResult.failed,
      );
    }
  }

  /// Back in the app: when the phone allows it now, go on by itself.
  Future<void> resumed() async {
    final ready = state;
    if (ready is! UpdateReady || !ready.mustAllow) return;
    try {
      if (await ref.read(updateInstallerProvider).allowed()) await install();
    } catch (_) {}
  }
}
