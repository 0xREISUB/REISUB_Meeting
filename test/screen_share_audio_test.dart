import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:v_meeting/l10n/localized_error.dart';
import 'package:v_meeting/meeting/meeting_api.dart';
import 'package:v_meeting/meeting/meeting_platform.dart';
import 'package:v_meeting/meeting/meeting_session.dart';

import 'support/meeting_fakes.dart';

/// A publication whose mute can be switched, as the computer audio's is.
class SwitchablePublication extends TestPublication {
  SwitchablePublication(super.sid, {this.isMuted = false});

  bool isMuted;
  final stopOnMuteValues = <bool>[];

  @override
  bool get muted => isMuted;

  @override
  Future<void> mute({bool stopOnMute = true}) async {
    stopOnMuteValues.add(stopOnMute);
    isMuted = true;
  }

  @override
  Future<void> unmute({bool stopOnMute = true}) async {
    stopOnMuteValues.add(stopOnMute);
    isMuted = false;
  }
}

class ScreenLocal extends TestLocal {
  @override
  ParticipantPermissions get permissions =>
      const ParticipantPermissions(canPublish: true);

  @override
  Future<LocalTrackPublication?> setScreenShareEnabled(
    bool enabled, {
    bool? captureScreenAudio,
    ScreenShareCaptureOptions? screenShareCaptureOptions,
  }) async {
    if (!enabled) {
      publications
        ..remove(TrackSource.screenShareVideo)
        ..remove(TrackSource.screenShareAudio);
    }
    return null;
  }
}

/// A desktop whose computer audio is captured only when [capturesAudio], as
/// one without a working loopback capture would.
class DesktopPlatform extends TestPlatform {
  DesktopPlatform({required this.capturesAudio});

  final bool capturesAudio;
  final shareAudioRequests = <bool>[];

  @override
  bool get isDesktop => true;

  @override
  Future<LocalTrackPublication?> publishScreenShare(
    LocalParticipant local, {
    String? sourceId,
    required bool shareAudio,
  }) async {
    shareAudioRequests.add(shareAudio);
    final screen = local as ScreenLocal;
    final video = TestPublication('screen');
    screen.publications[TrackSource.screenShareVideo] = video;
    if (capturesAudio) {
      screen.publications[TrackSource.screenShareAudio] = SwitchablePublication(
        'screen-audio',
        isMuted: !shareAudio,
      );
    }
    return video;
  }
}

class PickingUi implements MeetingUi {
  PickingUi(this.choice);

  final ScreenShareChoice choice;
  final messages = <Object>[];

  @override
  Future<ScreenShareChoice?> pickDesktopScreen() async => choice;

  @override
  void showMessage(Object message) => messages.add(message);

  @override
  Future<bool> confirmUnmute() async => false;

  @override
  void exitMeeting(MeetingExitReason reason) {}

  @override
  NotificationText screenShareNotification() =>
      (channelName: '', title: '', body: '');

  @override
  NotificationText meetingNotification() =>
      (channelName: '', title: '', body: '');
}

class SharingApi extends ModerationApi {
  @override
  Future<MeetingState> startScreenShare(String roomId, String identity) async =>
      MeetingState(screenShareIdentity: identity);

  @override
  Future<MeetingState> stopScreenShare(String roomId, String identity) async =>
      const MeetingState();
}

/// Starts a desktop screen share in a fresh meeting.
Future<(MeetingSession, ScreenLocal, DesktopPlatform, PickingUi)> startShare({
  required bool asked,
  required bool captured,
}) async {
  final local = ScreenLocal();
  final platform = DesktopPlatform(capturesAudio: captured);
  final ui = PickingUi(ScreenShareChoice(sourceId: '1', shareAudio: asked));
  final session = MeetingSession(
    room: TestRoom(local: local),
    api: SharingApi(),
    platform: platform,
    ui: ui,
    credentials: guestCredentials,
    showEntryGate: false,
  );
  session.connection.markConnected();
  await session.toggleScreenShare();
  return (session, local, platform, ui);
}

void main() {
  for (final audioCase in [
    (asked: true, captured: false, warned: true, shared: null),
    (asked: true, captured: true, warned: false, shared: true),
    (asked: false, captured: true, warned: false, shared: false),
  ]) {
    testWidgets(
      'computer audio asked=${audioCase.asked} captured=${audioCase.captured} '
      'warns=${audioCase.warned}',
      (tester) async {
        final (session, _, platform, ui) = await startShare(
          asked: audioCase.asked,
          captured: audioCase.captured,
        );

        expect(session.isSharingScreen, isTrue);
        expect(platform.shareAudioRequests, [audioCase.asked]);
        expect(session.computerAudioShared, audioCase.shared);
        expect(
          ui.messages.whereType<AppException>().map((e) => e.code),
          audioCase.warned ? [AppError.screenShareAudioUnavailable] : isEmpty,
        );
        session.dispose();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
    );
  }

  testWidgets(
    'computer audio turns on and off during a share without stopping',
    (tester) async {
      final (session, local, _, _) = await startShare(
        asked: false,
        captured: true,
      );
      final audio =
          local.publications[TrackSource.screenShareAudio]!
              as SwitchablePublication;

      await session.setComputerAudioShared(true);
      expect(session.computerAudioShared, isTrue);
      await session.setComputerAudioShared(false);
      expect(session.computerAudioShared, isFalse);
      // Stopping the track on mute would restart it as a microphone.
      expect(audio.stopOnMuteValues, [false, false]);
      session.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
  );
}
