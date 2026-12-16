import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:livekit_client/livekit_client.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:v_meeting/meeting/web_wake_lock.dart';
import 'package:v_meeting/settings/speaker_output.dart';

/// Creates the LiveKit room for a meeting. Tests override this with a fake.
final meetingRoomFactoryProvider = Provider<Room Function()>(
  (ref) => createMeetingRoom,
);

/// Operating-system services the meeting needs. Tests override this to avoid
/// real permission prompts.
final meetingPlatformProvider = Provider<MeetingPlatform>(
  (ref) => const MeetingPlatform(),
);

Room createMeetingRoom() => Room(
  roomOptions: const RoomOptions(
    adaptiveStream: true,
    dynacast: true,
    // Reduce camera/encoder load while keeping lower simulcast layers
    // available for participants on slower connections.
    defaultCameraCaptureOptions: CameraCaptureOptions(
      params: VideoParametersPresets.h540_169,
    ),
  ),
);

/// How a desktop can capture computer audio together with the screen.
enum SystemAudioSupport {
  /// No computer audio capture.
  none,

  /// Windows: every app except this one, or only the shared window's app.
  excludesMeeting,

  /// Linux: everything the speakers play, including the meeting itself.
  includesMeeting,
}

/// What the user picked in the screen picker.
class ScreenShareChoice {
  const ScreenShareChoice({
    required this.sourceId,
    required this.shareAudio,
    this.isWindow = false,
  });

  final String sourceId;
  final bool shareAudio;

  /// Whether one window is shared rather than a whole screen.
  final bool isWindow;
}

/// Text for an Android foreground-service notification.
typedef NotificationText = ({String channelName, String title, String body});

class MeetingPlatform {
  const MeetingPlatform();

  static const _display = MethodChannel('reisub_meeting/display');

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool get isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS);

  SystemAudioSupport get systemAudioSupport {
    if (kIsWeb) return SystemAudioSupport.none;
    return switch (defaultTargetPlatform) {
      TargetPlatform.windows => SystemAudioSupport.excludesMeeting,
      TargetPlatform.linux => SystemAudioSupport.includesMeeting,
      _ => SystemAudioSupport.none,
    };
  }

  /// Lists screens and windows on desktop platforms.
  rtc.DesktopCapturer get desktopCapturer => rtc.desktopCapturer;

  /// Publishes the shared screen and returns the video's publication.
  ///
  /// Where computer audio can be captured it always is, and is published
  /// muted when [shareAudio] is off, so it can be turned on during the share
  /// without restarting it. Elsewhere audio comes only when asked for.
  Future<LocalTrackPublication?> publishScreenShare(
    LocalParticipant local, {
    String? sourceId,
    required bool shareAudio,
  }) async {
    final options = ScreenShareCaptureOptions(
      sourceId: sourceId,
      maxFrameRate: 15,
      captureScreenAudio: shareAudio,
    );
    if (systemAudioSupport == SystemAudioSupport.none) {
      return local.setScreenShareEnabled(
        true,
        captureScreenAudio: shareAudio,
        screenShareCaptureOptions: options,
      );
    }
    final tracks = await LocalVideoTrack.createScreenShareTracksWithAudio(
      options,
    );
    LocalTrackPublication? video;
    try {
      for (final track in tracks.whereType<LocalVideoTrack>()) {
        video = await local.publishVideoTrack(track);
      }
      for (final track in tracks.whereType<LocalAudioTrack>()) {
        if (!shareAudio) {
          // A track only goes quiet once it runs: started here, it is
          // published already muted and nothing is heard in between.
          await track.start();
          await track.mute(stopOnMute: false);
        }
        await local.publishAudioTrack(track);
      }
    } catch (_) {
      for (final track in tracks) {
        await track.stop();
      }
      rethrow;
    }
    return video;
  }

  /// Asks for everything the meeting needs before it connects, one prompt
  /// after another. Prompts that open while the meeting is connecting, or
  /// two requests at once, can drop the connection on Android.
  ///
  /// The microphone is always asked for: the background service can only
  /// keep it running if it was allowed when the service started. Denials are
  /// reported later, when a device is turned on.
  Future<void> requestMeetingPermissions({required bool camera}) async {
    if (_isAndroid) {
      // Android 12+ needs Bluetooth for headsets, and Android 13+ hides the
      // meeting notification without the notification permission.
      await _quietly(
        () => [
          Permission.notification,
          Permission.bluetoothConnect,
          Permission.microphone,
          if (camera) Permission.camera,
        ].request(),
      );
    } else if (kIsWeb) {
      // Separate requests, so that refusing the camera keeps the microphone.
      await _quietly(() => _askBrowser({'audio': true}));
      if (camera) await _quietly(() => _askBrowser({'video': true}));
    }
  }

  /// Opens and immediately closes a device so the browser asks now; it
  /// remembers the answer for this page.
  static Future<void> _askBrowser(Map<String, dynamic> constraints) async {
    final stream = await rtc.navigator.mediaDevices.getUserMedia(constraints);
    for (final track in stream.getTracks()) {
      await track.stop();
    }
    await stream.dispose();
  }

  /// Asks Android for screen capture consent. Other platforms need none.
  Future<bool> requestScreenCapturePermission() async =>
      !_isAndroid || await rtc.Helper.requestCapturePermission();

  Future<void> setFullscreen(bool enabled) async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Use Android's insets controller directly for target SDK 36 as well.
      await _display.invokeMethod<void>('setFullscreen', enabled);
    } else {
      await SystemChrome.setEnabledSystemUIMode(
        enabled ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
      );
    }
  }

  /// Android requires a foreground service while the screen is captured.
  /// Returns whether a service was started.
  Future<bool> startScreenShareService(NotificationText text) async {
    if (!_isAndroid) return false;
    await _display.invokeMethod<void>('startScreenShareService', {
      'channelName': text.channelName,
      'title': text.title,
      'body': text.body,
    });
    return true;
  }

  Future<void> stopScreenShareService() =>
      _display.invokeMethod<void>('stopScreenShareService');

  /// Android: keeps the app, its microphone and the meeting's audio running
  /// while it is in the background, with an ongoing notification.
  /// Plays the meeting through the speaker chosen in the settings.
  Future<void> applySpeakerChoice() => SpeakerOutput().applySaved();

  Future<void> startMeetingService(NotificationText text) async {
    if (!_isAndroid) return;
    await _quietly(
      () => _display.invokeMethod<void>('startMeetingService', {
        'channelName': text.channelName,
        'title': text.title,
        'body': text.body,
      }),
    );
  }

  Future<void> stopMeetingService() async {
    if (_isAndroid) {
      await _quietly(() => _display.invokeMethod<void>('stopMeetingService'));
    }
  }

  /// No screen timeout while a meeting is on screen: Android natively, and
  /// in browsers that support the Screen Wake Lock API.
  Future<void> setKeepScreenOn(bool enabled) async {
    if (kIsWeb) {
      await _quietly(() => setWebWakeLock(enabled));
    } else if (_isAndroid) {
      await _quietly(
        () => _display.invokeMethod<void>('setKeepScreenOn', enabled),
      );
    }
  }

  /// Android: sends the app to the background, like the Home button, so the
  /// back button does not end the meeting.
  Future<void> moveToBackground() async {
    if (_isAndroid) {
      await _quietly(() => _display.invokeMethod<bool>('moveToBackground'));
    }
  }

  /// Background support must never break the meeting itself.
  static Future<void> _quietly(Future<Object?> Function() action) async {
    try {
      await action();
    } catch (_) {}
  }
}
