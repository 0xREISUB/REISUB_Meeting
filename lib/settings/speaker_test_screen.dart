import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;
import 'package:material_ui/material_ui.dart';
import 'package:v_meeting/l10n/app_localizations.dart';
import 'package:v_meeting/meeting/meeting_media.dart';
import 'package:v_meeting/widgets/glass.dart';

import 'device_test_session.dart';
import 'media_preferences.dart';
import 'speaker_output.dart';

/// Chooses the speaker the meeting plays through, and outside a meeting lets
/// you hear yourself through it.
class SpeakerTestScreen extends StatefulWidget {
  const SpeakerTestScreen({
    super.key,
    this.inMeeting = false,
    this.output,
    this.startEcho,
  });

  /// In a meeting the microphone is the meeting's: only the choice is
  /// offered, and the others' voices tell whether it works.
  final bool inMeeting;
  final SpeakerOutput? output;

  /// Starts the microphone whose sound plays back; for tests.
  final Future<DeviceTestSession> Function(String? microphoneId)? startEcho;

  @override
  State<SpeakerTestScreen> createState() => _SpeakerTestScreenState();
}

class _SpeakerTestScreenState extends State<SpeakerTestScreen>
    with WidgetsBindingObserver {
  late final SpeakerOutput _output = widget.output ?? SpeakerOutput();
  List<rtc.MediaDeviceInfo> _devices = [];
  String? _selected;
  bool _loading = true;
  bool _busy = false;
  Object? _error;
  bool _selectFailed = false;
  DeviceTestSession? _echo;
  Timer? _levelTimer;
  double? _level;
  bool _disposed = false;

  bool get _active => mounted && !_disposed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_stopEcho());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(_stopEcho());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final saved = (await MediaPreferences.load()).speakerId;
      final devices = await _output.devices();
      if (!_active) return;
      setState(() {
        _devices = devices;
        _selected = saved;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (_active) {
        setState(() {
          _loading = false;
          _error = error;
        });
      }
    }
  }

  Future<void> _select(String? value) async {
    final selected = value == null || value.isEmpty ? null : value;
    setState(() {
      _busy = true;
      _selectFailed = false;
    });
    try {
      await _output.select(selected);
      await MediaPreferences.selectSpeaker(selected);
      if (_active) setState(() => _selected = selected);
    } catch (_) {
      if (_active) setState(() => _selectFailed = true);
    } finally {
      if (_active) setState(() => _busy = false);
    }
  }

  Future<void> _startEcho() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final microphoneId = (await MediaPreferences.load()).microphoneId;
      final echo = await (widget.startEcho ?? _defaultEcho)(microphoneId);
      if (!_active) {
        await echo.stop();
        return;
      }
      _echo = echo;
      // The echo starts playing once the loop connects, on the system's
      // speaker: then to the chosen one.
      unawaited(_followChoice(echo));
      _levelTimer = Timer.periodic(
        const Duration(milliseconds: 150),
        (_) => unawaited(_readLevel()),
      );
    } catch (error) {
      if (_active) setState(() => _error = error);
    } finally {
      if (_active) setState(() => _busy = false);
    }
  }

  Future<void> _followChoice(DeviceTestSession echo) async {
    for (final wait in const [
      Duration.zero,
      Duration(seconds: 1),
      Duration(seconds: 2),
    ]) {
      await Future<void>.delayed(wait);
      if (!identical(echo, _echo) || _selected == null) return;
      try {
        await _output.select(_selected);
      } catch (_) {
        if (_active) setState(() => _selectFailed = true);
        return;
      }
    }
  }

  /// The microphone test's own loop within the app: what it hears comes
  /// back through the speaker.
  static Future<DeviceTestSession> _defaultEcho(String? microphoneId) =>
      DeviceTestSession.start(camera: false, deviceId: microphoneId);

  Future<void> _readLevel() async {
    final echo = _echo;
    if (echo == null) return;
    try {
      final level = await echo.readLevel();
      if (_active && identical(echo, _echo)) setState(() => _level = level);
    } catch (_) {
      // A closing test has no level.
    }
  }

  Future<void> _stopEcho() async {
    _levelTimer?.cancel();
    _levelTimer = null;
    final echo = _echo;
    _echo = null;
    if (_active) setState(() => _level = null);
    await echo?.stop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = l10n.speakerName;
    final echoing = _echo != null;
    final selectedMissing =
        _selected != null && !_devices.any((d) => d.deviceId == _selected);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l10n.deviceTestTitle(name)),
        leading: widget.inMeeting
            ? CloseButton(onPressed: () => Navigator.pop(context))
            : null,
      ),
      body: GlassBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                widget.inMeeting
                    ? l10n.speakerOutputHint
                    : l10n.speakerSettingsHint,
              ),
              const SizedBox(height: 20),
              if (_loading) const LinearProgressIndicator(),
              DropdownButtonFormField<String>(
                key: ValueKey('speaker:$_selected:${_devices.length}'),
                initialValue: _selected ?? '',
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.devicePreference(name),
                ),
                items: [
                  DropdownMenuItem(value: '', child: Text(l10n.systemDefault)),
                  if (selectedMissing)
                    DropdownMenuItem(
                      value: _selected,
                      child: Text(l10n.savedDeviceMissing),
                    ),
                  for (final (index, device) in _devices.indexed)
                    DropdownMenuItem(
                      value: device.deviceId,
                      child: Text(
                        device.label.isEmpty
                            ? l10n.deviceNumber(name, index + 1)
                            : device.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _busy || _loading ? null : _select,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _busy || _loading ? null : _load,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.refreshDevices),
                ),
              ),
              if (_selectFailed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    l10n.speakerSelectFailed,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (!widget.inMeeting) ...[
                const SizedBox(height: 8),
                Text(l10n.speakerEchoHint),
                const SizedBox(height: 12),
                if (echoing) ...[
                  LinearProgressIndicator(
                    value: _level == null ? 0 : math.sqrt(_level!),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      mediaCaptureError(_error!, camera: false, l10n: l10n),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                FilledButton.icon(
                  key: const ValueKey('speaker-echo'),
                  onPressed: _busy
                      ? null
                      : echoing
                      ? _stopEcho
                      : _startEcho,
                  icon: Icon(echoing ? Icons.stop : Icons.hearing_rounded),
                  label: Text(echoing ? l10n.stopTest : l10n.speakerEchoStart),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
