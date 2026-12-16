import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @joinMeeting.
  ///
  /// In en, this message translates to:
  /// **'Join Meeting'**
  String get joinMeeting;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get yourName;

  /// No description provided for @roomId.
  ///
  /// In en, this message translates to:
  /// **'Room ID'**
  String get roomId;

  /// No description provided for @roomCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Room code copied'**
  String get roomCodeCopied;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// No description provided for @inviteLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite link copied'**
  String get inviteLinkCopied;

  /// No description provided for @inviteServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch server?'**
  String get inviteServerTitle;

  /// No description provided for @inviteServerBody.
  ///
  /// In en, this message translates to:
  /// **'This invite is for a meeting on {server}. Switching signs you out of your current server.'**
  String inviteServerBody(String server);

  /// No description provided for @switchServer.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchServer;

  /// No description provided for @inviteFinishMeetingFirst.
  ///
  /// In en, this message translates to:
  /// **'Leave the current meeting to open the invite.'**
  String get inviteFinishMeetingFirst;

  /// No description provided for @nameError.
  ///
  /// In en, this message translates to:
  /// **'You must enter a name'**
  String get nameError;

  /// No description provided for @roomError.
  ///
  /// In en, this message translates to:
  /// **'Incomplete or invalid number'**
  String get roomError;

  /// No description provided for @emptyErrorMsg.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name and complete the 9-digit room number.'**
  String get emptyErrorMsg;

  /// No description provided for @returnMainMenu.
  ///
  /// In en, this message translates to:
  /// **'Return to Main Menu'**
  String get returnMainMenu;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open Source Meeting Platform'**
  String get appSubtitle;

  /// No description provided for @createRoom.
  ///
  /// In en, this message translates to:
  /// **'Create New Room'**
  String get createRoom;

  /// No description provided for @startMeeting.
  ///
  /// In en, this message translates to:
  /// **'Start Meeting'**
  String get startMeeting;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @technologies.
  ///
  /// In en, this message translates to:
  /// **'Technologies'**
  String get technologies;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @madeWithFlutter.
  ///
  /// In en, this message translates to:
  /// **'Made with ❤️ using Flutter.'**
  String get madeWithFlutter;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @profileMenu.
  ///
  /// In en, this message translates to:
  /// **'Profile menu'**
  String get profileMenu;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @meeting.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get meeting;

  /// No description provided for @application.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get application;

  /// No description provided for @deviceTest.
  ///
  /// In en, this message translates to:
  /// **'Device Test'**
  String get deviceTest;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get darkTheme;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @startWithMic.
  ///
  /// In en, this message translates to:
  /// **'Start with microphone on'**
  String get startWithMic;

  /// No description provided for @startWithCamera.
  ///
  /// In en, this message translates to:
  /// **'Start with camera on'**
  String get startWithCamera;

  /// No description provided for @mirrorCamera.
  ///
  /// In en, this message translates to:
  /// **'Mirror camera'**
  String get mirrorCamera;

  /// No description provided for @noiseSuppression.
  ///
  /// In en, this message translates to:
  /// **'Noise suppression'**
  String get noiseSuppression;

  /// No description provided for @highQualityVideo.
  ///
  /// In en, this message translates to:
  /// **'HD Video'**
  String get highQualityVideo;

  /// No description provided for @testMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Test Microphone'**
  String get testMicrophone;

  /// No description provided for @testCamera.
  ///
  /// In en, this message translates to:
  /// **'Test Camera'**
  String get testCamera;

  /// No description provided for @testSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Test Speaker'**
  String get testSpeaker;

  /// No description provided for @serverSettings.
  ///
  /// In en, this message translates to:
  /// **'Server Settings'**
  String get serverSettings;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Server Address / IP'**
  String get serverAddress;

  /// No description provided for @serverPort.
  ///
  /// In en, this message translates to:
  /// **'Server Port'**
  String get serverPort;

  /// No description provided for @saveServerSettings.
  ///
  /// In en, this message translates to:
  /// **'Save Server Settings'**
  String get saveServerSettings;

  /// No description provided for @serverSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Example: meeting.example.com'**
  String get serverSettingsHint;

  /// No description provided for @webServerFixed.
  ///
  /// In en, this message translates to:
  /// **'The web version uses the server it is published on.'**
  String get webServerFixed;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get checkForUpdates;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @chatMessage1.
  ///
  /// In en, this message translates to:
  /// **'Hey, can you hear me?'**
  String get chatMessage1;

  /// No description provided for @chatMessage2.
  ///
  /// In en, this message translates to:
  /// **'Yes, it\'s clear. The video looks great too.'**
  String get chatMessage2;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get messageHint;

  /// No description provided for @mainVideoLabel.
  ///
  /// In en, this message translates to:
  /// **'Main Video Stream'**
  String get mainVideoLabel;

  /// No description provided for @speakerLabel.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get speakerLabel;

  /// No description provided for @moreParticipants.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String moreParticipants(int count);

  /// No description provided for @collapseParticipants.
  ///
  /// In en, this message translates to:
  /// **'Show one person'**
  String get collapseParticipants;

  /// No description provided for @expandParticipants.
  ///
  /// In en, this message translates to:
  /// **'Show more people'**
  String get expandParticipants;

  /// No description provided for @showPictureInPicture.
  ///
  /// In en, this message translates to:
  /// **'Show the small video'**
  String get showPictureInPicture;

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionsTitle;

  /// No description provided for @searchMembers.
  ///
  /// In en, this message translates to:
  /// **'Search members'**
  String get searchMembers;

  /// No description provided for @noMembersFound.
  ///
  /// In en, this message translates to:
  /// **'No members found'**
  String get noMembersFound;

  /// No description provided for @permissionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No permissions} =1{1 permission} other{{count} permissions}}'**
  String permissionCount(int count);

  /// No description provided for @permissionShareScreen.
  ///
  /// In en, this message translates to:
  /// **'Share their screen'**
  String get permissionShareScreen;

  /// No description provided for @permissionShareScreenHint.
  ///
  /// In en, this message translates to:
  /// **'Can show their screen to the meeting.'**
  String get permissionShareScreenHint;

  /// No description provided for @permissionMuteOthers.
  ///
  /// In en, this message translates to:
  /// **'Mute others'**
  String get permissionMuteOthers;

  /// No description provided for @permissionMuteOthersHint.
  ///
  /// In en, this message translates to:
  /// **'Can turn off and lock other people\'s microphones.'**
  String get permissionMuteOthersHint;

  /// No description provided for @permissionRequestUnmute.
  ///
  /// In en, this message translates to:
  /// **'Ask others to unmute'**
  String get permissionRequestUnmute;

  /// No description provided for @permissionRequestUnmuteHint.
  ///
  /// In en, this message translates to:
  /// **'Can ask other people to turn their microphones on.'**
  String get permissionRequestUnmuteHint;

  /// No description provided for @permissionEndMeeting.
  ///
  /// In en, this message translates to:
  /// **'End the meeting'**
  String get permissionEndMeeting;

  /// No description provided for @permissionEndMeetingHint.
  ///
  /// In en, this message translates to:
  /// **'Can end the meeting for everyone.'**
  String get permissionEndMeetingHint;

  /// No description provided for @permissionGrant.
  ///
  /// In en, this message translates to:
  /// **'Give permissions'**
  String get permissionGrant;

  /// No description provided for @permissionGrantHint.
  ///
  /// In en, this message translates to:
  /// **'Can give and take back these permissions.'**
  String get permissionGrantHint;

  /// No description provided for @ownerHasAllPermissions.
  ///
  /// In en, this message translates to:
  /// **'The full admin has every permission.'**
  String get ownerHasAllPermissions;

  /// No description provided for @cannotChangeOwnPermissions.
  ///
  /// In en, this message translates to:
  /// **'You can\'t change your own permissions.'**
  String get cannotChangeOwnPermissions;

  /// No description provided for @selectMemberForPermissions.
  ///
  /// In en, this message translates to:
  /// **'Choose a member to see their permissions.'**
  String get selectMemberForPermissions;

  /// No description provided for @membersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get membersTitle;

  /// No description provided for @membersHeader.
  ///
  /// In en, this message translates to:
  /// **'{count} people attending · Page {current}/{total}'**
  String membersHeader(Object count, Object current, Object total);

  /// No description provided for @memberCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String memberCountLabel(Object count);

  /// No description provided for @screenCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} screens'**
  String screenCountLabel(Object count);

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'User {number}'**
  String userName(Object number);

  /// No description provided for @liveBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveBadge;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @nickname.
  ///
  /// In en, this message translates to:
  /// **'Username (Nick)'**
  String get nickname;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @credentialsRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your username and password.'**
  String get credentialsRequired;

  /// No description provided for @accountSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. You can continue as a guest or log in again.'**
  String get accountSessionExpired;

  /// No description provided for @guestUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This server requires an account. Please log in.'**
  String get guestUnavailable;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get login;

  /// No description provided for @noAccountRegister.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Register'**
  String get noAccountRegister;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create New Account'**
  String get createAccount;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Re-enter Password'**
  String get confirmPassword;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @passwordsNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match!'**
  String get passwordsNotMatch;

  /// No description provided for @registerSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration successful! You can log in now.'**
  String get registerSuccess;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error!'**
  String get connectionError;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @secondsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String secondsRemaining(int seconds);

  /// No description provided for @meetingSettings.
  ///
  /// In en, this message translates to:
  /// **'Meeting settings'**
  String get meetingSettings;

  /// No description provided for @microphoneSelectionTest.
  ///
  /// In en, this message translates to:
  /// **'Microphone selection and test'**
  String get microphoneSelectionTest;

  /// No description provided for @cameraSelectionTest.
  ///
  /// In en, this message translates to:
  /// **'Camera selection and test'**
  String get cameraSelectionTest;

  /// No description provided for @microphoneSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Microphone selection and live audio level'**
  String get microphoneSelectionHint;

  /// No description provided for @cameraSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Camera selection and live preview'**
  String get cameraSelectionHint;

  /// No description provided for @audioInputHint.
  ///
  /// In en, this message translates to:
  /// **'Input device and live audio level'**
  String get audioInputHint;

  /// No description provided for @cameraInputHint.
  ///
  /// In en, this message translates to:
  /// **'Camera device and live preview'**
  String get cameraInputHint;

  /// No description provided for @microphoneManagement.
  ///
  /// In en, this message translates to:
  /// **'Microphone controls'**
  String get microphoneManagement;

  /// No description provided for @unlockMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Unlock microphone'**
  String get unlockMicrophone;

  /// No description provided for @lockMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Mute and lock microphone'**
  String get lockMicrophone;

  /// No description provided for @unlockAndRequestMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Unlock and request unmute'**
  String get unlockAndRequestMicrophone;

  /// No description provided for @requestMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Request unmute'**
  String get requestMicrophone;

  /// No description provided for @unmuteRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Unmute request'**
  String get unmuteRequestTitle;

  /// No description provided for @unmuteRequestBody.
  ///
  /// In en, this message translates to:
  /// **'The host is asking you to unmute your microphone. Would you like to unmute?'**
  String get unmuteRequestBody;

  /// No description provided for @unmuteMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Unmute microphone'**
  String get unmuteMicrophone;

  /// No description provided for @microphoneLocked.
  ///
  /// In en, this message translates to:
  /// **'Your microphone has been locked by the host.'**
  String get microphoneLocked;

  /// No description provided for @leaveMeeting.
  ///
  /// In en, this message translates to:
  /// **'Leave meeting'**
  String get leaveMeeting;

  /// No description provided for @hostLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Ending the meeting disconnects everyone and closes the room. If you only leave, the meeting continues.'**
  String get hostLeaveBody;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @endMeeting.
  ///
  /// In en, this message translates to:
  /// **'End meeting'**
  String get endMeeting;

  /// No description provided for @meetingNotificationChannel.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get meetingNotificationChannel;

  /// No description provided for @meetingNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting in progress'**
  String get meetingNotificationTitle;

  /// No description provided for @meetingNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to return to the meeting.'**
  String get meetingNotificationBody;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Full admin'**
  String get roleOwner;

  /// No description provided for @participantActions.
  ///
  /// In en, this message translates to:
  /// **'Participant actions'**
  String get participantActions;

  /// No description provided for @transferOwnership.
  ///
  /// In en, this message translates to:
  /// **'Transfer full admin'**
  String get transferOwnership;

  /// No description provided for @transferOwnershipTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer full admin?'**
  String get transferOwnershipTitle;

  /// No description provided for @transferOwnershipBody.
  ///
  /// In en, this message translates to:
  /// **'{name} becomes the full admin. You keep every permission.'**
  String transferOwnershipBody(String name);

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @lastOwnerLeaveHint.
  ///
  /// In en, this message translates to:
  /// **'You are the full admin. If you leave, the role passes to the person with the most permissions.'**
  String get lastOwnerLeaveHint;

  /// No description provided for @youAreOwnerNow.
  ///
  /// In en, this message translates to:
  /// **'You are now a full admin.'**
  String get youAreOwnerNow;

  /// No description provided for @lastOwnerError.
  ///
  /// In en, this message translates to:
  /// **'At least one full admin must remain.'**
  String get lastOwnerError;

  /// No description provided for @targetProtectedError.
  ///
  /// In en, this message translates to:
  /// **'You can\'t do this to this participant.'**
  String get targetProtectedError;

  /// No description provided for @ownerRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Only full admins can do this.'**
  String get ownerRequiredError;

  /// No description provided for @meetingEndedByYou.
  ///
  /// In en, this message translates to:
  /// **'You ended the meeting.'**
  String get meetingEndedByYou;

  /// No description provided for @selectScreenToShare.
  ///
  /// In en, this message translates to:
  /// **'Choose a screen to share'**
  String get selectScreenToShare;

  /// No description provided for @screen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get screen;

  /// No description provided for @window.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get window;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareSystemAudio.
  ///
  /// In en, this message translates to:
  /// **'Share computer audio'**
  String get shareSystemAudio;

  /// No description provided for @shareSystemAudioScreenHint.
  ///
  /// In en, this message translates to:
  /// **'All computer audio except this meeting is shared.'**
  String get shareSystemAudioScreenHint;

  /// No description provided for @shareSystemAudioWindowHint.
  ///
  /// In en, this message translates to:
  /// **'Only the selected window\'s audio is shared.'**
  String get shareSystemAudioWindowHint;

  /// No description provided for @shareSystemAudioEchoHint.
  ///
  /// In en, this message translates to:
  /// **'Meeting audio is captured too. Use headphones so others don\'t hear an echo.'**
  String get shareSystemAudioEchoHint;

  /// No description provided for @noShareSources.
  ///
  /// In en, this message translates to:
  /// **'No screens or windows were found.'**
  String get noShareSources;

  /// No description provided for @screenShareInUse.
  ///
  /// In en, this message translates to:
  /// **'Someone else is already sharing their screen'**
  String get screenShareInUse;

  /// No description provided for @screenShareStoppedByHost.
  ///
  /// In en, this message translates to:
  /// **'The host turned off screen sharing, so your share was stopped.'**
  String get screenShareStoppedByHost;

  /// No description provided for @screenShareLabel.
  ///
  /// In en, this message translates to:
  /// **'Screen sharing'**
  String get screenShareLabel;

  /// No description provided for @stopScreenSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get stopScreenSharing;

  /// No description provided for @shareScreen.
  ///
  /// In en, this message translates to:
  /// **'Share screen'**
  String get shareScreen;

  /// No description provided for @screenSharingDisabled.
  ///
  /// In en, this message translates to:
  /// **'Screen sharing has been disabled by the host'**
  String get screenSharingDisabled;

  /// No description provided for @exitFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit fullscreen'**
  String get exitFullscreen;

  /// No description provided for @fullscreenMainVideo.
  ///
  /// In en, this message translates to:
  /// **'Show main video fullscreen'**
  String get fullscreenMainVideo;

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @resetZoom.
  ///
  /// In en, this message translates to:
  /// **'Reset zoom'**
  String get resetZoom;

  /// No description provided for @rejoiningMeeting.
  ///
  /// In en, this message translates to:
  /// **'Rejoining the meeting…'**
  String get rejoiningMeeting;

  /// No description provided for @rejoinMeeting.
  ///
  /// In en, this message translates to:
  /// **'Rejoin'**
  String get rejoinMeeting;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// No description provided for @microphonePrivacySettings.
  ///
  /// In en, this message translates to:
  /// **'Microphone privacy settings'**
  String get microphonePrivacySettings;

  /// No description provided for @cameraPrivacySettings.
  ///
  /// In en, this message translates to:
  /// **'Camera privacy settings'**
  String get cameraPrivacySettings;

  /// No description provided for @windowsPrivacyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open Windows settings. Open Settings > Privacy & security.'**
  String get windowsPrivacyUnavailable;

  /// No description provided for @missingMeetingDetails.
  ///
  /// In en, this message translates to:
  /// **'Meeting details are missing'**
  String get missingMeetingDetails;

  /// No description provided for @mediaRequiresHttps.
  ///
  /// In en, this message translates to:
  /// **'Camera and microphone access in a mobile browser requires HTTPS. Open the app using a secure HTTPS address.'**
  String get mediaRequiresHttps;

  /// No description provided for @joiningMeeting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to the meeting…'**
  String get joiningMeeting;

  /// No description provided for @preparingMeetingMedia.
  ///
  /// In en, this message translates to:
  /// **'Preparing audio and video…'**
  String get preparingMeetingMedia;

  /// No description provided for @meetingMediaTimeout.
  ///
  /// In en, this message translates to:
  /// **'Audio or video is taking longer than expected. Check your connection and try again.'**
  String get meetingMediaTimeout;

  /// No description provided for @reconnectingMeeting.
  ///
  /// In en, this message translates to:
  /// **'Connection lost. Reconnecting…'**
  String get reconnectingMeeting;

  /// No description provided for @duplicateSession.
  ///
  /// In en, this message translates to:
  /// **'Disconnected because this session was opened on another device.'**
  String get duplicateSession;

  /// No description provided for @meetingClosedByServer.
  ///
  /// In en, this message translates to:
  /// **'The meeting was closed by the server.'**
  String get meetingClosedByServer;

  /// No description provided for @removedFromMeeting.
  ///
  /// In en, this message translates to:
  /// **'You were removed from this meeting and can\'t join it again.'**
  String get removedFromMeeting;

  /// No description provided for @reconnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore the connection. Try rejoining.'**
  String get reconnectFailed;

  /// No description provided for @meetingSessionLost.
  ///
  /// In en, this message translates to:
  /// **'The server lost the session. Please rejoin the meeting.'**
  String get meetingSessionLost;

  /// No description provided for @meetingDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected from the meeting. You are no longer connected to the room.'**
  String get meetingDisconnected;

  /// No description provided for @videoLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading video…'**
  String get videoLoading;

  /// No description provided for @videoLoadingSlow.
  ///
  /// In en, this message translates to:
  /// **'Still waiting for video. The connection may be slow.'**
  String get videoLoadingSlow;

  /// No description provided for @poorMediaConnection.
  ///
  /// In en, this message translates to:
  /// **'The media connection is weak. Audio and video may cut out.'**
  String get poorMediaConnection;

  /// No description provided for @subscriptionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not receive a participant’s media stream ({reason}).'**
  String subscriptionFailed(String reason);

  /// No description provided for @meetingJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not join the meeting: {error}'**
  String meetingJoinFailed(String error);

  /// No description provided for @microphoneDisableFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not turn off the microphone: {error}'**
  String microphoneDisableFailed(String error);

  /// No description provided for @screenShareStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start screen sharing.'**
  String get screenShareStartFailed;

  /// No description provided for @screenShareAudioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your screen is shared without sound: this computer\'s audio could not be captured.'**
  String get screenShareAudioUnavailable;

  /// No description provided for @invalidMessageData.
  ///
  /// In en, this message translates to:
  /// **'The server returned invalid message data'**
  String get invalidMessageData;

  /// No description provided for @invalidServerResponse.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid response'**
  String get invalidServerResponse;

  /// No description provided for @invalidRoomData.
  ///
  /// In en, this message translates to:
  /// **'The server returned invalid room details'**
  String get invalidRoomData;

  /// No description provided for @missingServerSession.
  ///
  /// In en, this message translates to:
  /// **'The session or server configuration is missing'**
  String get missingServerSession;

  /// No description provided for @meetingServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the meeting server'**
  String get meetingServerUnavailable;

  /// No description provided for @serverSettingsReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the saved server settings.'**
  String get serverSettingsReadFailed;

  /// No description provided for @serverSettingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the server settings. Please try again.'**
  String get serverSettingsSaveFailed;

  /// No description provided for @invalidServerAddressPort.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid server address and port.'**
  String get invalidServerAddressPort;

  /// No description provided for @serverSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Server settings saved: {url}'**
  String serverSettingsSaved(String url);

  /// No description provided for @cameraName.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraName;

  /// No description provided for @microphoneName.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get microphoneName;

  /// No description provided for @captureVideo.
  ///
  /// In en, this message translates to:
  /// **'video'**
  String get captureVideo;

  /// No description provided for @captureAudio.
  ///
  /// In en, this message translates to:
  /// **'audio'**
  String get captureAudio;

  /// No description provided for @deviceTestTitle.
  ///
  /// In en, this message translates to:
  /// **'{device} test and selection'**
  String deviceTestTitle(String device);

  /// No description provided for @meetingDeviceTestHint.
  ///
  /// In en, this message translates to:
  /// **'Your meeting’s {device} is paused while this panel is open. The test runs only on this device. When you close the panel, your selection is applied to the meeting; a previously disabled device stays off.'**
  String meetingDeviceTestHint(String device);

  /// No description provided for @localDeviceTestHint.
  ///
  /// In en, this message translates to:
  /// **'Your selection is saved for your next meeting. The test runs only on this device; no audio or video is sent to the server.'**
  String get localDeviceTestHint;

  /// No description provided for @devicePreference.
  ///
  /// In en, this message translates to:
  /// **'{device} preference'**
  String devicePreference(String device);

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @savedDeviceMissing.
  ///
  /// In en, this message translates to:
  /// **'Saved device is disconnected'**
  String get savedDeviceMissing;

  /// No description provided for @deviceNumber.
  ///
  /// In en, this message translates to:
  /// **'{device} {number}'**
  String deviceNumber(String device, int number);

  /// No description provided for @refreshDevices.
  ///
  /// In en, this message translates to:
  /// **'Refresh devices'**
  String get refreshDevices;

  /// No description provided for @microphoneLevelHint.
  ///
  /// In en, this message translates to:
  /// **'Speak and check that the audio level bar moves.'**
  String get microphoneLevelHint;

  /// No description provided for @microphoneLevelWaiting.
  ///
  /// In en, this message translates to:
  /// **'Microphone is on. Waiting for audio levels; some drivers may not provide level information.'**
  String get microphoneLevelWaiting;

  /// No description provided for @microphoneAudioDetected.
  ///
  /// In en, this message translates to:
  /// **'Audio is being captured from the microphone.'**
  String get microphoneAudioDetected;

  /// No description provided for @microphoneSilent.
  ///
  /// In en, this message translates to:
  /// **'Microphone is on, currently silent.'**
  String get microphoneSilent;

  /// No description provided for @deviceOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening device…'**
  String get deviceOpening;

  /// No description provided for @stopTest.
  ///
  /// In en, this message translates to:
  /// **'Stop test'**
  String get stopTest;

  /// No description provided for @startTest.
  ///
  /// In en, this message translates to:
  /// **'Start test'**
  String get startTest;

  /// No description provided for @devicePreferenceSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the device preference. Please try again.'**
  String get devicePreferenceSaveFailed;

  /// No description provided for @windowsDevicePermissionHint.
  ///
  /// In en, this message translates to:
  /// **'If Windows access is disabled, allow {device} access and access for desktop apps. Then return here and restart the test.'**
  String windowsDevicePermissionHint(String device);

  /// No description provided for @windowsDevicePrivacyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open Windows settings. Open Settings > Privacy & security > {device}.'**
  String windowsDevicePrivacyUnavailable(String device);

  /// No description provided for @openWindowsDevicePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Open Windows {device} privacy settings'**
  String openWindowsDevicePrivacy(String device);

  /// No description provided for @captureFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open {device}: {error}'**
  String captureFailed(String device, String error);

  /// No description provided for @captureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open {device}; no {media} could be captured. Check that the device is connected and is not in use by another application.'**
  String captureUnavailable(String device, String media);

  /// No description provided for @windowsCaptureAccessHint.
  ///
  /// In en, this message translates to:
  /// **'In Windows settings, enable {device} access and access for desktop apps.'**
  String windowsCaptureAccessHint(String device);

  /// No description provided for @appCaptureAccessHint.
  ///
  /// In en, this message translates to:
  /// **'Check the app’s {device} permission.'**
  String appCaptureAccessHint(String device);

  /// No description provided for @captureRetryHint.
  ///
  /// In en, this message translates to:
  /// **'Then try again using the {device} button.'**
  String captureRetryHint(String device);

  /// No description provided for @windowsAudioRestartRequired.
  ///
  /// In en, this message translates to:
  /// **'The Windows audio component is outdated. Rebuild the application, fully close it, and start it again.'**
  String get windowsAudioRestartRequired;

  /// No description provided for @windowsMicrophoneMissing.
  ///
  /// In en, this message translates to:
  /// **'The Windows default microphone could not be found. Select an input device in Sound settings.'**
  String get windowsMicrophoneMissing;

  /// No description provided for @englishLanguage.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishLanguage;

  /// No description provided for @turkishLanguage.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get turkishLanguage;

  /// No description provided for @screenShareNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Your screen is being shared'**
  String get screenShareNotificationTitle;

  /// No description provided for @screenShareNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Return to the meeting to stop sharing.'**
  String get screenShareNotificationBody;

  /// No description provided for @permissionRequiredError.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do that.'**
  String get permissionRequiredError;

  /// No description provided for @permissionRemoveMembers.
  ///
  /// In en, this message translates to:
  /// **'Remove members'**
  String get permissionRemoveMembers;

  /// No description provided for @permissionRemoveMembersHint.
  ///
  /// In en, this message translates to:
  /// **'Can remove someone from the meeting and keep them out.'**
  String get permissionRemoveMembersHint;

  /// No description provided for @removeFromMeeting.
  ///
  /// In en, this message translates to:
  /// **'Remove from meeting'**
  String get removeFromMeeting;

  /// No description provided for @removeMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the meeting?'**
  String removeMemberTitle(String name);

  /// No description provided for @removeMemberBody.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to join this meeting again.'**
  String get removeMemberBody;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @permissionAdmitMembers.
  ///
  /// In en, this message translates to:
  /// **'Let people in'**
  String get permissionAdmitMembers;

  /// No description provided for @permissionAdmitMembersHint.
  ///
  /// In en, this message translates to:
  /// **'Can turn the waiting room on and off and let waiting people in or turn them away.'**
  String get permissionAdmitMembersHint;

  /// No description provided for @audioVideoSettings.
  ///
  /// In en, this message translates to:
  /// **'Audio and video'**
  String get audioVideoSettings;

  /// No description provided for @waitingRoom.
  ///
  /// In en, this message translates to:
  /// **'Waiting room'**
  String get waitingRoom;

  /// No description provided for @waitingRoomHint.
  ///
  /// In en, this message translates to:
  /// **'Newcomers wait until someone lets them in.'**
  String get waitingRoomHint;

  /// No description provided for @notifyArrivals.
  ///
  /// In en, this message translates to:
  /// **'Notify me when someone arrives'**
  String get notifyArrivals;

  /// No description provided for @notifyArrivalsHint.
  ///
  /// In en, this message translates to:
  /// **'Shows a notice at the top when someone starts waiting.'**
  String get notifyArrivalsHint;

  /// No description provided for @waitingPeople.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waitingPeople;

  /// No description provided for @waitingPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'Waiting ({count})'**
  String waitingPeopleCount(int count);

  /// No description provided for @admitAll.
  ///
  /// In en, this message translates to:
  /// **'Let everyone in'**
  String get admitAll;

  /// No description provided for @admit.
  ///
  /// In en, this message translates to:
  /// **'Let in'**
  String get admit;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Turn away'**
  String get reject;

  /// No description provided for @noOneWaiting.
  ///
  /// In en, this message translates to:
  /// **'No one is waiting'**
  String get noOneWaiting;

  /// No description provided for @arrivalTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to join'**
  String arrivalTitle(String name);

  /// No description provided for @waitingForAdmission.
  ///
  /// In en, this message translates to:
  /// **'Waiting for someone to let you in'**
  String get waitingForAdmission;

  /// No description provided for @waitingForAdmissionHint.
  ///
  /// In en, this message translates to:
  /// **'This meeting has a waiting room. You\'ll join as soon as someone lets you in.'**
  String get waitingForAdmissionHint;

  /// No description provided for @admissionRejected.
  ///
  /// In en, this message translates to:
  /// **'You weren\'t let into the meeting.'**
  String get admissionRejected;

  /// No description provided for @waitingRequestEnded.
  ///
  /// In en, this message translates to:
  /// **'Your request to join has ended.'**
  String get waitingRequestEnded;

  /// No description provided for @waitingRoomRejoin.
  ///
  /// In en, this message translates to:
  /// **'The waiting room is on. Join the meeting again to ask to be let in.'**
  String get waitingRoomRejoin;

  /// No description provided for @guestsRefusedLogin.
  ///
  /// In en, this message translates to:
  /// **'This server doesn\'t take guests. Log in to continue.'**
  String get guestsRefusedLogin;

  /// No description provided for @changeServer.
  ///
  /// In en, this message translates to:
  /// **'Use another server'**
  String get changeServer;

  /// No description provided for @serverTerms.
  ///
  /// In en, this message translates to:
  /// **'Server terms'**
  String get serverTerms;

  /// No description provided for @serverTermsIntro.
  ///
  /// In en, this message translates to:
  /// **'Rules set by the meeting server you use.'**
  String get serverTermsIntro;

  /// No description provided for @guestAccess.
  ///
  /// In en, this message translates to:
  /// **'Guest access'**
  String get guestAccess;

  /// No description provided for @guestsAllowedValue.
  ///
  /// In en, this message translates to:
  /// **'Allowed: meetings can be used without an account.'**
  String get guestsAllowedValue;

  /// No description provided for @guestsRefusedValue.
  ///
  /// In en, this message translates to:
  /// **'Not allowed: you need an account to join or create meetings.'**
  String get guestsRefusedValue;

  /// No description provided for @serverTermsUnreported.
  ///
  /// In en, this message translates to:
  /// **'This server doesn\'t state its terms. Guests are allowed.'**
  String get serverTermsUnreported;

  /// No description provided for @serverTermsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The server couldn\'t be reached.'**
  String get serverTermsUnavailable;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @meetingCooldown.
  ///
  /// In en, this message translates to:
  /// **'You reached the meeting time limit. Wait a while before starting another meeting.'**
  String get meetingCooldown;

  /// No description provided for @meetingCooldownMinutes.
  ///
  /// In en, this message translates to:
  /// **'You reached the meeting time limit. You can start another meeting in {minutes, plural, =1{1 minute} other{{minutes} minutes}}.'**
  String meetingCooldownMinutes(int minutes);

  /// No description provided for @meetingTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'Meeting time limit'**
  String get meetingTimeLimit;

  /// No description provided for @meetingTimeLimitValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes per meeting'**
  String meetingTimeLimitValue(int minutes);

  /// No description provided for @noMeetingTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get noMeetingTimeLimit;

  /// No description provided for @meetingCooldownTerm.
  ///
  /// In en, this message translates to:
  /// **'Wait after the limit'**
  String get meetingCooldownTerm;

  /// No description provided for @meetingCooldownValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes before starting another meeting'**
  String meetingCooldownValue(int minutes);

  /// No description provided for @noMeetingCooldown.
  ///
  /// In en, this message translates to:
  /// **'No wait'**
  String get noMeetingCooldown;

  /// No description provided for @minutesLeftNotice.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute left in this meeting.} other{{minutes} minutes left in this meeting.}}'**
  String minutesLeftNotice(int minutes);

  /// No description provided for @meetingTimeUp.
  ///
  /// In en, this message translates to:
  /// **'The meeting reached its time limit and ended.'**
  String get meetingTimeUp;

  /// No description provided for @meetingTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left: {time}'**
  String meetingTimeLeft(String time);

  /// No description provided for @social.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get social;

  /// No description provided for @homeTab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTab;

  /// No description provided for @socialComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Social features are coming here soon.'**
  String get socialComingSoon;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @socialSignedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Your friends and teams live here'**
  String get socialSignedOutTitle;

  /// No description provided for @socialSignedOutBody.
  ///
  /// In en, this message translates to:
  /// **'Log in to add friends, build teams and meet them with a single tap.'**
  String get socialSignedOutBody;

  /// No description provided for @socialPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Preview: the people and teams here are examples.'**
  String get socialPreviewNote;

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @teams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get teams;

  /// No description provided for @friendRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests ({count})'**
  String friendRequests(int count);

  /// No description provided for @presenceOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get presenceOnline;

  /// No description provided for @presenceBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get presenceBusy;

  /// No description provided for @presenceInMeeting.
  ///
  /// In en, this message translates to:
  /// **'In a meeting'**
  String get presenceInMeeting;

  /// No description provided for @presenceOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get presenceOffline;

  /// No description provided for @lastSeenMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String lastSeenMinutes(int count);

  /// No description provided for @lastSeenHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String lastSeenHours(int count);

  /// No description provided for @lastSeenDays.
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String lastSeenDays(int count);

  /// No description provided for @callFriend.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callFriend;

  /// No description provided for @addFriend.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get addFriend;

  /// No description provided for @acceptRequest.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptRequest;

  /// No description provided for @declineRequest.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declineRequest;

  /// No description provided for @onlineCount.
  ///
  /// In en, this message translates to:
  /// **'{count} online'**
  String onlineCount(int count);

  /// No description provided for @createTeam.
  ///
  /// In en, this message translates to:
  /// **'Create team'**
  String get createTeam;

  /// No description provided for @teamMembers.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String teamMembers(int count);

  /// No description provided for @teamLive.
  ///
  /// In en, this message translates to:
  /// **'Meeting in progress'**
  String get teamLive;

  /// No description provided for @joinTeamMeeting.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinTeamMeeting;

  /// No description provided for @startTeamMeeting.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startTeamMeeting;

  /// No description provided for @teamRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get teamRoleOwner;

  /// No description provided for @teamRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get teamRoleAdmin;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @statusMessage.
  ///
  /// In en, this message translates to:
  /// **'Status message'**
  String get statusMessage;

  /// No description provided for @shareProfile.
  ///
  /// In en, this message translates to:
  /// **'Share profile'**
  String get shareProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveProfile;

  /// No description provided for @presenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get presenceTitle;

  /// No description provided for @videoCall.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get videoCall;

  /// No description provided for @chooseConversation.
  ///
  /// In en, this message translates to:
  /// **'Choose a conversation'**
  String get chooseConversation;

  /// No description provided for @chooseConversationHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a friend or a team on the left to open your conversation here.'**
  String get chooseConversationHint;

  /// No description provided for @windowMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get windowMinimize;

  /// No description provided for @windowMaximize.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get windowMaximize;

  /// No description provided for @windowRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get windowRestore;

  /// No description provided for @errorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'Nobody has that username.'**
  String get errorUserNotFound;

  /// No description provided for @errorCannotAddSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot add yourself as a friend.'**
  String get errorCannotAddSelf;

  /// No description provided for @errorAlreadyFriends.
  ///
  /// In en, this message translates to:
  /// **'You are already friends.'**
  String get errorAlreadyFriends;

  /// No description provided for @errorRequestPending.
  ///
  /// In en, this message translates to:
  /// **'You already sent them a request.'**
  String get errorRequestPending;

  /// No description provided for @errorNotFriends.
  ///
  /// In en, this message translates to:
  /// **'You need to be friends for this.'**
  String get errorNotFriends;

  /// No description provided for @errorTeamRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'Only the team\'s owner or admins can do this.'**
  String get errorTeamRoleRequired;

  /// No description provided for @errorAlreadyTeamMember.
  ///
  /// In en, this message translates to:
  /// **'They are already in the team.'**
  String get errorAlreadyTeamMember;

  /// No description provided for @errorTeamFull.
  ///
  /// In en, this message translates to:
  /// **'A team can have at most 50 members.'**
  String get errorTeamFull;

  /// No description provided for @errorInvalidTeam.
  ///
  /// In en, this message translates to:
  /// **'The team name must be 1-40 characters.'**
  String get errorInvalidTeam;

  /// No description provided for @friendNickLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get friendNickLabel;

  /// No description provided for @sendFriendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendFriendRequest;

  /// No description provided for @friendRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Friend request sent.'**
  String get friendRequestSent;

  /// No description provided for @teamNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Team name'**
  String get teamNameLabel;

  /// No description provided for @outgoingRequests.
  ///
  /// In en, this message translates to:
  /// **'Sent ({count})'**
  String outgoingRequests(int count);

  /// No description provided for @cancelFriendRequest.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get cancelFriendRequest;

  /// No description provided for @noFriendsYet.
  ///
  /// In en, this message translates to:
  /// **'No friends yet. Add someone by their username from the top right.'**
  String get noFriendsYet;

  /// No description provided for @noTeamsYet.
  ///
  /// In en, this message translates to:
  /// **'No teams yet. Create one from the top right.'**
  String get noTeamsYet;

  /// No description provided for @socialLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your social data.'**
  String get socialLoadFailed;

  /// No description provided for @meetingInviteFrom.
  ///
  /// In en, this message translates to:
  /// **'{name} started a meeting'**
  String meetingInviteFrom(String name);

  /// No description provided for @meetingInviteMine.
  ///
  /// In en, this message translates to:
  /// **'You started a meeting'**
  String get meetingInviteMine;

  /// No description provided for @teamMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get teamMembersTitle;

  /// No description provided for @addTeamMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get addTeamMember;

  /// No description provided for @noFriendsToAdd.
  ///
  /// In en, this message translates to:
  /// **'You have no other friends to add to the team.'**
  String get noFriendsToAdd;

  /// No description provided for @leaveTeam.
  ///
  /// In en, this message translates to:
  /// **'Leave team'**
  String get leaveTeam;

  /// No description provided for @leaveTeamBody.
  ///
  /// In en, this message translates to:
  /// **'You will leave {team}.'**
  String leaveTeamBody(String team);

  /// No description provided for @deleteTeam.
  ///
  /// In en, this message translates to:
  /// **'Delete team'**
  String get deleteTeam;

  /// No description provided for @deleteTeamBody.
  ///
  /// In en, this message translates to:
  /// **'{team} and its chat will be deleted for everyone.'**
  String deleteTeamBody(String team);

  /// No description provided for @removeFromTeam.
  ///
  /// In en, this message translates to:
  /// **'Remove from team'**
  String get removeFromTeam;

  /// No description provided for @removeFriend.
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get removeFriend;

  /// No description provided for @removeFriendBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from your friends.'**
  String removeFriendBody(String name);

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved.'**
  String get profileSaved;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get choosePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profilePhoto;

  /// No description provided for @photoSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated.'**
  String get photoSaved;

  /// No description provided for @errorInvalidImage.
  ///
  /// In en, this message translates to:
  /// **'This file could not be opened as a picture.'**
  String get errorInvalidImage;

  /// No description provided for @errorImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This picture is too large.'**
  String get errorImageTooLarge;

  /// No description provided for @notificationNewMessage.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get notificationNewMessage;

  /// No description provided for @notificationFromSender.
  ///
  /// In en, this message translates to:
  /// **'{sender}: {text}'**
  String notificationFromSender(String sender, String text);

  /// No description provided for @notificationCall.
  ///
  /// In en, this message translates to:
  /// **'{sender} is calling you to a meeting'**
  String notificationCall(String sender);

  /// No description provided for @notificationChannelMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get notificationChannelMessages;

  /// No description provided for @notificationOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notificationOpen;

  /// No description provided for @trayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open REISUB Meeting'**
  String get trayOpen;

  /// No description provided for @trayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get trayQuit;

  /// No description provided for @runInBackground.
  ///
  /// In en, this message translates to:
  /// **'Keep running when closed'**
  String get runInBackground;

  /// No description provided for @runInBackgroundHint.
  ///
  /// In en, this message translates to:
  /// **'Messages still arrive as notifications. Quit from the tray icon.'**
  String get runInBackgroundHint;

  /// No description provided for @startAtLogin.
  ///
  /// In en, this message translates to:
  /// **'Start when you sign in'**
  String get startAtLogin;

  /// No description provided for @startAtLoginHint.
  ///
  /// In en, this message translates to:
  /// **'Starts in the background, ready for messages.'**
  String get startAtLoginHint;

  /// No description provided for @callIncoming.
  ///
  /// In en, this message translates to:
  /// **'is calling you'**
  String get callIncoming;

  /// No description provided for @callTeamIncoming.
  ///
  /// In en, this message translates to:
  /// **'{caller} started the meeting'**
  String callTeamIncoming(String caller);

  /// No description provided for @callAnswer.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get callAnswer;

  /// No description provided for @callDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get callDecline;

  /// No description provided for @callChannel.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get callChannel;

  /// No description provided for @callMissedChannel.
  ///
  /// In en, this message translates to:
  /// **'Missed calls'**
  String get callMissedChannel;

  /// No description provided for @callMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed call'**
  String get callMissed;

  /// No description provided for @callDeclinedBy.
  ///
  /// In en, this message translates to:
  /// **'{name} declined the call'**
  String callDeclinedBy(String name);

  /// No description provided for @callUnanswered.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get callUnanswered;

  /// No description provided for @callFullScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Calls on the lock screen'**
  String get callFullScreenTitle;

  /// No description provided for @callFullScreenBody.
  ///
  /// In en, this message translates to:
  /// **'To ring full screen while the phone is locked, allow REISUB Meeting to show full screen notifications.'**
  String get callFullScreenBody;

  /// No description provided for @callFullScreenAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get callFullScreenAllow;

  /// No description provided for @callFullScreenLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get callFullScreenLater;

  /// No description provided for @annotationDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw on the screen'**
  String get annotationDraw;

  /// No description provided for @annotationPen.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get annotationPen;

  /// No description provided for @annotationEraser.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get annotationEraser;

  /// No description provided for @annotationColor.
  ///
  /// In en, this message translates to:
  /// **'Pen colour'**
  String get annotationColor;

  /// No description provided for @annotationLineWidth.
  ///
  /// In en, this message translates to:
  /// **'Line width'**
  String get annotationLineWidth;

  /// No description provided for @annotationClearMine.
  ///
  /// In en, this message translates to:
  /// **'Clear my drawings'**
  String get annotationClearMine;

  /// No description provided for @annotationClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all drawings'**
  String get annotationClearAll;

  /// No description provided for @annotationLetOthersDraw.
  ///
  /// In en, this message translates to:
  /// **'Let others draw'**
  String get annotationLetOthersDraw;

  /// No description provided for @annotationOthersMayDraw.
  ///
  /// In en, this message translates to:
  /// **'Others can draw'**
  String get annotationOthersMayDraw;

  /// No description provided for @annotationDone.
  ///
  /// In en, this message translates to:
  /// **'Stop drawing'**
  String get annotationDone;

  /// No description provided for @shareBarBackToMeeting.
  ///
  /// In en, this message translates to:
  /// **'Back to the meeting'**
  String get shareBarBackToMeeting;

  /// No description provided for @shareBarOpen.
  ///
  /// In en, this message translates to:
  /// **'Sharing bar'**
  String get shareBarOpen;

  /// No description provided for @shareBarMove.
  ///
  /// In en, this message translates to:
  /// **'Drag to move'**
  String get shareBarMove;

  /// No description provided for @shareBarVisibleToOthers.
  ///
  /// In en, this message translates to:
  /// **'Others can see this bar while your whole screen is shared.'**
  String get shareBarVisibleToOthers;

  /// No description provided for @computerAudioOn.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing computer audio'**
  String get computerAudioOn;

  /// No description provided for @computerAudioOff.
  ///
  /// In en, this message translates to:
  /// **'Share computer audio'**
  String get computerAudioOff;

  /// No description provided for @computerAudioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Computer audio could not be captured'**
  String get computerAudioUnavailable;

  /// No description provided for @muteMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Turn microphone off'**
  String get muteMicrophone;

  /// No description provided for @turnCameraOn.
  ///
  /// In en, this message translates to:
  /// **'Turn camera on'**
  String get turnCameraOn;

  /// No description provided for @turnCameraOff.
  ///
  /// In en, this message translates to:
  /// **'Turn camera off'**
  String get turnCameraOff;

  /// No description provided for @speakerName.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get speakerName;

  /// No description provided for @speakerSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Choose where the meeting plays'**
  String get speakerSelectionHint;

  /// No description provided for @speakerSelectionTest.
  ///
  /// In en, this message translates to:
  /// **'Speaker selection'**
  String get speakerSelectionTest;

  /// No description provided for @speakerOutputHint.
  ///
  /// In en, this message translates to:
  /// **'Others\' voices move to the chosen speaker at once'**
  String get speakerOutputHint;

  /// No description provided for @speakerSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Your choice is saved and plays every meeting, the one in progress too.'**
  String get speakerSettingsHint;

  /// No description provided for @speakerEchoHint.
  ///
  /// In en, this message translates to:
  /// **'Talk: you should hear yourself from the chosen speaker. Headphones keep it from echoing.'**
  String get speakerEchoHint;

  /// No description provided for @speakerEchoStart.
  ///
  /// In en, this message translates to:
  /// **'Listen to myself'**
  String get speakerEchoStart;

  /// No description provided for @speakerSelectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not switch to this speaker.'**
  String get speakerSelectFailed;

  /// No description provided for @showShareBar.
  ///
  /// In en, this message translates to:
  /// **'Sharing bar'**
  String get showShareBar;

  /// No description provided for @showShareBarHint.
  ///
  /// In en, this message translates to:
  /// **'Turn the window into a bar while you share your screen on this computer'**
  String get showShareBarHint;

  /// No description provided for @shareBarHide.
  ///
  /// In en, this message translates to:
  /// **'Hide the bar'**
  String get shareBarHide;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is out'**
  String updateAvailable(String version);

  /// No description provided for @updateCurrent.
  ///
  /// In en, this message translates to:
  /// **'You have {current}.'**
  String updateCurrent(String current);

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip this version'**
  String get updateSkip;

  /// No description provided for @updateWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get updateWhatsNew;

  /// No description provided for @updateOpenPage.
  ///
  /// In en, this message translates to:
  /// **'Open the download page'**
  String get updateOpenPage;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get updateDownloading;

  /// No description provided for @updateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get updateInstalling;

  /// No description provided for @updateLinuxHint.
  ///
  /// In en, this message translates to:
  /// **'Your computer asks for your password; then the app opens again in the new version.'**
  String get updateLinuxHint;

  /// No description provided for @updateWindowsHint.
  ///
  /// In en, this message translates to:
  /// **'The app closes for the setup and opens again in the new version.'**
  String get updateWindowsHint;

  /// No description provided for @updateAndroidHint.
  ///
  /// In en, this message translates to:
  /// **'Android shows its install screen for the new version.'**
  String get updateAndroidHint;

  /// No description provided for @updatePageHint.
  ///
  /// In en, this message translates to:
  /// **'This copy is not installed from the package: get the new version from the download page.'**
  String get updatePageHint;

  /// No description provided for @updateFailedDownload.
  ///
  /// In en, this message translates to:
  /// **'The download failed. Check your connection and try again.'**
  String get updateFailedDownload;

  /// No description provided for @updateFailedChecksum.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file is damaged, so it was not installed. Try again.'**
  String get updateFailedChecksum;

  /// No description provided for @updateFailedPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow this app to install apps, then try again.'**
  String get updateFailedPermission;

  /// No description provided for @updateFailedInstall.
  ///
  /// In en, this message translates to:
  /// **'The new version could not be installed.'**
  String get updateFailedInstall;

  /// No description provided for @updateCancelled.
  ///
  /// In en, this message translates to:
  /// **'The installation was cancelled.'**
  String get updateCancelled;

  /// No description provided for @updateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date ({version})'**
  String updateUpToDate(String version);

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check for updates'**
  String get updateCheckFailed;

  /// No description provided for @updateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get updateChecking;

  /// No description provided for @updateAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Check for updates automatically'**
  String get updateAutomatic;

  /// No description provided for @updateAutomaticHint.
  ///
  /// In en, this message translates to:
  /// **'Twice a day; you are told when there is a new version'**
  String get updateAutomaticHint;

  /// No description provided for @memberVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get memberVolume;

  /// No description provided for @memberVolumeReset.
  ///
  /// In en, this message translates to:
  /// **'Back to 100%'**
  String get memberVolumeReset;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
