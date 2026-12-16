import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// How this copy of the app updates itself.
enum UpdateKind {
  /// The Debian package, installed with the system's password prompt.
  linuxPackage,

  /// The APK, handed to Android's installer.
  androidPackage,

  /// The Windows setup program.
  windowsSetup,

  /// Nothing to install here: the release page opens instead.
  page,
}

/// What can go wrong, for the message shown.
enum UpdateFailure {
  download,
  checksum,
  cancelledByUser,
  installPermission,
  install,
}

class UpdateException implements Exception {
  const UpdateException(this.failure, [this.detail]);

  final UpdateFailure failure;
  final String? detail;

  @override
  String toString() => 'UpdateException($failure, $detail)';
}

/// Where the Debian package puts the app: a copy elsewhere (a build of
/// one's own) is not the package's to update.
const linuxPackagedExecutable = '/usr/lib/reisub-meeting/REISUB Meeting';

/// The file of a release this copy installs, by the end of its name, as
/// tool/package_deb.py and the release builds name them.
class UpdateTarget {
  const UpdateTarget(this.kind, [this.suffix]);

  final UpdateKind kind;
  final String? suffix;

  static UpdateTarget current() {
    if (kIsWeb) return const UpdateTarget(UpdateKind.page);
    // The processor, as Dart names it: `on "linux_x64"`, `on "android_arm64"`.
    // (dart:ffi's Abi says the same, but the web build cannot import it.)
    final platform = Platform.version;
    if (Platform.isLinux) {
      if (Platform.resolvedExecutable != linuxPackagedExecutable) {
        return const UpdateTarget(UpdateKind.page);
      }
      final arch = platform.contains('linux_arm64') ? 'arm64' : 'amd64';
      return UpdateTarget(UpdateKind.linuxPackage, '_$arch.deb');
    }
    if (Platform.isAndroid) {
      return UpdateTarget(
        UpdateKind.androidPackage,
        platform.contains('android_x64')
            ? '_android-x86_64.apk'
            : '_android-arm.apk',
      );
    }
    if (Platform.isWindows) {
      return const UpdateTarget(UpdateKind.windowsSetup, '_windows-setup.exe');
    }
    return const UpdateTarget(UpdateKind.page);
  }
}

/// Downloads a release's file and installs it.
class UpdateInstaller {
  UpdateInstaller({required this.dio, required this.quitApp});

  final Dio dio;

  /// Ends the app so the new version can take its place.
  final Future<void> Function() quitApp;

  static const _android = MethodChannel('reisub_meeting/update');

  Future<Directory> _downloads() async {
    if (Platform.isAndroid) {
      // Inside the app's cache, which the installer is shown through.
      final path = await _android.invokeMethod<String>('downloadDir');
      return Directory(path!).create(recursive: true);
    }
    return Directory.systemTemp.createTemp('reisub-update-');
  }

  /// The file, checked against the release's SHA256SUMS when it lists it.
  Future<File> download(
    Uri url,
    String name, {
    Uri? checksums,
    void Function(double progress)? onProgress,
    CancelToken? cancel,
  }) async {
    String? expected;
    if (checksums != null) {
      try {
        final response = await dio.get<String>(
          checksums.toString(),
          options: Options(responseType: ResponseType.plain),
          cancelToken: cancel,
        );
        expected = _sumFor(response.data ?? '', name);
      } on DioException catch (error) {
        if (CancelToken.isCancel(error)) rethrow;
        throw UpdateException(UpdateFailure.download, error.message);
      }
    }
    final file = File('${(await _downloads()).path}/$name');
    try {
      await dio.download(
        url.toString(),
        file.path,
        cancelToken: cancel,
        // A big file on a slow line: no limit on the whole of it.
        options: Options(receiveTimeout: const Duration(minutes: 2)),
        onReceiveProgress: (received, total) {
          if (total > 0) onProgress?.call(received / total);
        },
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) rethrow;
      throw UpdateException(UpdateFailure.download, error.message);
    }
    if (expected != null) {
      final actual = (await sha256.bind(file.openRead()).first).toString();
      if (actual != expected) {
        await file.delete();
        throw const UpdateException(UpdateFailure.checksum);
      }
    }
    return file;
  }

  static String? _sumFor(String listing, String name) {
    for (final line in listing.split('\n')) {
      final match = RegExp(r'^([0-9a-fA-F]{64})\s+\*?(.+)$')
          .firstMatch(line.trim());
      if (match != null && match[2]!.trim() == name) {
        return match[1]!.toLowerCase();
      }
    }
    return null;
  }

  Future<void> install(UpdateKind kind, File file) => switch (kind) {
    UpdateKind.linuxPackage => _installDebian(file),
    UpdateKind.androidPackage => _installAndroid(file),
    UpdateKind.windowsSetup => _installWindows(file),
    UpdateKind.page => Future.value(),
  };

  Future<void> _installDebian(File file) async {
    // The system asks for the password; apt checks what the package needs.
    final result = await Process.run('pkexec', [
      'apt-get',
      'install',
      '-y',
      '--allow-downgrades',
      file.path,
    ]);
    // pkexec: 126 when the password prompt is dismissed, 127 when refused.
    if (result.exitCode == 126 || result.exitCode == 127) {
      throw const UpdateException(UpdateFailure.cancelledByUser);
    }
    if (result.exitCode != 0) {
      throw UpdateException(UpdateFailure.install, _tail(result.stderr));
    }
    await _restart();
  }

  /// Opens the new version once this one has gone: the app runs once, and
  /// a second start while this one runs would only bring this one up.
  Future<void> _restart() async {
    await Process.start('/bin/sh', [
      '-c',
      'while kill -0 "\$1" 2>/dev/null; do sleep 0.2; done; exec "\$2"',
      'sh',
      '$pid',
      Platform.resolvedExecutable,
    ], mode: ProcessStartMode.detached);
    await quitApp();
  }

  Future<void> _installAndroid(File file) async {
    if (await _android.invokeMethod<bool>('canInstall') != true) {
      // Android asks once that this app may install apps: the settings
      // page for that, and on with the update once the person is back.
      final back = _nextResume();
      await _android.invokeMethod<void>('allowInstall');
      await back.timeout(const Duration(minutes: 5), onTimeout: () {});
      if (await _android.invokeMethod<bool>('canInstall') != true) {
        throw const UpdateException(UpdateFailure.installPermission);
      }
    }
    try {
      await _android.invokeMethod<void>('install', file.path);
    } on PlatformException catch (error) {
      throw UpdateException(UpdateFailure.install, error.message);
    }
  }

  Future<void> _nextResume() {
    final done = Completer<void>();
    late final AppLifecycleListener listener;
    listener = AppLifecycleListener(
      onResume: () {
        listener.dispose();
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future;
  }

  Future<void> _installWindows(File file) async {
    // Installed by the setup program before: it replaces this copy quietly
    // and starts the new one. A copy from the zip gets the setup's pages.
    final installed = File(
      '${File(Platform.resolvedExecutable).parent.path}\\unins000.exe',
    ).existsSync();
    try {
      await Process.start(
        file.path,
        installed
            ? const [
                '/VERYSILENT',
                '/SUPPRESSMSGBOXES',
                '/NORESTART',
                '/CLOSEAPPLICATIONS',
              ]
            : const [],
        mode: ProcessStartMode.detached,
      );
    } on ProcessException catch (error) {
      throw UpdateException(UpdateFailure.install, error.message);
    }
    await quitApp();
  }

  /// The release's page in the browser.
  static Future<void> openPage(Uri page) async {
    if (Platform.isAndroid) {
      await _android.invokeMethod<void>('openUrl', page.toString());
    } else if (Platform.isWindows) {
      await Process.start('rundll32', [
        'url.dll,FileProtocolHandler',
        page.toString(),
      ], mode: ProcessStartMode.detached);
    } else if (Platform.isMacOS) {
      await Process.start('open', [
        page.toString(),
      ], mode: ProcessStartMode.detached);
    } else {
      await Process.start('xdg-open', [
        page.toString(),
      ], mode: ProcessStartMode.detached);
    }
  }

  static String _tail(Object? output) {
    final lines = '$output'
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    return lines.skip(lines.length > 3 ? lines.length - 3 : 0).join('\n');
  }
}
