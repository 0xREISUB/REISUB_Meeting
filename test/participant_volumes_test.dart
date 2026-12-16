import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:v_meeting/meeting/meeting_member.dart';
import 'package:v_meeting/meeting/members_screen.dart';
import 'package:v_meeting/meeting/participant_volumes.dart';

import 'support/meeting_fakes.dart';

const ali = 'user-7-4b1f0c2e-0000-4000-8000-000000000001';
const aliAgain = 'user-7-9d3a7e51-0000-4000-8000-000000000002';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('ParticipantVolumes', () {
    test('a level belongs to the person, not the session', () async {
      final volumes = ParticipantVolumes();
      expect(ParticipantVolumes.personOf(ali), 'user-7');
      expect(ParticipantVolumes.personOf('guest'), 'guest');
      expect(volumes.of(ali), 1.0);
      await volumes.set(ali, 1.5);
      expect(volumes.of(aliAgain), 1.5);
    });

    test('stays between 0 and four times as loud, and is kept', () async {
      await ParticipantVolumes().set(ali, 9);
      final next = ParticipantVolumes();
      await next.load();
      expect(next.of(ali), ParticipantVolumes.loudest);

      await next.set(ali, -1);
      expect(next.of(ali), 0);
      // Back to normal leaves nothing saved.
      await next.set(ali, 1);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getKeys().where((key) => key.startsWith('meeting.volume')),
        isEmpty,
      );
    });
  });

  testWidgets('the members list turns someone up past 100%', (tester) async {
    final volumes = ParticipantVolumes();
    final changes = <(String, double)>[];
    await tester.pumpWidget(
      localized(
        Scaffold(
          body: ListenableBuilder(
            listenable: volumes,
            builder: (context, _) => MembersScreen(
              members: const [
                MemberEntry(
                  id: 'me',
                  identity: 'user-1-me',
                  name: 'Ben',
                  isLocal: true,
                  isMicEnabled: true,
                ),
                MemberEntry(
                  id: 'ali',
                  identity: ali,
                  name: 'Ali',
                  isLocal: false,
                  isMicEnabled: true,
                ),
              ],
              volumes: volumes,
              onVolumeChange: (identity, volume) async {
                changes.add((identity, volume));
                await volumes.set(identity, volume);
              },
            ),
          ),
        ),
      ),
    );
    // Only for others: one's own voice does not play here.
    expect(find.byKey(const ValueKey('volume-user-1-me')), findsNothing);
    expect(find.byKey(const ValueKey('volume-slider-$ali')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('volume-$ali')));
    await tester.pumpAndSettle();
    final slider = find.byKey(const ValueKey('volume-slider-$ali'));
    expect(tester.widget<Slider>(slider).max, 4.0);
    expect(find.text('100%'), findsOneWidget);

    // The far right end is four times as loud.
    final box = tester.getRect(slider);
    await tester.tapAt(Offset(box.right - 4, box.center.dy));
    await tester.pumpAndSettle();
    expect(changes.last, (ali, 4.0));
    expect(find.text('400%'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('volume-reset-$ali')));
    await tester.pumpAndSettle();
    expect(changes.last, (ali, 1.0));
    expect(find.text('100%'), findsOneWidget);
  });
}
