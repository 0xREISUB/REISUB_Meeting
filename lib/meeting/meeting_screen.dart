import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';
import 'package:v_meeting/desktop/share_overlay.dart';
import 'package:v_meeting/home/home_screen.dart';
import 'package:v_meeting/l10n/app_localizations.dart';
import 'package:v_meeting/l10n/localized_error.dart';
import 'package:v_meeting/social/realtime.dart' show realtimeConnectorProvider;
import 'package:v_meeting/meeting/annotation/annotation_board.dart';
import 'package:v_meeting/meeting/meeting_api.dart';
import 'package:v_meeting/meeting/meeting_connection.dart';
import 'package:v_meeting/meeting/meeting_display.dart';
import 'package:v_meeting/meeting/meeting_media.dart';
import 'package:v_meeting/meeting/meeting_member.dart';
import 'package:v_meeting/meeting/meeting_platform.dart';
import 'package:v_meeting/meeting/meeting_session.dart';
import 'package:v_meeting/meeting/widgets/share_control_bar.dart';
import 'package:v_meeting/meeting/members_screen.dart';
import 'package:v_meeting/meeting/widgets/meeting_banners.dart';
import 'package:v_meeting/meeting/widgets/meeting_chat_sheet.dart';
import 'package:v_meeting/meeting/widgets/meeting_controls_bar.dart';
import 'package:v_meeting/meeting/widgets/meeting_countdown.dart';
import 'package:v_meeting/meeting/widgets/meeting_notices.dart';
import 'package:v_meeting/meeting/widgets/meeting_joining_overlay.dart';
import 'package:v_meeting/meeting/widgets/meeting_participant.dart';
import 'package:v_meeting/meeting/widgets/meeting_settings_dialog.dart';
import 'package:v_meeting/meeting/widgets/meeting_waiting.dart';
import 'package:v_meeting/meeting/widgets/permissions_dialog.dart';
import 'package:v_meeting/settings/meeting_preferences.dart';
import 'package:v_meeting/meeting/widgets/screen_source_picker.dart';
import 'package:v_meeting/settings/device_test_screen.dart';
import 'package:v_meeting/settings/speaker_output.dart';
import 'package:v_meeting/settings/speaker_test_screen.dart';
import 'package:v_meeting/settings/media_privacy.dart';
import 'package:v_meeting/widgets/glass.dart';
import 'package:v_meeting/meeting/widgets/meeting_dialog.dart';

/// The in-meeting screen. Meeting logic lives in [MeetingSession]; this widget
/// lays out the video, controls and overlays and shows dialogs and sheets.
class MeetingScreen extends ConsumerStatefulWidget {
  const MeetingScreen({
    super.key,
    this.credentials,
    @visibleForTesting this.skipJoiningScreen = false,
  });

  final RoomCredentials? credentials;
  final bool skipJoiningScreen;

  static int _open = 0;

  /// Whether a meeting is on screen; invite links wait until it ends.
  static bool get isOpen => _open > 0;

  static final _leaveCallbacks = <void Function()>{};

  /// Leaves every meeting on screen, as when the window closes to the
  /// background: no camera or microphone stays on out of sight.
  static void leaveAll() {
    for (final leave in [..._leaveCallbacks]) {
      leave();
    }
  }

  @override
  ConsumerState<MeetingScreen> createState() => _MeetingScreenState();
}

class _MeetingScreenState extends ConsumerState<MeetingScreen>
    with WidgetsBindingObserver
    implements MeetingUi {
  late final MeetingSession _session;
  late final MeetingDisplayMode _display;
  Timer? _controlsTimer;
  bool _showControls = true;
  bool _showRoomCode = false;
  int _roomCodeRequests = 0;
  bool _exitDialogOpen = false;

  /// The window as the sharing bar while this computer shares its screen.
  final _shareWindow = ShareWindow();

  /// Whether the user went back to the meeting during their share.
  bool _meetingWhileSharing = false;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    // Starts loading whether to announce newcomers.
    ref.read(meetingPreferencesProvider);
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _onClockTick(),
    );
    WidgetsBinding.instance.addObserver(this);
    MeetingScreen._open++;
    MeetingScreen._leaveCallbacks.add(_leaveNow);
    final platform = ref.read(meetingPlatformProvider);
    _display = MeetingDisplayMode(platform);
    _session = MeetingSession(
      room: ref.read(meetingRoomFactoryProvider)(),
      api: ref.read(meetingApiProvider),
      platform: platform,
      ui: this,
      credentials: widget.credentials,
      showEntryGate: !widget.skipJoiningScreen,
      realtimeConnector: ref.read(realtimeConnectorProvider),
    )..addListener(_onSessionChanged);
    _session.annotations.addListener(_syncShareWindow);
    _scheduleControlsHide();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startBackgroundSupport();
      _session.connect();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _display.enterIfPhone(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _display.onResumed();
        unawaited(_session.resumeCameraFromBackground());
      case AppLifecycleState.paused:
        unawaited(_session.pauseCameraForBackground());
      default:
    }
  }

  /// Keeps the screen awake. The session starts the Android background
  /// service once the meeting's permissions have been asked for.
  void _startBackgroundSupport() {
    unawaited(_session.platform.setKeepScreenOn(true));
  }

  @override
  NotificationText meetingNotification() => (
    channelName: _l10n.meetingNotificationChannel,
    title: _l10n.meetingNotificationTitle,
    body: _l10n.meetingNotificationBody,
  );

  /// System back leaves the meeting running on Android (the app goes to the
  /// background) and asks before leaving elsewhere.
  void _onBack(bool didPop, Object? _) {
    if (didPop) return;
    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      unawaited(_session.platform.moveToBackground());
    } else {
      unawaited(_requestLeaveMeeting());
    }
  }

  @override
  void didChangeMetrics() {
    _display.onMetricsChanged(
      () => mounted && View.of(context).viewInsets.bottom == 0,
    );
  }

  void _onSessionChanged() {
    if (!mounted) return;
    _notices.updateWaiting(
      _session.waitingRoomOn ? _session.waiting : const [],
      notify: ref.read(meetingPreferencesProvider).value?.notifyArrivals,
    );
    // A new count from the server warns at once, not at the next tick.
    if (_session.timeLeft case final left?) _notices.updateTimeLeft(left);
    _syncShareWindow();
    setState(() {});
  }

  /// Turns the window into the sharing bar when this desktop starts
  /// sharing, and back when it stops or the user goes back to the meeting.
  void _syncShareWindow() {
    if (!ShareWindow.supported || !_session.platform.isDesktop) return;
    final choice = _session.screenShareChoice;
    final sharing = _session.isSharingScreen && choice != null;
    // A new share starts as bar, or not at all where the settings say so.
    if (!sharing) _meetingWhileSharing = !_showShareBar;
    final drawing = _session.annotations.tool != AnnotationTool.none;
    final want = !sharing || _meetingWhileSharing
        ? ShareWindowMode.normal
        : choice.isWindow ||
              !ShareWindow.canCover ||
              (ShareWindow.coversOnlyWhileDrawing && !drawing)
        ? ShareWindowMode.bar
        : ShareWindowMode.cover;
    if (want == _shareWindow.mode || want == _wantedShareMode) return;
    _wantedShareMode = want;
    final change = want == ShareWindowMode.normal
        ? _shareWindow.leave()
        : _shareWindow.enter(want, screenId: choice?.sourceId);
    unawaited(
      change.then((_) {
        // Drawings on a screen that is captured with them are in the
        // shared picture already: the viewers paint none over it.
        _session.annotations.setInPicture(
          _shareWindow.mode == ShareWindowMode.cover &&
              !_shareWindow.excludedFromCapture,
        );
        if (_wantedShareMode == want) _wantedShareMode = null;
        if (mounted) setState(() {});
        // Something changed meanwhile: catch up.
        if (mounted) _syncShareWindow();
      }),
    );
  }

  /// The mode a change in progress is heading for.
  ShareWindowMode? _wantedShareMode;

  bool get _showShareBar =>
      ref.read(meetingPreferencesProvider).value?.showShareBar ?? true;

  /// The bar goes away and so does the meeting window, to the dock: the
  /// screen is all the sharer's. The meeting window brings the bar back.
  void _hideShareBar() {
    _backToMeeting();
    unawaited(_shareWindow.settled.then((_) => windowManager.minimize()));
  }

  void _backToMeeting() {
    _meetingWhileSharing = true;
    _syncShareWindow();
  }

  void _openShareBar() {
    _meetingWhileSharing = false;
    _syncShareWindow();
  }

  /// Newcomers and the time limit, announced at the top.
  late final _notices = MeetingNotices()..addListener(_onNoticesChanged);

  void _onNoticesChanged() {
    if (mounted) setState(() {});
  }

  // ---------------------------------------------------------------------------
  // Time limit

  Timer? _countdownTimer;

  void _onClockTick() {
    if (!mounted) return;
    final left = _session.timeLeft;
    if (left == null) return;
    _notices.updateTimeLeft(left);
    // The countdown only shows, and moves, in the last stretch.
    if (left <= MeetingCountdown.window) setState(() {});
  }

  // ---------------------------------------------------------------------------
  // Waiting room

  bool get _notifyArrivals =>
      ref.read(meetingPreferencesProvider).value?.notifyArrivals ?? true;

  Future<void> _answerArrival(
    WaitingPerson person, {
    required bool admit,
  }) async {
    _notices.dismiss(person);
    try {
      await _session.answerWaiting(person, admit: admit);
    } catch (error) {
      if (mounted) _showMessage(localizeError(error, _l10n));
    }
  }

  void _openWaitingSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassSheet(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.55,
          child: ListenableBuilder(
            listenable: _session,
            builder: (context, _) => WaitingListSheet(
              waiting: _session.waiting,
              onAnswer: _session.answerWaiting,
            ),
          ),
        ),
      ),
    );
  }

  void _scheduleControlsHide() {
    _controlsTimer?.cancel();
    _controlsTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  /// A tap on the video shows the controls, or hides them if they are up.
  /// Taps on the controls themselves never reach the video.
  void _toggleMeetingControls() {
    if (_showControls) {
      _controlsTimer?.cancel();
      setState(() => _showControls = false);
      return;
    }
    setState(() => _showControls = true);
    _scheduleControlsHide();
  }

  // ---------------------------------------------------------------------------
  // MeetingUi

  @override
  void exitMeeting(MeetingExitReason reason) {
    if (!mounted) return;
    _controlsTimer?.cancel();
    final notice = switch (reason) {
      MeetingExitReason.left => null,
      MeetingExitReason.endedByYou => _l10n.meetingEndedByYou,
      MeetingExitReason.disconnected =>
        _session.timeLimitReached
            ? _l10n.meetingTimeUp
            : _session.connection.message(_l10n),
    };
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      (_) => false,
    );
    if (notice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!messenger.mounted) return;
        messenger.clearSnackBars();
        messenger.showSnackBar(SnackBar(content: Text(notice)));
      });
    }
  }

  @override
  Future<bool> confirmUnmute() async {
    if (!mounted) return false;
    final accepted = await showMeetingDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l10n.unmuteRequestTitle),
        content: Text(_l10n.unmuteRequestBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_l10n.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_l10n.unmuteMicrophone),
          ),
        ],
      ),
    );
    return accepted == true;
  }

  @override
  void showMessage(Object message) =>
      _showMessage(localizeError(message, _l10n));

  @override
  Future<ScreenShareChoice?> pickDesktopScreen() async {
    if (!mounted) return null;
    final platform = _session.platform;
    return ScreenSourcePicker.show(
      context,
      capturer: platform.desktopCapturer,
      audioSupport: platform.systemAudioSupport,
    );
  }

  @override
  NotificationText screenShareNotification() => (
    channelName: _l10n.screenShareLabel,
    title: _l10n.screenShareNotificationTitle,
    body: _l10n.screenShareNotificationBody,
  );

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------------------------------------------------------
  // Actions

  void _toggleMicrophone() {
    if (_session.microphoneLocked) {
      _showMessage(_l10n.microphoneLocked);
      return;
    }
    unawaited(_session.toggleMicrophone());
  }

  void _leaveNow() => _session.leave(MeetingExitReason.left);

  Future<void> _requestLeaveMeeting() async {
    if (_session.endingRoom || _exitDialogOpen) return;
    // Only people who may end the meeting are asked whether to.
    if (!_session.can(MeetingPermission.endMeeting)) {
      _session.leave(MeetingExitReason.left);
      return;
    }
    final lastOwner = _session.isLastOwner;
    _exitDialogOpen = true;
    final action = await showMeetingDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l10n.leaveMeeting),
        content: Text(
          lastOwner
              ? '${_l10n.hostLeaveBody}\n\n${_l10n.lastOwnerLeaveHint}'
              : _l10n.hostLeaveBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'leave'),
            child: Text(_l10n.leave),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, 'end'),
            child: Text(_l10n.endMeeting),
          ),
        ],
      ),
    );
    _exitDialogOpen = false;
    if (!mounted) return;
    if (action == 'end') {
      await _session.closeRoomForEveryone();
    } else if (action == 'leave') {
      _session.leave(MeetingExitReason.left);
    }
  }

  Future<void> _openPrivacySettings({required bool camera}) async {
    final opened = await openMediaPrivacy(camera: camera);
    if (!opened) _showMessage(_l10n.windowsPrivacyUnavailable);
  }

  void _openMembersSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassSheet(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.65,
          child: ListenableBuilder(
            listenable: Listenable.merge([_session.room, _session.volumes]),
            builder: (context, _) => MembersScreen(
              members: _session.members(localName: _l10n.you),
              viewerPermissions: _session.permissions,
              onMicrophoneChange: _session.moderateMicrophone,
              onRemove: _session.removeMember,
              volumes: _session.volumes,
              onVolumeChange: _session.setMemberVolume,
            ),
          ),
        ),
      ),
    );
  }

  void _openPermissions() {
    unawaited(
      showPermissionsDialog(
        context,
        listenable: _session.room,
        members: () => _session.members(localName: _l10n.you),
        canChange: _session.canChangePermissions,
        onChanged: _session.setPermission,
        onTransferOwnership: _session.isOwner
            ? _session.transferOwnership
            : null,
      ),
    );
  }

  void _openChatSheet() {
    final chat = _session.chat;
    if (chat == null) return;
    chat.setChatOpen(true);
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => MeetingChatSheet(controller: chat),
      ).whenComplete(() => chat.setChatOpen(false)),
    );
  }

  void _openAudioVideoSettings() {
    showMeetingDialog<void>(
      context: context,
      builder: (_) => AudioVideoSettingsDialog(
        onDeviceTest: _openMeetingDeviceTest,
        onChooseSpeaker: SpeakerOutput.supported ? _openSpeakerChoice : null,
      ),
    );
  }

  void _openMeetingSettings() {
    showMeetingDialog<void>(
      context: context,
      builder: (_) => MeetingSettingsDialog(
        listenable: _session,
        waitingRoomOn: () => _session.waitingRoomOn,
        onWaitingRoomChanged: _session.setWaitingRoom,
        notifyArrivals: _notifyArrivals,
        onNotifyArrivalsChanged: (on) => ref
            .read(meetingPreferencesProvider.notifier)
            .change(notifyArrivals: on),
      ),
    );
  }

  /// The speaker changes for the meeting in progress at once.
  void _openSpeakerChoice() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.9,
          child: const SpeakerTestScreen(inMeeting: true),
        ),
      ),
    );
  }

  Future<void> _openMeetingDeviceTest(bool camera) async {
    final test = _session.beginDeviceTest(camera: camera);
    if (test == null) return;
    try {
      await _session.releaseDeviceForTest(test);
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.9,
          child: DeviceTestScreen(
            camera: camera,
            inMeeting: true,
            controller: test.controller,
          ),
        ),
      );
    } catch (error) {
      _showMessage(mediaCaptureError(error, camera: camera, l10n: _l10n));
    } finally {
      await _session.endDeviceTest(test);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    MeetingScreen._open--;
    MeetingScreen._leaveCallbacks.remove(_leaveNow);
    final platform = _session.platform;
    unawaited(platform.setKeepScreenOn(false));
    unawaited(platform.stopMeetingService());
    _controlsTimer?.cancel();
    _countdownTimer?.cancel();
    _notices
      ..removeListener(_onNoticesChanged)
      ..dispose();
    _display.exit();
    unawaited(_shareWindow.leave());
    _session.annotations.removeListener(_syncShareWindow);
    _session
      ..removeListener(_onSessionChanged)
      ..dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Layout

  String? _meetingError(AppLocalizations l10n) {
    final errors = [
      if (_session.connectionError case final error?)
        localizeError(error, l10n),
      if (_session.microphoneError case final error?)
        mediaCaptureError(error, camera: false, l10n: l10n),
      if (_session.cameraError case final error?)
        mediaCaptureError(error, camera: true, l10n: l10n),
    ];
    return errors.isEmpty ? null : errors.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final session = _session;
    final connection = session.connection;
    final members = session.members(localName: l10n.you);
    final mainMember = session.mainMember(members);
    final connectionMessage = connection.message(l10n);
    final meetingError = _meetingError(l10n);
    final roomId = widget.credentials?.roomId;
    final isPhone = MediaQuery.sizeOf(context).shortestSide < 600;

    if (_shareWindow.mode != ShareWindowMode.normal) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: _onBack,
        child: SharingScreenView(
          session: session,
          window: _shareWindow,
          onToggleMicrophone: _toggleMicrophone,
          onBackToMeeting: _backToMeeting,
          onHide: _hideShareBar,
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _onBack,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          top: !isPhone,
          bottom: !isPhone,
          left: !isPhone,
          right: !isPhone,
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: isPhone ? EdgeInsets.zero : const EdgeInsets.all(16),
                  child: MeetingVideoLayout(
                    members: members,
                    mainMember: mainMember,
                    connecting:
                        session.isConnecting ||
                        connection.phase == MeetingConnectionPhase.reconnecting,
                    onMainPageTap: _toggleMeetingControls,
                    onStopScreenShare: session.changingScreenShare
                        ? null
                        : session.stopScreenShare,
                    annotations: session.annotations,
                    onOpenShareBar:
                        _meetingWhileSharing && session.isSharingScreen
                        ? _openShareBar
                        : null,
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                bottom: _showControls ? (isPhone ? 16 : 32) : -100,
                left: 0,
                right: 0,
                child: Listener(
                  onPointerDown: (_) => _scheduleControlsHide(),
                  child: SafeArea(
                    top: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: MeetingControlsBar(
                            microphoneLocked: session.microphoneLocked,
                            microphoneEnabled: session.isMicEnabled,
                            cameraEnabled: session.isCameraEnabled,
                            hasUnreadMessages:
                                session.chat?.hasUnreadMessages ?? false,
                            sharingScreen: session.isSharingScreen,
                            screenSharingAllowed: session.screenSharingAllowed,
                            screenShareBusy: session.screenShareBusy,
                            onToggleMicrophone: _toggleMicrophone,
                            onToggleCamera: session.toggleCamera,
                            onOpenMembers: _openMembersSheet,
                            onOpenChat: _openChatSheet,
                            onToggleScreenShare: session.canToggleScreenShare
                                ? session.toggleScreenShare
                                : null,
                            onOpenAudioVideo: _openAudioVideoSettings,
                            onOpenSettings: session.canAdmit
                                ? _openMeetingSettings
                                : null,
                            waitingCount:
                                session.canAdmit && session.waitingRoomOn
                                ? session.waiting.length
                                : null,
                            onOpenWaiting: _openWaitingSheet,
                            onOpenPermissions:
                                session.can(MeetingPermission.grantPermissions)
                                ? _openPermissions
                                : null,
                            onShowRoomCode: () => setState(() {
                              _showRoomCode = true;
                              _roomCodeRequests++;
                            }),
                            onLeave: session.endingRoom
                                ? null
                                : _requestLeaveMeeting,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (connectionMessage != null)
                Positioned(
                  top: 16,
                  left: 24,
                  right: 24,
                  child: MeetingConnectionBanner(
                    message: session.isRejoining
                        ? l10n.rejoiningMeeting
                        : connectionMessage,
                    disconnected:
                        connection.phase == MeetingConnectionPhase.disconnected,
                    onRejoin:
                        connection.phase ==
                                MeetingConnectionPhase.disconnected &&
                            connection.canRejoin &&
                            session.credentials != null &&
                            !session.isRejoining
                        ? session.rejoin
                        : null,
                  ),
                ),
              if (meetingError != null && connectionMessage == null)
                Positioned(
                  top: 16,
                  left: 24,
                  right: 24,
                  child: MeetingErrorBanner(
                    message: meetingError,
                    onMicrophonePrivacy:
                        isWindowsDesktop && session.microphoneError != null
                        ? () => _openPrivacySettings(camera: false)
                        : null,
                    onCameraPrivacy:
                        isWindowsDesktop && session.cameraError != null
                        ? () => _openPrivacySettings(camera: true)
                        : null,
                  ),
                ),
              if (_showRoomCode && roomId != null)
                Positioned(
                  top: 16,
                  left: 24,
                  right: 24,
                  child: RoomCodeBanner(
                    // A new key restarts the countdown when shown again.
                    key: ValueKey(_roomCodeRequests),
                    roomId: roomId,
                    inviteLink: _session.inviteLink,
                    onClose: () => setState(() => _showRoomCode = false),
                  ),
                ),
              if (session.timeLeft case final left?
                  when left <= MeetingCountdown.window)
                Positioned(
                  top: 12,
                  left: 12,
                  child: IgnorePointer(child: MeetingCountdown(left: left)),
                ),
              if (!_notices.isEmpty)
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: MeetingNoticeStack(
                    notices: _notices,
                    onAnswer: _answerArrival,
                  ),
                ),
              if (!session.entryGate.ready)
                Positioned.fill(
                  child: MeetingJoiningOverlay(
                    timedOut: session.entryGate.timedOut,
                    onRetry: session.isJoining || session.isRejoining
                        ? null
                        : session.rejoin,
                    onLeave: () => session.leave(MeetingExitReason.left),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
