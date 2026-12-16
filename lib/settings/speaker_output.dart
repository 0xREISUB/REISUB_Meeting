import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;

import 'media_preferences.dart';

/// Where the meeting's voices play.
///
/// On computers and Android, WebRTC plays every voice of the app through one
/// output device, so a choice holds for the whole app at once, meetings in
/// progress included. A sound that starts afresh plays on the system's
/// speaker again, though (seen with PulseAudio): the choice is made again
/// whenever playing starts. Browsers choose per page, and iOS routes by
/// itself: there the system decides.
class SpeakerOutput {
  SpeakerOutput({
    Future<List<rtc.MediaDeviceInfo>> Function()? enumerateDevices,
    Future<void> Function(String)? selectOutput,
  }) : _enumerateDevices =
           enumerateDevices ?? rtc.navigator.mediaDevices.enumerateDevices,
       _selectOutput = selectOutput ?? rtc.Helper.selectAudioOutput;

  final Future<List<rtc.MediaDeviceInfo>> Function() _enumerateDevices;
  final Future<void> Function(String) _selectOutput;

  static bool get supported =>
      !kIsWeb && defaultTargetPlatform != TargetPlatform.iOS;

  /// The speakers, headphones and the like, each once.
  Future<List<rtc.MediaDeviceInfo>> devices() async {
    final unique = <String, rtc.MediaDeviceInfo>{};
    for (final device in await _enumerateDevices()) {
      if (device.kind == 'audiooutput' && device.deviceId.isNotEmpty) {
        unique.putIfAbsent(device.deviceId, () => device);
      }
    }
    return unique.values.toList();
  }

  /// Plays through [deviceId]; null goes back to the system's choice, which
  /// is listed first (the default device on computers, the preferred route on
  /// Android).
  Future<void> select(String? deviceId) async {
    if (!supported) return;
    var id = deviceId;
    if (id == null || id.isEmpty) {
      final all = await devices();
      if (all.isEmpty) return;
      id = all.first.deviceId;
    }
    await _selectOutput(id);
  }

  /// Plays through the saved choice, if any; a device no longer there
  /// leaves the sound where it is.
  Future<void> applySaved() async {
    if (!supported) return;
    try {
      final saved = (await MediaPreferences.load()).speakerId;
      if (saved != null) await select(saved);
    } catch (error) {
      debugPrint('Speaker not chosen: $error');
    }
  }
}
