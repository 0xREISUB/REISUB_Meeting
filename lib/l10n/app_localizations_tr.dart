// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get joinMeeting => 'Toplantıya Katıl';

  @override
  String get yourName => 'Adın';

  @override
  String get roomId => 'Oda ID';

  @override
  String get roomCodeCopied => 'Oda kodu kopyalandı';

  @override
  String get invite => 'Davet et';

  @override
  String get inviteLinkCopied => 'Davet bağlantısı kopyalandı';

  @override
  String get inviteServerTitle => 'Sunucu değiştirilsin mi?';

  @override
  String inviteServerBody(String server) {
    return 'Bu davet $server sunucusundaki bir toplantı için. Geçerseniz şu anki sunucudaki oturumunuz kapanır.';
  }

  @override
  String get switchServer => 'Geç';

  @override
  String get inviteFinishMeetingFirst =>
      'Daveti açmak için önce bu toplantıdan ayrılın.';

  @override
  String get nameError => 'Bir ad girmelisin';

  @override
  String get roomError => 'Eksik veya hatalı numara';

  @override
  String get emptyErrorMsg =>
      'Lütfen adınızı girin ve 9 haneli oda numarasını tamamlayın.';

  @override
  String get returnMainMenu => 'Ana Menüye Dön';

  @override
  String get appSubtitle => 'Açık Kaynak Toplantı Platformu';

  @override
  String get createRoom => 'Yeni Oda Kur';

  @override
  String get startMeeting => 'Toplantıyı Başlat';

  @override
  String get about => 'Hakkında';

  @override
  String get developer => 'Geliştirici';

  @override
  String get technologies => 'Kullanılan Teknolojiler';

  @override
  String get licenses => 'Lisanslar';

  @override
  String get contact => 'İletişim';

  @override
  String get madeWithFlutter => 'Flutter ile ❤️ kullanılarak geliştirildi.';

  @override
  String get language => 'Dil';

  @override
  String get profileMenu => 'Profil menüsü';

  @override
  String get settings => 'Ayarlar';

  @override
  String get logout => 'Çıkış Yap';

  @override
  String get general => 'Genel';

  @override
  String get meeting => 'Toplantılar';

  @override
  String get application => 'Uygulama';

  @override
  String get deviceTest => 'Cihaz Testi';

  @override
  String get darkTheme => 'Koyu Tema';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get comingSoon => 'Yakında';

  @override
  String get startWithMic => 'Mikrofon açık başlat';

  @override
  String get startWithCamera => 'Kamera açık başlat';

  @override
  String get mirrorCamera => 'Kamerayı aynala';

  @override
  String get noiseSuppression => 'Gürültü engelleme';

  @override
  String get highQualityVideo => 'HD Video';

  @override
  String get testMicrophone => 'Mikrofonu Test Et';

  @override
  String get testCamera => 'Kamerayı Test Et';

  @override
  String get testSpeaker => 'Hoparlörü Test Et';

  @override
  String get serverSettings => 'Sunucu Ayarları';

  @override
  String get serverAddress => 'Sunucu Adresi / IP';

  @override
  String get serverPort => 'Sunucu Portu';

  @override
  String get saveServerSettings => 'Sunucu Ayarlarını Kaydet';

  @override
  String get serverSettingsHint => 'Örnek: meeting.example.com';

  @override
  String get webServerFixed => 'Web sürümü, yayınlandığı sunucuyu kullanır.';

  @override
  String get version => 'Sürüm';

  @override
  String get checkForUpdates => 'Güncellemeleri Kontrol Et';

  @override
  String get chatTitle => 'Sohbet';

  @override
  String get chatMessage1 => 'Selam, sesim geliyor mu?';

  @override
  String get chatMessage2 => 'Evet, net geliyor. Görüntü de gayet iyi.';

  @override
  String get messageHint => 'Mesaj yaz...';

  @override
  String get mainVideoLabel => 'Ana Video Akışı';

  @override
  String get speakerLabel => 'Konuşmacı';

  @override
  String moreParticipants(int count) {
    return '+$count kişi daha';
  }

  @override
  String get collapseParticipants => 'Tek kişi göster';

  @override
  String get expandParticipants => 'Daha fazla kişi göster';

  @override
  String get showPictureInPicture => 'Küçük videoyu göster';

  @override
  String get permissionsTitle => 'Yetkilendirmeler';

  @override
  String get searchMembers => 'Üye ara';

  @override
  String get noMembersFound => 'Üye bulunamadı';

  @override
  String permissionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count izin',
      zero: 'İzin yok',
    );
    return '$_temp0';
  }

  @override
  String get permissionShareScreen => 'Ekran paylaşma';

  @override
  String get permissionShareScreenHint => 'Ekranını toplantıya yansıtabilir.';

  @override
  String get permissionMuteOthers => 'Kullanıcıları susturma';

  @override
  String get permissionMuteOthersHint =>
      'Başkalarının mikrofonunu kapatıp kilitleyebilir.';

  @override
  String get permissionRequestUnmute => 'Mikrofon açma isteme';

  @override
  String get permissionRequestUnmuteHint =>
      'Başkalarından mikrofonlarını açmalarını isteyebilir.';

  @override
  String get permissionEndMeeting => 'Toplantıyı sonlandırma';

  @override
  String get permissionEndMeetingHint => 'Toplantıyı herkes için bitirebilir.';

  @override
  String get permissionGrant => 'Yetki verme';

  @override
  String get permissionGrantHint =>
      'Başkalarına bu izinleri verip geri alabilir.';

  @override
  String get ownerHasAllPermissions => 'Tam yönetici tüm izinlere sahiptir.';

  @override
  String get cannotChangeOwnPermissions => 'Kendi izinlerini değiştiremezsin.';

  @override
  String get selectMemberForPermissions =>
      'İzinlerini görmek için bir üye seç.';

  @override
  String get membersTitle => 'Üyeler';

  @override
  String membersHeader(Object count, Object current, Object total) {
    return '$count kişi katılıyor · Sayfa $current/$total';
  }

  @override
  String memberCountLabel(Object count) {
    return '$count üye';
  }

  @override
  String screenCountLabel(Object count) {
    return '$count ekran';
  }

  @override
  String userName(Object number) {
    return 'Kullanıcı $number';
  }

  @override
  String get liveBadge => 'CANLI';

  @override
  String get welcome => 'Hoş Geldiniz';

  @override
  String get nickname => 'Kullanıcı Adı (Nick)';

  @override
  String get password => 'Şifre';

  @override
  String get credentialsRequired => 'Kullanıcı adınızı ve şifrenizi girin.';

  @override
  String get accountSessionExpired =>
      'Oturumunuzun süresi doldu. Misafir olarak devam edebilir ya da yeniden giriş yapabilirsiniz.';

  @override
  String get guestUnavailable =>
      'Bu sunucu hesap gerektiriyor. Lütfen giriş yapın.';

  @override
  String get login => 'Giriş Yap';

  @override
  String get noAccountRegister => 'Hesabın yok mu? Kayıt Ol';

  @override
  String get createAccount => 'Yeni Hesap Oluştur';

  @override
  String get confirmPassword => 'Şifreyi Tekrar Girin';

  @override
  String get register => 'Kayıt Ol';

  @override
  String get passwordsNotMatch => 'Şifreler eşleşmiyor!';

  @override
  String get registerSuccess => 'Kayıt başarılı! Giriş yapabilirsiniz.';

  @override
  String get connectionError => 'Bağlantı hatası!';

  @override
  String get connecting => 'Bağlanıyor...';

  @override
  String get moreOptions => 'Daha fazla';

  @override
  String get close => 'Kapat';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get send => 'Gönder';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get you => 'Sen';

  @override
  String secondsRemaining(int seconds) {
    return '$seconds sn';
  }

  @override
  String get meetingSettings => 'Toplantı ayarları';

  @override
  String get microphoneSelectionTest => 'Mikrofon seçimi ve testi';

  @override
  String get cameraSelectionTest => 'Kamera seçimi ve testi';

  @override
  String get microphoneSelectionHint => 'Mikrofon seçimi ve canlı ses seviyesi';

  @override
  String get cameraSelectionHint => 'Kamera seçimi ve canlı önizleme';

  @override
  String get audioInputHint => 'Giriş aygıtı ve canlı ses seviyesi';

  @override
  String get cameraInputHint => 'Kamera aygıtı ve canlı önizleme';

  @override
  String get microphoneManagement => 'Mikrofon yönetimi';

  @override
  String get unlockMicrophone => 'Mikrofon kilidini kaldır';

  @override
  String get lockMicrophone => 'Mikrofonu kapat ve kilitle';

  @override
  String get unlockAndRequestMicrophone => 'Kilidi kaldır ve açmasını iste';

  @override
  String get requestMicrophone => 'Mikrofonu açmasını iste';

  @override
  String get unmuteRequestTitle => 'Mikrofon açma isteği';

  @override
  String get unmuteRequestBody =>
      'Yönetici mikrofonunuzu açmanızı istiyor. Açmak istiyor musunuz?';

  @override
  String get unmuteMicrophone => 'Mikrofonu aç';

  @override
  String get microphoneLocked => 'Mikrofonunuz yönetici tarafından kilitlendi.';

  @override
  String get leaveMeeting => 'Toplantıdan çık';

  @override
  String get hostLeaveBody =>
      'Toplantıyı bitirirseniz tüm katılımcılar çıkarılır ve oda kapanır. Yalnızca ayrılırsanız toplantı devam eder.';

  @override
  String get leave => 'Ayrıl';

  @override
  String get endMeeting => 'Toplantıyı bitir';

  @override
  String get meetingNotificationChannel => 'Toplantı';

  @override
  String get meetingNotificationTitle => 'Toplantı sürüyor';

  @override
  String get meetingNotificationBody => 'Toplantıya dönmek için dokunun.';

  @override
  String get roleOwner => 'Tam yönetici';

  @override
  String get participantActions => 'Katılımcı işlemleri';

  @override
  String get transferOwnership => 'Tam yöneticiliği devret';

  @override
  String get transferOwnershipTitle => 'Tam yöneticilik devredilsin mi?';

  @override
  String transferOwnershipBody(String name) {
    return '$name tam yönetici olur. Sizin tüm izinleriniz kalır.';
  }

  @override
  String get transfer => 'Devret';

  @override
  String get lastOwnerLeaveHint =>
      'Tam yönetici sizsiniz. Ayrılırsanız tam yöneticilik en çok yetkisi olan kişiye geçer.';

  @override
  String get youAreOwnerNow => 'Artık tam yöneticisiniz.';

  @override
  String get lastOwnerError => 'En az bir tam yönetici kalmalı.';

  @override
  String get targetProtectedError =>
      'Bu katılımcı üzerinde bu işlemi yapamazsınız.';

  @override
  String get ownerRequiredError =>
      'Bu işlemi yalnızca tam yöneticiler yapabilir.';

  @override
  String get meetingEndedByYou => 'Toplantıyı bitirdiniz.';

  @override
  String get selectScreenToShare => 'Paylaşılacak ekranı seç';

  @override
  String get screen => 'Ekran';

  @override
  String get window => 'Pencere';

  @override
  String get share => 'Paylaş';

  @override
  String get shareSystemAudio => 'Bilgisayar sesini paylaş';

  @override
  String get shareSystemAudioScreenHint =>
      'Bu toplantı dışındaki tüm bilgisayar sesleri paylaşılır.';

  @override
  String get shareSystemAudioWindowHint =>
      'Yalnızca seçilen pencerenin sesi paylaşılır.';

  @override
  String get shareSystemAudioEchoHint =>
      'Toplantının sesi de yakalanır. Diğerleri yankı duymasın diye kulaklık kullanın.';

  @override
  String get noShareSources =>
      'Paylaşılabilecek ekran veya pencere bulunamadı.';

  @override
  String get screenShareInUse => 'Şu anda başka biri ekranını paylaşıyor';

  @override
  String get screenShareStoppedByHost =>
      'Oda sahibi ekran paylaşımını kapattığı için paylaşımınız durduruldu.';

  @override
  String get screenShareLabel => 'Ekran paylaşımı';

  @override
  String get stopScreenSharing => 'Paylaşımı durdur';

  @override
  String get shareScreen => 'Ekranı paylaş';

  @override
  String get screenSharingDisabled =>
      'Ekran paylaşımı oda sahibi tarafından kapatıldı';

  @override
  String get exitFullscreen => 'Tam ekrandan çık';

  @override
  String get fullscreenMainVideo => 'Ana yayını tam ekran göster';

  @override
  String get previousPage => 'Önceki sayfa';

  @override
  String get nextPage => 'Sonraki sayfa';

  @override
  String get resetZoom => 'Yakınlaştırmayı sıfırla';

  @override
  String get rejoiningMeeting => 'Toplantıya tekrar katılınıyor…';

  @override
  String get rejoinMeeting => 'Tekrar katıl';

  @override
  String get noMessagesYet => 'Henüz mesaj yok';

  @override
  String get microphonePrivacySettings => 'Mikrofon gizlilik ayarları';

  @override
  String get cameraPrivacySettings => 'Kamera gizlilik ayarları';

  @override
  String get windowsPrivacyUnavailable =>
      'Windows ayarları açılamadı. Ayarlar > Gizlilik ve güvenlik bölümünü açın.';

  @override
  String get missingMeetingDetails => 'Toplantı bilgileri bulunamadı';

  @override
  String get mediaRequiresHttps =>
      'Telefon tarayıcısında kamera ve mikrofon için HTTPS gerekir. Uygulamayı güvenli bir HTTPS adresinden açın.';

  @override
  String get joiningMeeting => 'Toplantıya bağlanılıyor…';

  @override
  String get preparingMeetingMedia => 'Ses ve görüntü hazırlanıyor…';

  @override
  String get meetingMediaTimeout =>
      'Ses veya görüntü beklenenden uzun sürüyor. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get reconnectingMeeting => 'Bağlantı kesildi. Yeniden bağlanılıyor…';

  @override
  String get duplicateSession =>
      'Bu oturum başka bir cihazda açıldığı için bağlantı kesildi.';

  @override
  String get meetingClosedByServer => 'Toplantı sunucu tarafından kapatıldı.';

  @override
  String get removedFromMeeting =>
      'Bu toplantıdan çıkarıldınız, tekrar katılamazsınız.';

  @override
  String get reconnectFailed =>
      'Bağlantı geri kurulamadı. Tekrar katılmayı deneyin.';

  @override
  String get meetingSessionLost =>
      'Sunucu oturumu kaybetti. Toplantıya tekrar katılın.';

  @override
  String get meetingDisconnected =>
      'Toplantı bağlantısı kesildi. Şu anda odaya bağlı değilsiniz.';

  @override
  String get videoLoading => 'Görüntü yükleniyor…';

  @override
  String get videoLoadingSlow =>
      'Görüntü hâlâ bekleniyor. Bağlantı yavaş olabilir.';

  @override
  String get poorMediaConnection =>
      'Medya bağlantısı zayıf. Görüntü ve ses kesilebilir.';

  @override
  String subscriptionFailed(String reason) {
    return 'Katılımcının medya akışı alınamadı ($reason).';
  }

  @override
  String meetingJoinFailed(String error) {
    return 'Toplantıya bağlanılamadı: $error';
  }

  @override
  String microphoneDisableFailed(String error) {
    return 'Mikrofon kapatılamadı: $error';
  }

  @override
  String get screenShareStartFailed => 'Ekran paylaşımı başlatılamadı.';

  @override
  String get screenShareAudioUnavailable =>
      'Ekranınız sessiz paylaşılıyor: bu bilgisayarın sesi yakalanamadı.';

  @override
  String get invalidMessageData => 'Sunucudan geçersiz mesaj verisi alındı';

  @override
  String get invalidServerResponse => 'Sunucudan geçersiz yanıt alındı';

  @override
  String get invalidRoomData => 'Sunucudan geçersiz oda bilgisi alındı';

  @override
  String get missingServerSession => 'Oturum veya sunucu ayarı bulunamadı';

  @override
  String get meetingServerUnavailable => 'Toplantı sunucusuna bağlanılamadı';

  @override
  String get serverSettingsReadFailed => 'Kayıtlı sunucu ayarları okunamadı.';

  @override
  String get serverSettingsSaveFailed =>
      'Sunucu ayarları kaydedilemedi. Tekrar deneyin.';

  @override
  String get invalidServerAddressPort =>
      'Lütfen geçerli bir sunucu IP/host ve port girin.';

  @override
  String serverSettingsSaved(String url) {
    return 'Sunucu ayarları kaydedildi: $url';
  }

  @override
  String get cameraName => 'Kamera';

  @override
  String get microphoneName => 'Mikrofon';

  @override
  String get captureVideo => 'görüntü';

  @override
  String get captureAudio => 'ses';

  @override
  String deviceTestTitle(String device) {
    return '$device testi ve cihaz seçimi';
  }

  @override
  String meetingDeviceTestHint(String device) {
    return 'Bu panel açıkken toplantıdaki $device yayının duraklatılır. Test yalnızca bu cihazda çalışır. Paneli kapatınca seçtiğin cihaz toplantıya uygulanır; önceden kapalı olan yayın kapalı kalır.';
  }

  @override
  String get localDeviceTestHint =>
      'Seçiminiz kaydedilir ve bir sonraki toplantıda kullanılır. Test yalnızca bu cihazda çalışır; sunucuya ses veya görüntü gönderilmez.';

  @override
  String devicePreference(String device) {
    return '$device tercihi';
  }

  @override
  String get systemDefault => 'Sistem varsayılanı';

  @override
  String get savedDeviceMissing => 'Kayıtlı cihaz bağlı değil';

  @override
  String deviceNumber(String device, int number) {
    return '$device $number';
  }

  @override
  String get refreshDevices => 'Cihazları yenile';

  @override
  String get microphoneLevelHint =>
      'Konuşun; ses seviyesi çubuğunun hareket ettiğini kontrol edin.';

  @override
  String get microphoneLevelWaiting =>
      'Mikrofon açık. Ses seviyesi bekleniyor; bazı sürücüler seviye bilgisi sağlamayabilir.';

  @override
  String get microphoneAudioDetected => 'Mikrofondan ses alınıyor.';

  @override
  String get microphoneSilent => 'Mikrofon açık, şu anda sessiz.';

  @override
  String get deviceOpening => 'Cihaz açılıyor…';

  @override
  String get stopTest => 'Testi durdur';

  @override
  String get startTest => 'Testi başlat';

  @override
  String get devicePreferenceSaveFailed =>
      'Cihaz tercihi kaydedilemedi. Tekrar deneyin.';

  @override
  String windowsDevicePermissionHint(String device) {
    return 'Windows erişimi kapalıysa $device erişimini ve masaüstü uygulamalarının erişimini açın. Sonra buraya dönüp testi yeniden başlatın.';
  }

  @override
  String windowsDevicePrivacyUnavailable(String device) {
    return 'Windows ayarları açılamadı. Ayarlar > Gizlilik ve güvenlik > $device bölümünü açın.';
  }

  @override
  String openWindowsDevicePrivacy(String device) {
    return 'Windows $device gizlilik ayarlarını aç';
  }

  @override
  String captureFailed(String device, String error) {
    return '$device açılamadı: $error';
  }

  @override
  String captureUnavailable(String device, String media) {
    return '$device açılamadı; cihazdan $media alınamadı. Cihazın bağlı olduğunu ve başka bir uygulama tarafından kullanılmadığını kontrol edin.';
  }

  @override
  String windowsCaptureAccessHint(String device) {
    return 'Windows ayarlarında $device erişimini ve masaüstü uygulamalarının erişimini açın.';
  }

  @override
  String appCaptureAccessHint(String device) {
    return 'Uygulamanın $device iznini kontrol edin.';
  }

  @override
  String captureRetryHint(String device) {
    return 'Ardından $device düğmesiyle tekrar deneyin.';
  }

  @override
  String get windowsAudioRestartRequired =>
      'Windows ses bileşeni güncel değil. Uygulamayı yeniden derleyip tamamen kapatarak yeniden başlatın.';

  @override
  String get windowsMicrophoneMissing =>
      'Windows varsayılan mikrofonu bulunamadı. Ses ayarlarından bir giriş aygıtı seçin.';

  @override
  String get englishLanguage => 'İngilizce';

  @override
  String get turkishLanguage => 'Türkçe';

  @override
  String get screenShareNotificationTitle => 'Ekranınız paylaşılıyor';

  @override
  String get screenShareNotificationBody =>
      'Paylaşımı durdurmak için toplantıya dönün.';

  @override
  String get permissionRequiredError => 'Bunun için yetkiniz yok.';

  @override
  String get permissionRemoveMembers => 'Üyeleri çıkarma';

  @override
  String get permissionRemoveMembersHint =>
      'Birini toplantıdan çıkarıp tekrar katılmasını engelleyebilir.';

  @override
  String get removeFromMeeting => 'Toplantıdan çıkar';

  @override
  String removeMemberTitle(String name) {
    return '$name toplantıdan çıkarılsın mı?';
  }

  @override
  String get removeMemberBody => 'Bu toplantıya tekrar katılamayacak.';

  @override
  String get remove => 'Çıkar';

  @override
  String get permissionAdmitMembers => 'Bekleyenleri içeri alma';

  @override
  String get permissionAdmitMembersHint =>
      'Bekleme odasını açıp kapatabilir, gelenleri içeri alabilir ya da reddedebilir.';

  @override
  String get audioVideoSettings => 'Ses ve görüntü';

  @override
  String get waitingRoom => 'Bekleme odası';

  @override
  String get waitingRoomHint =>
      'Gelenler, yetkililer içeri alana kadar bekler.';

  @override
  String get notifyArrivals => 'Gelenler için bildirim al';

  @override
  String get notifyArrivalsHint =>
      'Biri beklemeye başlayınca üstte bildirim gösterir.';

  @override
  String get waitingPeople => 'Bekleyenler';

  @override
  String waitingPeopleCount(int count) {
    return 'Bekleyenler ($count)';
  }

  @override
  String get admitAll => 'Hepsini içeri al';

  @override
  String get admit => 'İçeri al';

  @override
  String get reject => 'Reddet';

  @override
  String get noOneWaiting => 'Bekleyen yok';

  @override
  String arrivalTitle(String name) {
    return '$name katılmak istiyor';
  }

  @override
  String get waitingForAdmission => 'Yetkililerin sizi içeri alması bekleniyor';

  @override
  String get waitingForAdmissionHint =>
      'Bu toplantıda bekleme odası açık. Biri sizi içeri aldığında toplantıya katılacaksınız.';

  @override
  String get admissionRejected => 'Toplantıya alınmadınız.';

  @override
  String get waitingRequestEnded => 'Katılma isteğiniz sona erdi.';

  @override
  String get waitingRoomRejoin =>
      'Bekleme odası açık. İçeri alınmak için toplantıya yeniden katılın.';

  @override
  String get guestsRefusedLogin =>
      'Bu sunucu misafir kabul etmiyor. Devam etmek için giriş yapın.';

  @override
  String get changeServer => 'Başka bir sunucu kullan';

  @override
  String get serverTerms => 'Sunucu koşulları';

  @override
  String get serverTermsIntro =>
      'Kullandığınız toplantı sunucusunun koyduğu kurallar.';

  @override
  String get guestAccess => 'Misafir girişi';

  @override
  String get guestsAllowedValue =>
      'İzin veriliyor: toplantılar hesap olmadan kullanılabilir.';

  @override
  String get guestsRefusedValue =>
      'İzin verilmiyor: toplantıya katılmak ya da toplantı oluşturmak için hesap gerekir.';

  @override
  String get serverTermsUnreported =>
      'Bu sunucu koşullarını bildirmiyor. Misafir girişine izin veriliyor.';

  @override
  String get serverTermsUnavailable => 'Sunucuya ulaşılamadı.';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get meetingCooldown =>
      'Toplantı süre sınırına ulaştınız. Yeni bir toplantı açmadan önce biraz bekleyin.';

  @override
  String meetingCooldownMinutes(int minutes) {
    return 'Toplantı süre sınırına ulaştınız. $minutes dakika sonra yeni bir toplantı açabilirsiniz.';
  }

  @override
  String get meetingTimeLimit => 'Toplantı süre sınırı';

  @override
  String meetingTimeLimitValue(int minutes) {
    return 'Toplantı başına $minutes dakika';
  }

  @override
  String get noMeetingTimeLimit => 'Sınır yok';

  @override
  String get meetingCooldownTerm => 'Süre dolduktan sonra bekleme';

  @override
  String meetingCooldownValue(int minutes) {
    return 'Yeni toplantı açmadan önce $minutes dakika';
  }

  @override
  String get noMeetingCooldown => 'Bekleme yok';

  @override
  String minutesLeftNotice(int minutes) {
    return 'Toplantının bitmesine $minutes dakika kaldı.';
  }

  @override
  String get meetingTimeUp => 'Toplantı süre sınırına ulaştı ve sona erdi.';

  @override
  String meetingTimeLeft(String time) {
    return 'Kalan süre: $time';
  }

  @override
  String get social => 'Sosyal';

  @override
  String get homeTab => 'Ana sayfa';

  @override
  String get socialComingSoon => 'Sosyal özellikler yakında burada olacak.';

  @override
  String get account => 'Hesap';

  @override
  String get socialSignedOutTitle => 'Arkadaşların ve takımların burada';

  @override
  String get socialSignedOutBody =>
      'Arkadaş eklemek, takım kurmak ve onlarla tek dokunuşla buluşmak için giriş yap.';

  @override
  String get socialPreviewNote =>
      'Önizleme: bu ekrandaki kişiler ve takımlar örnek.';

  @override
  String get friends => 'Arkadaşlar';

  @override
  String get teams => 'Takımlar';

  @override
  String friendRequests(int count) {
    return 'İstekler ($count)';
  }

  @override
  String get presenceOnline => 'Çevrimiçi';

  @override
  String get presenceBusy => 'Meşgul';

  @override
  String get presenceInMeeting => 'Toplantıda';

  @override
  String get presenceOffline => 'Çevrimdışı';

  @override
  String lastSeenMinutes(int count) {
    return '$count dk önce';
  }

  @override
  String lastSeenHours(int count) {
    return '$count saat önce';
  }

  @override
  String lastSeenDays(int count) {
    return '$count gün önce';
  }

  @override
  String get callFriend => 'Ara';

  @override
  String get addFriend => 'Arkadaş ekle';

  @override
  String get acceptRequest => 'Kabul et';

  @override
  String get declineRequest => 'Reddet';

  @override
  String onlineCount(int count) {
    return '$count çevrimiçi';
  }

  @override
  String get createTeam => 'Takım kur';

  @override
  String teamMembers(int count) {
    return '$count üye';
  }

  @override
  String get teamLive => 'Toplantı sürüyor';

  @override
  String get joinTeamMeeting => 'Katıl';

  @override
  String get startTeamMeeting => 'Başlat';

  @override
  String get teamRoleOwner => 'Sahip';

  @override
  String get teamRoleAdmin => 'Yönetici';

  @override
  String get myProfile => 'Profilim';

  @override
  String get displayName => 'Görünen ad';

  @override
  String get statusMessage => 'Durum mesajı';

  @override
  String get shareProfile => 'Profili paylaş';

  @override
  String get editProfile => 'Profili düzenle';

  @override
  String get saveProfile => 'Kaydet';

  @override
  String get presenceTitle => 'Durum';

  @override
  String get videoCall => 'Görüntülü ara';

  @override
  String get chooseConversation => 'Bir sohbet seç';

  @override
  String get chooseConversationHint =>
      'Soldan bir arkadaşına ya da takımına bas, konuşmanız burada açılsın.';

  @override
  String get windowMinimize => 'Küçült';

  @override
  String get windowMaximize => 'Büyüt';

  @override
  String get windowRestore => 'Önceki boyuta getir';

  @override
  String get errorUserNotFound => 'Bu kullanıcı adıyla kimse yok.';

  @override
  String get errorCannotAddSelf => 'Kendini arkadaş olarak ekleyemezsin.';

  @override
  String get errorAlreadyFriends => 'Zaten arkadaşsınız.';

  @override
  String get errorRequestPending => 'Bu kişiye zaten istek gönderdin.';

  @override
  String get errorNotFriends => 'Bunun için arkadaş olmanız gerekiyor.';

  @override
  String get errorTeamRoleRequired =>
      'Bunu yalnızca takımın sahibi ya da yöneticileri yapabilir.';

  @override
  String get errorAlreadyTeamMember => 'Bu kişi zaten takımda.';

  @override
  String get errorTeamFull => 'Takım en fazla 50 kişi olabilir.';

  @override
  String get errorInvalidTeam => 'Takım adı 1-40 karakter olmalı.';

  @override
  String get friendNickLabel => 'Kullanıcı adı';

  @override
  String get sendFriendRequest => 'İstek gönder';

  @override
  String get friendRequestSent => 'Arkadaşlık isteği gönderildi.';

  @override
  String get teamNameLabel => 'Takım adı';

  @override
  String outgoingRequests(int count) {
    return 'Gönderilen ($count)';
  }

  @override
  String get cancelFriendRequest => 'Geri çek';

  @override
  String get noFriendsYet =>
      'Henüz arkadaşın yok. Sağ üstten kullanıcı adıyla ekleyebilirsin.';

  @override
  String get noTeamsYet =>
      'Henüz bir takımın yok. Sağ üstten bir takım kurabilirsin.';

  @override
  String get socialLoadFailed => 'Sosyal bilgiler alınamadı.';

  @override
  String meetingInviteFrom(String name) {
    return '$name bir toplantı başlattı';
  }

  @override
  String get meetingInviteMine => 'Bir toplantı başlattın';

  @override
  String get teamMembersTitle => 'Üyeler';

  @override
  String get addTeamMember => 'Üye ekle';

  @override
  String get noFriendsToAdd => 'Takıma ekleyebileceğin başka arkadaşın yok.';

  @override
  String get leaveTeam => 'Takımdan ayrıl';

  @override
  String leaveTeamBody(String team) {
    return '$team takımından ayrılacaksın.';
  }

  @override
  String get deleteTeam => 'Takımı sil';

  @override
  String deleteTeamBody(String team) {
    return '$team takımı ve sohbeti herkes için silinecek.';
  }

  @override
  String get removeFromTeam => 'Takımdan çıkar';

  @override
  String get removeFriend => 'Arkadaşlıktan çıkar';

  @override
  String removeFriendBody(String name) {
    return '$name arkadaş listenden çıkarılacak.';
  }

  @override
  String get profileSaved => 'Profil kaydedildi.';

  @override
  String get choosePhoto => 'Fotoğraf seç';

  @override
  String get removePhoto => 'Fotoğrafı kaldır';

  @override
  String get profilePhoto => 'Profil fotoğrafı';

  @override
  String get photoSaved => 'Profil fotoğrafı güncellendi.';

  @override
  String get errorInvalidImage => 'Bu dosya bir resim olarak açılamadı.';

  @override
  String get errorImageTooLarge => 'Bu resim çok büyük.';

  @override
  String get notificationNewMessage => 'Yeni mesaj';

  @override
  String notificationFromSender(String sender, String text) {
    return '$sender: $text';
  }

  @override
  String notificationCall(String sender) {
    return '$sender seni toplantıya çağırıyor';
  }

  @override
  String get notificationChannelMessages => 'Mesajlar';

  @override
  String get notificationOpen => 'Aç';

  @override
  String get trayOpen => 'REISUB Meeting\'i aç';

  @override
  String get trayQuit => 'Çık';

  @override
  String get runInBackground => 'Kapatınca arka planda çalış';

  @override
  String get runInBackgroundHint =>
      'Mesajlar bildirim olarak gelmeye devam eder. Tamamen çıkmak için tepsi simgesini kullan.';

  @override
  String get startAtLogin => 'Oturum açılınca başlat';

  @override
  String get startAtLoginHint => 'Arka planda başlar, mesajlara hazır olur.';

  @override
  String get callIncoming => 'seni arıyor';

  @override
  String callTeamIncoming(String caller) {
    return '$caller toplantıyı başlattı';
  }

  @override
  String get callAnswer => 'Katıl';

  @override
  String get callDecline => 'Reddet';

  @override
  String get callChannel => 'Aramalar';

  @override
  String get callMissedChannel => 'Cevapsız aramalar';

  @override
  String get callMissed => 'Cevapsız arama';

  @override
  String callDeclinedBy(String name) {
    return '$name aramayı reddetti';
  }

  @override
  String get callUnanswered => 'Cevap veren olmadı';

  @override
  String get callFullScreenTitle => 'Kilit ekranında arama';

  @override
  String get callFullScreenBody =>
      'Telefon kilitliyken aramaların tam ekran çalması için REISUB Meeting\'e tam ekran bildirim izni ver.';

  @override
  String get callFullScreenAllow => 'İzin ver';

  @override
  String get callFullScreenLater => 'Sonra';

  @override
  String get annotationDraw => 'Ekrana çiz';

  @override
  String get annotationPen => 'Kalem';

  @override
  String get annotationEraser => 'Silgi';

  @override
  String get annotationColor => 'Kalem rengi';

  @override
  String get annotationLineWidth => 'Çizgi kalınlığı';

  @override
  String get annotationClearMine => 'Çizimlerimi sil';

  @override
  String get annotationClearAll => 'Tüm çizimleri sil';

  @override
  String get annotationLetOthersDraw => 'Diğerleri çizebilsin';

  @override
  String get annotationOthersMayDraw => 'Diğerleri çizebiliyor';

  @override
  String get annotationDone => 'Çizimi bitir';

  @override
  String get shareBarBackToMeeting => 'Toplantıya dön';

  @override
  String get shareBarOpen => 'Paylaşım çubuğu';

  @override
  String get shareBarMove => 'Taşımak için sürükleyin';

  @override
  String get shareBarVisibleToOthers =>
      'Tüm ekranınız paylaşılırken bu çubuğu diğerleri de görür.';

  @override
  String get computerAudioOn => 'Bilgisayar sesini paylaşmayı durdur';

  @override
  String get computerAudioOff => 'Bilgisayar sesini paylaş';

  @override
  String get computerAudioUnavailable => 'Bilgisayar sesi yakalanamadı';

  @override
  String get muteMicrophone => 'Mikrofonu kapat';

  @override
  String get turnCameraOn => 'Kamerayı aç';

  @override
  String get turnCameraOff => 'Kamerayı kapat';

  @override
  String get speakerName => 'Hoparlör';

  @override
  String get speakerSelectionHint => 'Toplantının sesinin çıkacağı cihazı seç';

  @override
  String get speakerSelectionTest => 'Hoparlör seçimi';

  @override
  String get speakerOutputHint =>
      'Diğerlerinin sesi hemen seçtiğin hoparlöre geçer';

  @override
  String get speakerSettingsHint =>
      'Seçimin kaydedilir; süren toplantı dahil her toplantıda ses buradan çıkar.';

  @override
  String get speakerEchoHint =>
      'Konuş: seçtiğin hoparlörden kendi sesini duymalısın. Yankı yapmaması için kulaklık daha iyi.';

  @override
  String get speakerEchoStart => 'Kendimi dinle';

  @override
  String get speakerSelectFailed => 'Bu hoparlöre geçilemedi.';

  @override
  String get showShareBar => 'Paylaşım çubuğu';

  @override
  String get showShareBarHint =>
      'Bu bilgisayarda ekranını paylaşırken pencere çubuğa dönüşsün';

  @override
  String get shareBarHide => 'Çubuğu gizle';

  @override
  String updateAvailable(String version) {
    return '$version sürümü çıktı';
  }

  @override
  String updateCurrent(String current) {
    return 'Şu an $current kullanıyorsun.';
  }

  @override
  String get updateNow => 'Güncelle';

  @override
  String get updateLater => 'Sonra';

  @override
  String get updateSkip => 'Bu sürümü atla';

  @override
  String get updateWhatsNew => 'Neler yeni?';

  @override
  String get updateOpenPage => 'İndirme sayfasını aç';

  @override
  String get updateDownloading => 'İndiriliyor…';

  @override
  String get updateInstalling => 'Kuruluyor…';

  @override
  String get updateLinuxHint =>
      'Bilgisayarın parolanı soracak; sonra uygulama yeni sürümle yeniden açılır.';

  @override
  String get updateWindowsHint =>
      'Kurulum için uygulama kapanır ve yeni sürümle yeniden açılır.';

  @override
  String get updateAndroidHint =>
      'Android yeni sürüm için kurulum ekranını açacak.';

  @override
  String get updatePageHint =>
      'Bu kopya paketten kurulmamış: yeni sürümü indirme sayfasından al.';

  @override
  String get updateFailedDownload =>
      'İndirilemedi. Bağlantını denetleyip yeniden dene.';

  @override
  String get updateFailedChecksum =>
      'İnen dosya bozuk çıktı, kurulmadı. Yeniden dene.';

  @override
  String get updateFailedPermission =>
      'Bu uygulamanın uygulama yüklemesine izin ver, sonra yeniden dene.';

  @override
  String get updateFailedInstall => 'Yeni sürüm kurulamadı.';

  @override
  String get updateCancelled => 'Kurulum iptal edildi.';

  @override
  String updateUpToDate(String version) {
    return 'Güncel ($version)';
  }

  @override
  String get updateCheckFailed => 'Güncellemeler denetlenemedi';

  @override
  String get updateChecking => 'Denetleniyor…';

  @override
  String get updateAutomatic => 'Güncellemeleri kendiliğinden denetle';

  @override
  String get updateAutomaticHint =>
      'Günde iki kez; yeni sürüm çıkınca haber verilir';

  @override
  String get memberVolume => 'Ses düzeyi';

  @override
  String get memberVolumeReset => '%100\'e döndür';
}
