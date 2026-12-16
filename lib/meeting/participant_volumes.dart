import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:livekit_client/livekit_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How loud each person plays on this device, from silent to four times as
/// loud as they arrive, for someone whose microphone is quiet: twice as loud
/// is only +6 dB, little to the ear. Someone already loud clips well before
/// the top. Kept per person,
/// so the next meeting with them starts at the same level.
///
/// WebRTC sets the gain of each received audio track (0–10 on computers and
/// Android); browsers play through audio elements, which go no louder than
/// as received, so there is no control there.
class ParticipantVolumes extends ChangeNotifier {
  ParticipantVolumes({
    Future<void> Function(rtc.MediaStreamTrack track, double volume)?
    setTrackVolume,
  }) : _setTrackVolume =
           setTrackVolume ??
           ((track, volume) => rtc.Helper.setVolume(volume, track));

  static bool get supported => !kIsWeb;

  static const normal = 1.0;
  static const loudest = 4.0;

  static const _prefix = 'meeting.volume.';

  final Future<void> Function(rtc.MediaStreamTrack track, double volume)
  _setTrackVolume;
  final _volumes = <String, double>{};

  /// The person behind a LiveKit identity: `user-11` for
  /// `user-11-<session>`, which changes with every join.
  static String personOf(String identity) =>
      RegExp(r'^(user-\d+)-').firstMatch(identity)?.group(1) ?? identity;

  double of(String identity) => _volumes[personOf(identity)] ?? normal;

  /// The levels saved before.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys()) {
        if (!key.startsWith(_prefix)) continue;
        final value = prefs.getDouble(key);
        if (value != null) {
          _volumes[key.substring(_prefix.length)] = value.clamp(0, loudest);
        }
      }
      notifyListeners();
    } catch (error) {
      debugPrint('Volumes not loaded: $error');
    }
  }

  /// Sets how loud [identity] plays and applies it to what they send now.
  Future<void> set(
    String identity,
    double volume, {
    RemoteParticipant? participant,
  }) async {
    final person = personOf(identity);
    final value = volume.clamp(0.0, loudest);
    if (value == normal) {
      _volumes.remove(person);
    } else {
      _volumes[person] = value;
    }
    notifyListeners();
    if (participant != null) await applyTo(participant);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value == normal) {
        await prefs.remove('$_prefix$person');
      } else {
        await prefs.setDouble('$_prefix$person', value);
      }
    } catch (error) {
      debugPrint('Volume not saved: $error');
    }
  }

  /// Applies the level to every sound [participant] sends: the microphone
  /// and a shared screen's audio.
  Future<void> applyTo(RemoteParticipant participant) async {
    for (final publication in participant.audioTrackPublications) {
      final track = publication.track;
      if (track != null) await applyTrack(participant.identity, track);
    }
  }

  /// A new sound from [identity] arrives at full level: set it to theirs.
  Future<void> applyTrack(String identity, Track track) async {
    if (!supported) return;
    // A track starts at the normal level: nothing to do for someone left
    // there, unless this track was set otherwise before.
    if (!_volumes.containsKey(personOf(identity)) && _applied[track] == null) {
      return;
    }
    final volume = of(identity);
    try {
      await _setTrackVolume(track.mediaStreamTrack, volume);
      _applied[track] = volume;
    } catch (error) {
      debugPrint('Volume not applied: $error');
    }
  }

  final _applied = Expando<double>();
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
