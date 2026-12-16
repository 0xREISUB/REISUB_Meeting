import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:v_meeting/app/http.dart';
import 'package:v_meeting/app/version.dart';
import 'package:v_meeting/desktop/desktop_background.dart';
import 'package:v_meeting/meeting/meeting_screen.dart';
import 'package:v_meeting/update/release.dart';
import 'package:v_meeting/update/update_installer.dart';
import 'package:window_manager/window_manager.dart';

/// Where new versions are announced: app.env's REISUB_UPDATE_URL.
final updateFeedProvider = FutureProvider<Uri?>((ref) => loadUpdateFeed());

final updateInstallerProvider = Provider<UpdateInstaller>(
  (ref) => UpdateInstaller(
    dio: ref.watch(dioProvider),
    quitApp: () async {
      final background = ref.read(desktopBackgroundProvider);
      if (background != null) return background.quit();
      MeetingScreen.leaveAll();
      if (Platform.isWindows) {
        await windowManager.setPreventClose(false);
        await windowManager.destroy();
      }
      exit(0);
    },
  ),
);

class UpdatePreferences {
  const UpdatePreferences({this.automatic = true, this.skipped});

  static const _automaticKey = 'update.automatic';
  static const _skippedKey = 'update.skipped';

  /// Look for new versions now and then, and say when there is one.
  final bool automatic;

  /// The version the person said not to be told of again.
  final String? skipped;

  static Future<UpdatePreferences> load() async {
    final prefs = await SharedPreferences.getInstance();
    return UpdatePreferences(
      automatic: prefs.getBool(_automaticKey) ?? true,
      skipped: prefs.getString(_skippedKey),
    );
  }
}

class UpdateStatus {
  const UpdateStatus({
    this.checking = false,
    this.available,
    this.upToDate = false,
    this.failed = false,
    this.announced,
  });

  final bool checking;

  /// A version newer than this one.
  final Release? available;

  /// The last look found this version the latest.
  final bool upToDate;
  final bool failed;

  /// Found by a look of the app's own, to be offered on screen.
  final Release? announced;
}

final updateProvider = NotifierProvider<UpdateController, UpdateStatus>(
  UpdateController.new,
);

/// Looks for new versions: by itself twice a day, and when asked.
class UpdateController extends Notifier<UpdateStatus> {
  /// Platforms the app updates on; browsers always have the latest.
  static bool get supported =>
      !kIsWeb && (Platform.isLinux || Platform.isAndroid || Platform.isWindows);

  static const interval = Duration(hours: 12);

  Timer? _timer;
  Timer? _first;

  @override
  UpdateStatus build() {
    ref.onDispose(() {
      _timer?.cancel();
      _first?.cancel();
    });
    return const UpdateStatus();
  }

  /// Starts the looks of its own: soon after start and then every
  /// [interval], as the app may run for days in the background.
  void startAutomatic() {
    if (!supported ||
        _timer != null ||
        Platform.environment.containsKey('FLUTTER_TEST')) {
      return;
    }
    _first = Timer(
      const Duration(seconds: 8),
      () => unawaited(_lookByItself()),
    );
    _timer = Timer.periodic(interval, (_) => unawaited(_lookByItself()));
  }

  Future<void> _lookByItself() async {
    final prefs = await UpdatePreferences.load();
    if (!prefs.automatic) return;
    final release = await check();
    if (release == null || release.versionName == prefs.skipped) return;
    state = UpdateStatus(available: release, announced: release);
  }

  /// The newer version, if there is one; the status says what was found.
  Future<Release?> check() async {
    if (state.checking) return null;
    state = UpdateStatus(checking: true, available: state.available);
    try {
      final feed = await ref.read(updateFeedProvider.future);
      if (feed == null) {
        state = const UpdateStatus(failed: true);
        return null;
      }
      final response = await ref
          .read(dioProvider)
          .get<Object?>(
            feed.toString(),
            options: Options(headers: {'Accept': 'application/json'}),
          );
      var data = response.data;
      if (data is String) data = jsonDecode(data);
      final release = Release.fromJson(data);
      if (release == null) {
        state = const UpdateStatus(failed: true);
        return null;
      }
      final newer = release.isNewerThan(appVersion) ? release : null;
      state = UpdateStatus(available: newer, upToDate: newer == null);
      return newer;
    } catch (error) {
      debugPrint('Update check failed: $error');
      state = UpdateStatus(failed: true, available: state.available);
      return null;
    }
  }

  /// The offer on screen has been made.
  void announcedShown() {
    if (state.announced == null) return;
    state = UpdateStatus(available: state.available);
  }

  Future<void> setAutomatic(bool on) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(UpdatePreferences._automaticKey, on);
    ref.invalidate(updatePreferencesProvider);
  }

  Future<void> skip(Release release) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(UpdatePreferences._skippedKey, release.versionName);
    ref.invalidate(updatePreferencesProvider);
  }
}

final updatePreferencesProvider = FutureProvider<UpdatePreferences>(
  (ref) => UpdatePreferences.load(),
);
