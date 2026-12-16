// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get joinMeeting => 'Join Meeting';

  @override
  String get yourName => 'Your Name';

  @override
  String get roomId => 'Room ID';

  @override
  String get roomCodeCopied => 'Room code copied';

  @override
  String get invite => 'Invite';

  @override
  String get inviteLinkCopied => 'Invite link copied';

  @override
  String get inviteServerTitle => 'Switch server?';

  @override
  String inviteServerBody(String server) {
    return 'This invite is for a meeting on $server. Switching signs you out of your current server.';
  }

  @override
  String get switchServer => 'Switch';

  @override
  String get inviteFinishMeetingFirst =>
      'Leave the current meeting to open the invite.';

  @override
  String get nameError => 'You must enter a name';

  @override
  String get roomError => 'Incomplete or invalid number';

  @override
  String get emptyErrorMsg =>
      'Please enter your name and complete the 9-digit room number.';

  @override
  String get returnMainMenu => 'Return to Main Menu';

  @override
  String get appSubtitle => 'Open Source Meeting Platform';

  @override
  String get createRoom => 'Create New Room';

  @override
  String get startMeeting => 'Start Meeting';

  @override
  String get about => 'About';

  @override
  String get developer => 'Developer';

  @override
  String get technologies => 'Technologies';

  @override
  String get licenses => 'Licenses';

  @override
  String get contact => 'Contact';

  @override
  String get madeWithFlutter => 'Made with ❤️ using Flutter.';

  @override
  String get language => 'Language';

  @override
  String get profileMenu => 'Profile menu';

  @override
  String get settings => 'Settings';

  @override
  String get logout => 'Log Out';

  @override
  String get general => 'General';

  @override
  String get meeting => 'Meetings';

  @override
  String get application => 'Application';

  @override
  String get deviceTest => 'Device Test';

  @override
  String get darkTheme => 'Dark Theme';

  @override
  String get notifications => 'Notifications';

  @override
  String get comingSoon => 'Coming Soon';

  @override
  String get startWithMic => 'Start with microphone on';

  @override
  String get startWithCamera => 'Start with camera on';

  @override
  String get mirrorCamera => 'Mirror camera';

  @override
  String get noiseSuppression => 'Noise suppression';

  @override
  String get highQualityVideo => 'HD Video';

  @override
  String get testMicrophone => 'Test Microphone';

  @override
  String get testCamera => 'Test Camera';

  @override
  String get testSpeaker => 'Test Speaker';

  @override
  String get serverSettings => 'Server Settings';

  @override
  String get serverAddress => 'Server Address / IP';

  @override
  String get serverPort => 'Server Port';

  @override
  String get saveServerSettings => 'Save Server Settings';

  @override
  String get serverSettingsHint => 'Example: meeting.example.com';

  @override
  String get webServerFixed =>
      'The web version uses the server it is published on.';

  @override
  String get version => 'Version';

  @override
  String get checkForUpdates => 'Check for Updates';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatMessage1 => 'Hey, can you hear me?';

  @override
  String get chatMessage2 => 'Yes, it\'s clear. The video looks great too.';

  @override
  String get messageHint => 'Type a message...';

  @override
  String get mainVideoLabel => 'Main Video Stream';

  @override
  String get speakerLabel => 'Speaker';

  @override
  String moreParticipants(int count) {
    return '+$count more';
  }

  @override
  String get collapseParticipants => 'Show one person';

  @override
  String get expandParticipants => 'Show more people';

  @override
  String get showPictureInPicture => 'Show the small video';

  @override
  String get permissionsTitle => 'Permissions';

  @override
  String get searchMembers => 'Search members';

  @override
  String get noMembersFound => 'No members found';

  @override
  String permissionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count permissions',
      one: '1 permission',
      zero: 'No permissions',
    );
    return '$_temp0';
  }

  @override
  String get permissionShareScreen => 'Share their screen';

  @override
  String get permissionShareScreenHint =>
      'Can show their screen to the meeting.';

  @override
  String get permissionMuteOthers => 'Mute others';

  @override
  String get permissionMuteOthersHint =>
      'Can turn off and lock other people\'s microphones.';

  @override
  String get permissionRequestUnmute => 'Ask others to unmute';

  @override
  String get permissionRequestUnmuteHint =>
      'Can ask other people to turn their microphones on.';

  @override
  String get permissionEndMeeting => 'End the meeting';

  @override
  String get permissionEndMeetingHint => 'Can end the meeting for everyone.';

  @override
  String get permissionGrant => 'Give permissions';

  @override
  String get permissionGrantHint => 'Can give and take back these permissions.';

  @override
  String get ownerHasAllPermissions => 'The full admin has every permission.';

  @override
  String get cannotChangeOwnPermissions =>
      'You can\'t change your own permissions.';

  @override
  String get selectMemberForPermissions =>
      'Choose a member to see their permissions.';

  @override
  String get membersTitle => 'Members';

  @override
  String membersHeader(Object count, Object current, Object total) {
    return '$count people attending · Page $current/$total';
  }

  @override
  String memberCountLabel(Object count) {
    return '$count members';
  }

  @override
  String screenCountLabel(Object count) {
    return '$count screens';
  }

  @override
  String userName(Object number) {
    return 'User $number';
  }

  @override
  String get liveBadge => 'LIVE';

  @override
  String get welcome => 'Welcome';

  @override
  String get nickname => 'Username (Nick)';

  @override
  String get password => 'Password';

  @override
  String get credentialsRequired => 'Enter your username and password.';

  @override
  String get accountSessionExpired =>
      'Your session has expired. You can continue as a guest or log in again.';

  @override
  String get guestUnavailable =>
      'This server requires an account. Please log in.';

  @override
  String get login => 'Log In';

  @override
  String get noAccountRegister => 'Don\'t have an account? Register';

  @override
  String get createAccount => 'Create New Account';

  @override
  String get confirmPassword => 'Re-enter Password';

  @override
  String get register => 'Register';

  @override
  String get passwordsNotMatch => 'Passwords don\'t match!';

  @override
  String get registerSuccess => 'Registration successful! You can log in now.';

  @override
  String get connectionError => 'Connection error!';

  @override
  String get connecting => 'Connecting...';

  @override
  String get moreOptions => 'More options';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get send => 'Send';

  @override
  String get notNow => 'Not now';

  @override
  String get you => 'You';

  @override
  String secondsRemaining(int seconds) {
    return '$seconds s';
  }

  @override
  String get meetingSettings => 'Meeting settings';

  @override
  String get microphoneSelectionTest => 'Microphone selection and test';

  @override
  String get cameraSelectionTest => 'Camera selection and test';

  @override
  String get microphoneSelectionHint =>
      'Microphone selection and live audio level';

  @override
  String get cameraSelectionHint => 'Camera selection and live preview';

  @override
  String get audioInputHint => 'Input device and live audio level';

  @override
  String get cameraInputHint => 'Camera device and live preview';

  @override
  String get microphoneManagement => 'Microphone controls';

  @override
  String get unlockMicrophone => 'Unlock microphone';

  @override
  String get lockMicrophone => 'Mute and lock microphone';

  @override
  String get unlockAndRequestMicrophone => 'Unlock and request unmute';

  @override
  String get requestMicrophone => 'Request unmute';

  @override
  String get unmuteRequestTitle => 'Unmute request';

  @override
  String get unmuteRequestBody =>
      'The host is asking you to unmute your microphone. Would you like to unmute?';

  @override
  String get unmuteMicrophone => 'Unmute microphone';

  @override
  String get microphoneLocked => 'Your microphone has been locked by the host.';

  @override
  String get leaveMeeting => 'Leave meeting';

  @override
  String get hostLeaveBody =>
      'Ending the meeting disconnects everyone and closes the room. If you only leave, the meeting continues.';

  @override
  String get leave => 'Leave';

  @override
  String get endMeeting => 'End meeting';

  @override
  String get meetingNotificationChannel => 'Meeting';

  @override
  String get meetingNotificationTitle => 'Meeting in progress';

  @override
  String get meetingNotificationBody => 'Tap to return to the meeting.';

  @override
  String get roleOwner => 'Full admin';

  @override
  String get participantActions => 'Participant actions';

  @override
  String get transferOwnership => 'Transfer full admin';

  @override
  String get transferOwnershipTitle => 'Transfer full admin?';

  @override
  String transferOwnershipBody(String name) {
    return '$name becomes the full admin. You keep every permission.';
  }

  @override
  String get transfer => 'Transfer';

  @override
  String get lastOwnerLeaveHint =>
      'You are the full admin. If you leave, the role passes to the person with the most permissions.';

  @override
  String get youAreOwnerNow => 'You are now a full admin.';

  @override
  String get lastOwnerError => 'At least one full admin must remain.';

  @override
  String get targetProtectedError => 'You can\'t do this to this participant.';

  @override
  String get ownerRequiredError => 'Only full admins can do this.';

  @override
  String get meetingEndedByYou => 'You ended the meeting.';

  @override
  String get selectScreenToShare => 'Choose a screen to share';

  @override
  String get screen => 'Screen';

  @override
  String get window => 'Window';

  @override
  String get share => 'Share';

  @override
  String get shareSystemAudio => 'Share computer audio';

  @override
  String get shareSystemAudioScreenHint =>
      'All computer audio except this meeting is shared.';

  @override
  String get shareSystemAudioWindowHint =>
      'Only the selected window\'s audio is shared.';

  @override
  String get shareSystemAudioEchoHint =>
      'Meeting audio is captured too. Use headphones so others don\'t hear an echo.';

  @override
  String get noShareSources => 'No screens or windows were found.';

  @override
  String get screenShareInUse => 'Someone else is already sharing their screen';

  @override
  String get screenShareStoppedByHost =>
      'The host turned off screen sharing, so your share was stopped.';

  @override
  String get screenShareLabel => 'Screen sharing';

  @override
  String get stopScreenSharing => 'Stop sharing';

  @override
  String get shareScreen => 'Share screen';

  @override
  String get screenSharingDisabled =>
      'Screen sharing has been disabled by the host';

  @override
  String get exitFullscreen => 'Exit fullscreen';

  @override
  String get fullscreenMainVideo => 'Show main video fullscreen';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get resetZoom => 'Reset zoom';

  @override
  String get rejoiningMeeting => 'Rejoining the meeting…';

  @override
  String get rejoinMeeting => 'Rejoin';

  @override
  String get noMessagesYet => 'No messages yet';

  @override
  String get microphonePrivacySettings => 'Microphone privacy settings';

  @override
  String get cameraPrivacySettings => 'Camera privacy settings';

  @override
  String get windowsPrivacyUnavailable =>
      'Could not open Windows settings. Open Settings > Privacy & security.';

  @override
  String get missingMeetingDetails => 'Meeting details are missing';

  @override
  String get mediaRequiresHttps =>
      'Camera and microphone access in a mobile browser requires HTTPS. Open the app using a secure HTTPS address.';

  @override
  String get joiningMeeting => 'Connecting to the meeting…';

  @override
  String get preparingMeetingMedia => 'Preparing audio and video…';

  @override
  String get meetingMediaTimeout =>
      'Audio or video is taking longer than expected. Check your connection and try again.';

  @override
  String get reconnectingMeeting => 'Connection lost. Reconnecting…';

  @override
  String get duplicateSession =>
      'Disconnected because this session was opened on another device.';

  @override
  String get meetingClosedByServer => 'The meeting was closed by the server.';

  @override
  String get removedFromMeeting =>
      'You were removed from this meeting and can\'t join it again.';

  @override
  String get reconnectFailed =>
      'Could not restore the connection. Try rejoining.';

  @override
  String get meetingSessionLost =>
      'The server lost the session. Please rejoin the meeting.';

  @override
  String get meetingDisconnected =>
      'Disconnected from the meeting. You are no longer connected to the room.';

  @override
  String get videoLoading => 'Loading video…';

  @override
  String get videoLoadingSlow =>
      'Still waiting for video. The connection may be slow.';

  @override
  String get poorMediaConnection =>
      'The media connection is weak. Audio and video may cut out.';

  @override
  String subscriptionFailed(String reason) {
    return 'Could not receive a participant’s media stream ($reason).';
  }

  @override
  String meetingJoinFailed(String error) {
    return 'Could not join the meeting: $error';
  }

  @override
  String microphoneDisableFailed(String error) {
    return 'Could not turn off the microphone: $error';
  }

  @override
  String get screenShareStartFailed => 'Could not start screen sharing.';

  @override
  String get screenShareAudioUnavailable =>
      'Your screen is shared without sound: this computer\'s audio could not be captured.';

  @override
  String get invalidMessageData => 'The server returned invalid message data';

  @override
  String get invalidServerResponse => 'The server returned an invalid response';

  @override
  String get invalidRoomData => 'The server returned invalid room details';

  @override
  String get missingServerSession =>
      'The session or server configuration is missing';

  @override
  String get meetingServerUnavailable =>
      'Could not connect to the meeting server';

  @override
  String get serverSettingsReadFailed =>
      'Could not read the saved server settings.';

  @override
  String get serverSettingsSaveFailed =>
      'Could not save the server settings. Please try again.';

  @override
  String get invalidServerAddressPort =>
      'Please enter a valid server address and port.';

  @override
  String serverSettingsSaved(String url) {
    return 'Server settings saved: $url';
  }

  @override
  String get cameraName => 'Camera';

  @override
  String get microphoneName => 'Microphone';

  @override
  String get captureVideo => 'video';

  @override
  String get captureAudio => 'audio';

  @override
  String deviceTestTitle(String device) {
    return '$device test and selection';
  }

  @override
  String meetingDeviceTestHint(String device) {
    return 'Your meeting’s $device is paused while this panel is open. The test runs only on this device. When you close the panel, your selection is applied to the meeting; a previously disabled device stays off.';
  }

  @override
  String get localDeviceTestHint =>
      'Your selection is saved for your next meeting. The test runs only on this device; no audio or video is sent to the server.';

  @override
  String devicePreference(String device) {
    return '$device preference';
  }

  @override
  String get systemDefault => 'System default';

  @override
  String get savedDeviceMissing => 'Saved device is disconnected';

  @override
  String deviceNumber(String device, int number) {
    return '$device $number';
  }

  @override
  String get refreshDevices => 'Refresh devices';

  @override
  String get microphoneLevelHint =>
      'Speak and check that the audio level bar moves.';

  @override
  String get microphoneLevelWaiting =>
      'Microphone is on. Waiting for audio levels; some drivers may not provide level information.';

  @override
  String get microphoneAudioDetected =>
      'Audio is being captured from the microphone.';

  @override
  String get microphoneSilent => 'Microphone is on, currently silent.';

  @override
  String get deviceOpening => 'Opening device…';

  @override
  String get stopTest => 'Stop test';

  @override
  String get startTest => 'Start test';

  @override
  String get devicePreferenceSaveFailed =>
      'Could not save the device preference. Please try again.';

  @override
  String windowsDevicePermissionHint(String device) {
    return 'If Windows access is disabled, allow $device access and access for desktop apps. Then return here and restart the test.';
  }

  @override
  String windowsDevicePrivacyUnavailable(String device) {
    return 'Could not open Windows settings. Open Settings > Privacy & security > $device.';
  }

  @override
  String openWindowsDevicePrivacy(String device) {
    return 'Open Windows $device privacy settings';
  }

  @override
  String captureFailed(String device, String error) {
    return 'Could not open $device: $error';
  }

  @override
  String captureUnavailable(String device, String media) {
    return 'Could not open $device; no $media could be captured. Check that the device is connected and is not in use by another application.';
  }

  @override
  String windowsCaptureAccessHint(String device) {
    return 'In Windows settings, enable $device access and access for desktop apps.';
  }

  @override
  String appCaptureAccessHint(String device) {
    return 'Check the app’s $device permission.';
  }

  @override
  String captureRetryHint(String device) {
    return 'Then try again using the $device button.';
  }

  @override
  String get windowsAudioRestartRequired =>
      'The Windows audio component is outdated. Rebuild the application, fully close it, and start it again.';

  @override
  String get windowsMicrophoneMissing =>
      'The Windows default microphone could not be found. Select an input device in Sound settings.';

  @override
  String get englishLanguage => 'English';

  @override
  String get turkishLanguage => 'Turkish';

  @override
  String get screenShareNotificationTitle => 'Your screen is being shared';

  @override
  String get screenShareNotificationBody =>
      'Return to the meeting to stop sharing.';

  @override
  String get permissionRequiredError =>
      'You don\'t have permission to do that.';

  @override
  String get permissionRemoveMembers => 'Remove members';

  @override
  String get permissionRemoveMembersHint =>
      'Can remove someone from the meeting and keep them out.';

  @override
  String get removeFromMeeting => 'Remove from meeting';

  @override
  String removeMemberTitle(String name) {
    return 'Remove $name from the meeting?';
  }

  @override
  String get removeMemberBody =>
      'They won\'t be able to join this meeting again.';

  @override
  String get remove => 'Remove';

  @override
  String get permissionAdmitMembers => 'Let people in';

  @override
  String get permissionAdmitMembersHint =>
      'Can turn the waiting room on and off and let waiting people in or turn them away.';

  @override
  String get audioVideoSettings => 'Audio and video';

  @override
  String get waitingRoom => 'Waiting room';

  @override
  String get waitingRoomHint => 'Newcomers wait until someone lets them in.';

  @override
  String get notifyArrivals => 'Notify me when someone arrives';

  @override
  String get notifyArrivalsHint =>
      'Shows a notice at the top when someone starts waiting.';

  @override
  String get waitingPeople => 'Waiting';

  @override
  String waitingPeopleCount(int count) {
    return 'Waiting ($count)';
  }

  @override
  String get admitAll => 'Let everyone in';

  @override
  String get admit => 'Let in';

  @override
  String get reject => 'Turn away';

  @override
  String get noOneWaiting => 'No one is waiting';

  @override
  String arrivalTitle(String name) {
    return '$name wants to join';
  }

  @override
  String get waitingForAdmission => 'Waiting for someone to let you in';

  @override
  String get waitingForAdmissionHint =>
      'This meeting has a waiting room. You\'ll join as soon as someone lets you in.';

  @override
  String get admissionRejected => 'You weren\'t let into the meeting.';

  @override
  String get waitingRequestEnded => 'Your request to join has ended.';

  @override
  String get waitingRoomRejoin =>
      'The waiting room is on. Join the meeting again to ask to be let in.';

  @override
  String get guestsRefusedLogin =>
      'This server doesn\'t take guests. Log in to continue.';

  @override
  String get changeServer => 'Use another server';

  @override
  String get serverTerms => 'Server terms';

  @override
  String get serverTermsIntro => 'Rules set by the meeting server you use.';

  @override
  String get guestAccess => 'Guest access';

  @override
  String get guestsAllowedValue =>
      'Allowed: meetings can be used without an account.';

  @override
  String get guestsRefusedValue =>
      'Not allowed: you need an account to join or create meetings.';

  @override
  String get serverTermsUnreported =>
      'This server doesn\'t state its terms. Guests are allowed.';

  @override
  String get serverTermsUnavailable => 'The server couldn\'t be reached.';

  @override
  String get retry => 'Try again';

  @override
  String get meetingCooldown =>
      'You reached the meeting time limit. Wait a while before starting another meeting.';

  @override
  String meetingCooldownMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'You reached the meeting time limit. You can start another meeting in $_temp0.';
  }

  @override
  String get meetingTimeLimit => 'Meeting time limit';

  @override
  String meetingTimeLimitValue(int minutes) {
    return '$minutes minutes per meeting';
  }

  @override
  String get noMeetingTimeLimit => 'No limit';

  @override
  String get meetingCooldownTerm => 'Wait after the limit';

  @override
  String meetingCooldownValue(int minutes) {
    return '$minutes minutes before starting another meeting';
  }

  @override
  String get noMeetingCooldown => 'No wait';

  @override
  String minutesLeftNotice(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes left in this meeting.',
      one: '1 minute left in this meeting.',
    );
    return '$_temp0';
  }

  @override
  String get meetingTimeUp => 'The meeting reached its time limit and ended.';

  @override
  String meetingTimeLeft(String time) {
    return 'Time left: $time';
  }

  @override
  String get social => 'Social';

  @override
  String get homeTab => 'Home';

  @override
  String get socialComingSoon => 'Social features are coming here soon.';

  @override
  String get account => 'Account';

  @override
  String get socialSignedOutTitle => 'Your friends and teams live here';

  @override
  String get socialSignedOutBody =>
      'Log in to add friends, build teams and meet them with a single tap.';

  @override
  String get socialPreviewNote =>
      'Preview: the people and teams here are examples.';

  @override
  String get friends => 'Friends';

  @override
  String get teams => 'Teams';

  @override
  String friendRequests(int count) {
    return 'Requests ($count)';
  }

  @override
  String get presenceOnline => 'Online';

  @override
  String get presenceBusy => 'Busy';

  @override
  String get presenceInMeeting => 'In a meeting';

  @override
  String get presenceOffline => 'Offline';

  @override
  String lastSeenMinutes(int count) {
    return '$count min ago';
  }

  @override
  String lastSeenHours(int count) {
    return '$count h ago';
  }

  @override
  String lastSeenDays(int count) {
    return '$count d ago';
  }

  @override
  String get callFriend => 'Call';

  @override
  String get addFriend => 'Add friend';

  @override
  String get acceptRequest => 'Accept';

  @override
  String get declineRequest => 'Decline';

  @override
  String onlineCount(int count) {
    return '$count online';
  }

  @override
  String get createTeam => 'Create team';

  @override
  String teamMembers(int count) {
    return '$count members';
  }

  @override
  String get teamLive => 'Meeting in progress';

  @override
  String get joinTeamMeeting => 'Join';

  @override
  String get startTeamMeeting => 'Start';

  @override
  String get teamRoleOwner => 'Owner';

  @override
  String get teamRoleAdmin => 'Admin';

  @override
  String get myProfile => 'My profile';

  @override
  String get displayName => 'Display name';

  @override
  String get statusMessage => 'Status message';

  @override
  String get shareProfile => 'Share profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get saveProfile => 'Save';

  @override
  String get presenceTitle => 'Status';

  @override
  String get videoCall => 'Video call';

  @override
  String get chooseConversation => 'Choose a conversation';

  @override
  String get chooseConversationHint =>
      'Pick a friend or a team on the left to open your conversation here.';

  @override
  String get windowMinimize => 'Minimize';

  @override
  String get windowMaximize => 'Maximize';

  @override
  String get windowRestore => 'Restore';

  @override
  String get errorUserNotFound => 'Nobody has that username.';

  @override
  String get errorCannotAddSelf => 'You cannot add yourself as a friend.';

  @override
  String get errorAlreadyFriends => 'You are already friends.';

  @override
  String get errorRequestPending => 'You already sent them a request.';

  @override
  String get errorNotFriends => 'You need to be friends for this.';

  @override
  String get errorTeamRoleRequired =>
      'Only the team\'s owner or admins can do this.';

  @override
  String get errorAlreadyTeamMember => 'They are already in the team.';

  @override
  String get errorTeamFull => 'A team can have at most 50 members.';

  @override
  String get errorInvalidTeam => 'The team name must be 1-40 characters.';

  @override
  String get friendNickLabel => 'Username';

  @override
  String get sendFriendRequest => 'Send request';

  @override
  String get friendRequestSent => 'Friend request sent.';

  @override
  String get teamNameLabel => 'Team name';

  @override
  String outgoingRequests(int count) {
    return 'Sent ($count)';
  }

  @override
  String get cancelFriendRequest => 'Take back';

  @override
  String get noFriendsYet =>
      'No friends yet. Add someone by their username from the top right.';

  @override
  String get noTeamsYet => 'No teams yet. Create one from the top right.';

  @override
  String get socialLoadFailed => 'Could not load your social data.';

  @override
  String meetingInviteFrom(String name) {
    return '$name started a meeting';
  }

  @override
  String get meetingInviteMine => 'You started a meeting';

  @override
  String get teamMembersTitle => 'Members';

  @override
  String get addTeamMember => 'Add member';

  @override
  String get noFriendsToAdd => 'You have no other friends to add to the team.';

  @override
  String get leaveTeam => 'Leave team';

  @override
  String leaveTeamBody(String team) {
    return 'You will leave $team.';
  }

  @override
  String get deleteTeam => 'Delete team';

  @override
  String deleteTeamBody(String team) {
    return '$team and its chat will be deleted for everyone.';
  }

  @override
  String get removeFromTeam => 'Remove from team';

  @override
  String get removeFriend => 'Remove friend';

  @override
  String removeFriendBody(String name) {
    return '$name will be removed from your friends.';
  }

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get choosePhoto => 'Choose a photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get photoSaved => 'Profile photo updated.';

  @override
  String get errorInvalidImage => 'This file could not be opened as a picture.';

  @override
  String get errorImageTooLarge => 'This picture is too large.';

  @override
  String get notificationNewMessage => 'New message';

  @override
  String notificationFromSender(String sender, String text) {
    return '$sender: $text';
  }

  @override
  String notificationCall(String sender) {
    return '$sender is calling you to a meeting';
  }

  @override
  String get notificationChannelMessages => 'Messages';

  @override
  String get notificationOpen => 'Open';

  @override
  String get trayOpen => 'Open REISUB Meeting';

  @override
  String get trayQuit => 'Quit';

  @override
  String get runInBackground => 'Keep running when closed';

  @override
  String get runInBackgroundHint =>
      'Messages still arrive as notifications. Quit from the tray icon.';

  @override
  String get startAtLogin => 'Start when you sign in';

  @override
  String get startAtLoginHint =>
      'Starts in the background, ready for messages.';

  @override
  String get callIncoming => 'is calling you';

  @override
  String callTeamIncoming(String caller) {
    return '$caller started the meeting';
  }

  @override
  String get callAnswer => 'Join';

  @override
  String get callDecline => 'Decline';

  @override
  String get callChannel => 'Calls';

  @override
  String get callMissedChannel => 'Missed calls';

  @override
  String get callMissed => 'Missed call';

  @override
  String callDeclinedBy(String name) {
    return '$name declined the call';
  }

  @override
  String get callUnanswered => 'No answer';

  @override
  String get callFullScreenTitle => 'Calls on the lock screen';

  @override
  String get callFullScreenBody =>
      'To ring full screen while the phone is locked, allow REISUB Meeting to show full screen notifications.';

  @override
  String get callFullScreenAllow => 'Allow';

  @override
  String get callFullScreenLater => 'Later';

  @override
  String get annotationDraw => 'Draw on the screen';

  @override
  String get annotationPen => 'Pen';

  @override
  String get annotationEraser => 'Eraser';

  @override
  String get annotationColor => 'Pen colour';

  @override
  String get annotationLineWidth => 'Line width';

  @override
  String get annotationClearMine => 'Clear my drawings';

  @override
  String get annotationClearAll => 'Clear all drawings';

  @override
  String get annotationLetOthersDraw => 'Let others draw';

  @override
  String get annotationOthersMayDraw => 'Others can draw';

  @override
  String get annotationDone => 'Stop drawing';

  @override
  String get shareBarBackToMeeting => 'Back to the meeting';

  @override
  String get shareBarOpen => 'Sharing bar';

  @override
  String get shareBarMove => 'Drag to move';

  @override
  String get shareBarVisibleToOthers =>
      'Others can see this bar while your whole screen is shared.';

  @override
  String get computerAudioOn => 'Stop sharing computer audio';

  @override
  String get computerAudioOff => 'Share computer audio';

  @override
  String get computerAudioUnavailable => 'Computer audio could not be captured';

  @override
  String get muteMicrophone => 'Turn microphone off';

  @override
  String get turnCameraOn => 'Turn camera on';

  @override
  String get turnCameraOff => 'Turn camera off';

  @override
  String get speakerName => 'Speaker';

  @override
  String get speakerSelectionHint => 'Choose where the meeting plays';

  @override
  String get speakerSelectionTest => 'Speaker selection';

  @override
  String get speakerOutputHint =>
      'Others\' voices move to the chosen speaker at once';

  @override
  String get speakerSettingsHint =>
      'Your choice is saved and plays every meeting, the one in progress too.';

  @override
  String get speakerEchoHint =>
      'Talk: you should hear yourself from the chosen speaker. Headphones keep it from echoing.';

  @override
  String get speakerEchoStart => 'Listen to myself';

  @override
  String get speakerSelectFailed => 'Could not switch to this speaker.';

  @override
  String get showShareBar => 'Sharing bar';

  @override
  String get showShareBarHint =>
      'Turn the window into a bar while you share your screen on this computer';

  @override
  String get shareBarHide => 'Hide the bar';

  @override
  String updateAvailable(String version) {
    return 'Version $version is out';
  }

  @override
  String updateCurrent(String current) {
    return 'You have $current.';
  }

  @override
  String get updateNow => 'Update';

  @override
  String get updateLater => 'Later';

  @override
  String get updateSkip => 'Skip this version';

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String get updateOpenPage => 'Open the download page';

  @override
  String get updateDownloading => 'Downloading…';

  @override
  String get updateInstalling => 'Installing…';

  @override
  String get updateLinuxHint =>
      'Your computer asks for your password; then the app opens again in the new version.';

  @override
  String get updateWindowsHint =>
      'The app closes for the setup and opens again in the new version.';

  @override
  String get updateAndroidHint =>
      'Android shows its install screen for the new version.';

  @override
  String get updatePageHint =>
      'This copy is not installed from the package: get the new version from the download page.';

  @override
  String get updateFailedDownload =>
      'The download failed. Check your connection and try again.';

  @override
  String get updateFailedChecksum =>
      'The downloaded file is damaged, so it was not installed. Try again.';

  @override
  String get updateFailedPermission =>
      'Allow this app to install apps, then try again.';

  @override
  String get updateFailedInstall => 'The new version could not be installed.';

  @override
  String get updateCancelled => 'The installation was cancelled.';

  @override
  String updateUpToDate(String version) {
    return 'Up to date ($version)';
  }

  @override
  String get updateCheckFailed => 'Could not check for updates';

  @override
  String get updateChecking => 'Checking…';

  @override
  String get updateAutomatic => 'Check for updates automatically';

  @override
  String get updateAutomaticHint =>
      'Twice a day; you are told when there is a new version';

  @override
  String get memberVolume => 'Volume';

  @override
  String get memberVolumeReset => 'Back to 100%';
}
