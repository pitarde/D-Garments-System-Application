import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What became of an installation. When it works there is no answer: Android
/// closes the app and puts the new one in its place.
enum InstallResult { cancelled, noSpace, failed }

/// Android's own installer (see `UpdateInstaller.kt`). It only accepts this
/// app, signed with the same key; the data on the phone stays.
class UpdateInstaller {
  const UpdateInstaller();
  static const _channel = MethodChannel('dinas_garments/update');

  /// Whether the person allowed this app to install updates (asked once).
  Future<bool> allowed() async =>
      await _channel.invokeMethod<bool>('allowed') ?? false;

  /// Opens the phone's setting for it.
  Future<void> openSetting() => _channel.invokeMethod<void>('openSetting');

  Future<InstallResult> install(String path) async {
    final answer = await _channel.invokeMethod<String>('install', path);
    return switch (answer) {
      'cancelled' => InstallResult.cancelled,
      'noSpace' => InstallResult.noSpace,
      _ => InstallResult.failed,
    };
  }
}

final updateInstallerProvider = Provider<UpdateInstaller>(
  (ref) => const UpdateInstaller(),
);
