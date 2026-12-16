import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:v_meeting/meeting/widgets/meeting_settings_dialog.dart';
import 'package:v_meeting/settings/device_test_session.dart';
import 'package:v_meeting/settings/media_preferences.dart';
import 'package:v_meeting/settings/speaker_output.dart';
import 'package:v_meeting/settings/speaker_test_screen.dart';

import 'support/meeting_fakes.dart';

rtc.MediaDeviceInfo device(String id, String kind, [String? label]) =>
    rtc.MediaDeviceInfo(deviceId: id, label: label ?? id, kind: kind);

class Outputs {
  Outputs(this.list);

  final List<rtc.MediaDeviceInfo> list;
  final selected = <String>[];

  late final output = SpeakerOutput(
    enumerateDevices: () async => list,
    selectOutput: (id) async => selected.add(id),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('SpeakerOutput', () {
    final outputs = [
      device('mic', 'audioinput'),
      device('default', 'audiooutput', 'Default'),
      device('hdmi', 'audiooutput', 'HDMI'),
      device('hdmi', 'audiooutput', 'HDMI'),
      device('', 'audiooutput'),
    ];

    test('lists each speaker once', () async {
      final ids = [
        for (final d in await Outputs(outputs).output.devices()) d.deviceId,
      ];
      expect(ids, ['default', 'hdmi']);
    });

    test('the system choice is the speaker listed first', () async {
      final fake = Outputs(outputs);
      await fake.output.select('hdmi');
      await fake.output.select(null);
      expect(fake.selected, ['hdmi', 'default']);
    });

    test(
      'plays through the saved speaker, and none when none is saved',
      () async {
        final fake = Outputs(outputs);
        await fake.output.applySaved();
        expect(fake.selected, isEmpty);
        await MediaPreferences.selectSpeaker('hdmi');
        await fake.output.applySaved();
        expect(fake.selected, ['hdmi']);
      },
    );

    test('a speaker gone leaves the sound where it is', () async {
      final output = SpeakerOutput(
        enumerateDevices: () async => outputs,
        selectOutput: (_) async => throw Exception('Not found device id'),
      );
      await MediaPreferences.selectSpeaker('unplugged');
      await output.applySaved();
    });
  });

  testWidgets('choosing a speaker plays through it and keeps it', (
    tester,
  ) async {
    final fake = Outputs([
      device('default', 'audiooutput', 'Default'),
      device('hdmi', 'audiooutput', 'HDMI ekran'),
    ]);
    var echoes = 0;
    await tester.pumpWidget(
      localized(
        SpeakerTestScreen(
          output: fake.output,
          startEcho: (_) async {
            echoes++;
            return DeviceTestSession();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('HDMI ekran').last);
    await tester.pumpAndSettle();
    expect(fake.selected, ['hdmi']);
    expect((await MediaPreferences.load()).speakerId, 'hdmi');

    // Listening to yourself: the echo goes to the chosen speaker too.
    await tester.tap(find.byKey(const ValueKey('speaker-echo')));
    await tester.pump();
    expect(echoes, 1);
    await tester.pump(const Duration(seconds: 3));
    expect(fake.selected.length, greaterThan(1));
    expect(fake.selected.toSet(), {'hdmi'});
    await tester.tap(find.byKey(const ValueKey('speaker-echo')));
    await tester.pumpAndSettle();
  });

  testWidgets('in a meeting only the choice is offered', (tester) async {
    await tester.pumpWidget(
      localized(SpeakerTestScreen(inMeeting: true, output: Outputs([]).output)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('speaker-echo')), findsNothing);
  });

  testWidgets('the meeting settings open the speaker choice', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      localized(AudioVideoSettingsDialog(onChooseSpeaker: () => opened++)),
    );
    await tester.tap(find.byKey(const ValueKey('meeting-speaker')));
    expect(opened, 1);
  });
}
