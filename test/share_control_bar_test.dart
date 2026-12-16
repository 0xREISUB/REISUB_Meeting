import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:v_meeting/desktop/share_overlay.dart';
import 'package:v_meeting/meeting/annotation/annotation_board.dart';
import 'package:v_meeting/meeting/meeting_member.dart';
import 'package:v_meeting/meeting/meeting_session.dart';
import 'package:v_meeting/meeting/widgets/meeting_main_video.dart';
import 'package:v_meeting/meeting/widgets/share_control_bar.dart';
import 'package:v_meeting/settings/meeting_preferences.dart';

import 'screen_share_audio_test.dart' show startShare;
import 'support/meeting_fakes.dart';

void main() {
  testWidgets('the sharing bar works the meeting while it is out of sight', (
    tester,
  ) async {
    final (session, local, _, _) = await startShare(
      asked: true,
      captured: true,
    );
    var microphoneTaps = 0;
    var backTaps = 0;
    var hideTaps = 0;
    await tester.pumpWidget(
      localized(
        SharingScreenView(
          session: session,
          window: ShareWindow()..mode = ShareWindowMode.bar,
          onToggleMicrophone: () => microphoneTaps++,
          onBackToMeeting: () => backTaps++,
          onHide: () => hideTaps++,
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('share-bar-microphone')));
    expect(microphoneTaps, 1);

    final cameraWasOn = session.isCameraEnabled;
    await tester.tap(find.byKey(const ValueKey('share-bar-camera')));
    expect(local.cameraChanges, [!cameraWasOn]);

    await tester.tap(find.byKey(const ValueKey('share-bar-computer-audio')));
    await tester.pump();
    expect(session.computerAudioShared, isFalse);

    // Only the bar is on screen: the pen goes back to the meeting, on.
    expect(session.annotations.isSharer, isTrue);
    await tester.tap(find.byKey(const ValueKey('share-bar-draw')));
    await tester.pump();
    expect(backTaps, 1);
    expect(session.annotations.tool, AnnotationTool.pen);
    expect(find.byKey(const ValueKey('annotation-pen')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('share-bar-back')));
    expect(backTaps, 2);

    await tester.tap(find.byKey(const ValueKey('share-bar-hide')));
    expect(hideTaps, 1);

    await tester.tap(find.byKey(const ValueKey('share-bar-stop')));
    await tester.pump();
    expect(session.isSharingScreen, isFalse);
    expect(local.publications[TrackSource.screenShareVideo], isNull);
    expect(session.annotations.board.sharer, isNull);
    session.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('covering the screen, the bar draws over it', (tester) async {
    final (session, local, _, _) = await startShare(
      asked: false,
      captured: true,
    );
    final window = ShareWindow()..mode = ShareWindowMode.cover;
    await tester.pumpWidget(
      localized(
        SharingScreenView(
          session: session,
          window: window,
          onToggleMicrophone: () {},
          onBackToMeeting: () {},
        ),
      ),
    );
    expect(find.byKey(const ValueKey('annotation-pen')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('share-bar-draw')));
    await tester.pump();
    expect(session.annotations.tool, AnnotationTool.pen);
    expect(find.byKey(const ValueKey('annotation-pen')), findsOneWidget);

    // The sharer lets the others draw; then it goes out on the data channel.
    await tester.tap(find.byKey(const ValueKey('annotation-let-others-draw')));
    await tester.pump();
    expect(session.annotations.board.viewersMayDraw, isTrue);
    // The server was asked first: it decides who may send drawings.
    expect((session.api as ModerationApi).drawingChanges, [
      (local.identity, true),
    ]);
    final (data, topic, _) = local.published.last;
    expect(topic, annotationTopic);
    expect(decodeAnnotation(data), {'t': 'open', 'v': true});

    // Linux cannot hide the bar from the shared picture: it says so.
    expect(find.byIcon(Icons.visibility_rounded), findsOneWidget);
    session.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  test('the sharing bar can be turned off for good', () async {
    SharedPreferences.setMockInitialValues({});
    expect((await MeetingPreferences.load()).showShareBar, isTrue);
    await MeetingPreferences.save(showShareBar: false);
    expect((await MeetingPreferences.load()).showShareBar, isFalse);
  });

  group('pen over a shared screen', () {
    const sharedScreen = MemberEntry(
      id: 'remote',
      name: 'Ayşe',
      identity: 'sharer',
      isLocal: false,
      isMicEnabled: true,
      isScreenShare: true,
    );

    Future<AnnotationController> show(
      WidgetTester tester, {
      required bool allowed,
    }) async {
      final controller = AnnotationController(
        send: (_, {to}) {},
        localIdentity: () => 'viewer',
      )..setSharer('sharer');
      if (allowed) {
        controller.receive(
          'sharer',
          encodeAnnotation({'t': 'open', 'v': true}),
        );
      }
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        localized(
          Scaffold(
            body: MeetingMainVideo(
              member: sharedScreen,
              annotations: controller,
            ),
          ),
        ),
      );
      return controller;
    }

    testWidgets('is offered to a viewer the sharer allows', (tester) async {
      final controller = await show(tester, allowed: true);
      await tester.tap(find.byKey(const ValueKey('annotation-open')));
      await tester.pump();
      expect(controller.tool, AnnotationTool.pen);
      expect(find.byKey(const ValueKey('annotation-pen')), findsOneWidget);
      // Not the sharer's choices.
      expect(
        find.byKey(const ValueKey('annotation-let-others-draw')),
        findsNothing,
      );

      // The sharer stops it: the tools go.
      controller.receive('sharer', encodeAnnotation({'t': 'open', 'v': false}));
      await tester.pump();
      expect(find.byKey(const ValueKey('annotation-pen')), findsNothing);
      expect(find.byKey(const ValueKey('annotation-open')), findsNothing);
    });

    testWidgets('chosen on the sharing bar, opens its tools here', (
      tester,
    ) async {
      final controller = await show(tester, allowed: true);
      controller.setTool(AnnotationTool.pen);
      await tester.pump();
      expect(find.byKey(const ValueKey('annotation-pen')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('annotation-done')));
      await tester.pump();
      expect(controller.tool, AnnotationTool.none);
      expect(find.byKey(const ValueKey('annotation-open')), findsOneWidget);
    });

    testWidgets('is not offered before the sharer allows it', (tester) async {
      await show(tester, allowed: false);
      expect(find.byKey(const ValueKey('annotation-open')), findsNothing);
    });
  });
}
