import 'package:shared_preferences/shared_preferences.dart';

class MediaPreferences {
  const MediaPreferences({this.microphoneId, this.cameraId, this.speakerId});

  final String? microphoneId;
  final String? cameraId;

  /// Where the meeting plays; null for the system's choice.
  final String? speakerId;

  static Future<MediaPreferences> load() async {
    final prefs = await SharedPreferences.getInstance();
    return MediaPreferences(
      microphoneId: prefs.getString('media.microphone'),
      cameraId: prefs.getString('media.camera'),
      speakerId: prefs.getString('media.speaker'),
    );
  }

  static Future<void> select({required bool camera, String? deviceId}) =>
      _save(camera ? 'media.camera' : 'media.microphone', deviceId);

  static Future<void> selectSpeaker(String? deviceId) =>
      _save('media.speaker', deviceId);

  static Future<void> _save(String key, String? deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    if (deviceId == null || deviceId.isEmpty) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, deviceId);
    }
  }
}
