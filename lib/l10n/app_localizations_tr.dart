// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get error => 'Hata';

  @override
  String get ok => 'Tamam';

  @override
  String get cancel => 'İptal';

  @override
  String get save => 'Kaydet';

  @override
  String get back => 'Geri';

  @override
  String get requiredField => 'Bu alan zorunludur';

  @override
  String get invalidUrl => 'Lütfen geçerli bir URL girin';

  @override
  String get errorActivityUploadFailed => 'Etkinlik yüklenemedi';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Etkinlik yüklenemedi: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Dosya biçimi desteklenmiyor';

  @override
  String get errorActivityIngestionInvalidFile => 'Dosya bozuk veya okunamadı';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Dosyada hiç etkinlik bulunamadı';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Etkinlik içe aktarılırken bir sorun oluştu. Lütfen tekrar deneyin.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Etkinlik sağlayıcısı şu anda kullanılamıyor. Lütfen daha sonra tekrar deneyin.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Etkinlik yükleme henüz yapılandırılmadı';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Geçici etkinlik dosyası silinemedi';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Etkinlik yükleme dosyası hazırlanamadı';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Bu yerel etkinlik bulunamadı';

  @override
  String get errorActivityLocalDeleteFailed => 'Yerel etkinlik silinemedi';

  @override
  String get errorLocalDataDeleteFailed =>
      'Oturum kapatıldı, ancak bazı yerel veriler silinemedi';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Yerel verileri silmeden önce geçerli kaydı bitirin veya atın';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Bu veriler Endurain\'in daha yeni bir sürümü tarafından kaydedildi. Açmak için uygulamayı güncelleyin.';

  @override
  String get errorAccountDeletionAlreadyPending => 'Bu hesap zaten siliniyor';

  @override
  String get errorAccountDeletionFailed => 'Hesap silinemedi. Tekrar deneyin';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Bu sunucunun tek yöneticisi sizsiniz. Hesabınızı silmeden önce başka bir kullanıcıyı yönetici yapın';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Hesap bilgileriniz yüklenemedi. Tekrar deneyin';

  @override
  String get errorAccountDeletionStepUpFailed => 'Parola veya kod yanlış';

  @override
  String get errorActivityLocalGpxMissing =>
      'Yerel etkinlik dosyası kullanılamıyor';

  @override
  String get errorActivityLocalLoadFailed => 'Yerel etkinlikler yüklenemedi';

  @override
  String get errorActivityLocalRecordInvalid => 'Bu etkinlik kaydedilemedi';

  @override
  String get errorActivityLocalSaveFailed =>
      'Etkinlik yerel olarak kaydedilemedi';

  @override
  String get errorFetchProvidersFailed =>
      'Oturum açma sağlayıcıları yüklenemedi';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Oturum açma sağlayıcıları yüklenemedi: $details';
  }

  @override
  String get errorFetchServerSettingsFailed => 'Sunucu ayarları yüklenemedi';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Sunucu ayarları yüklenemedi: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Antrenman bir etkinlik dosyasına dönüştürülemedi';

  @override
  String get errorHealthImportFailed => 'Antrenman içe aktarılamadı';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Antrenman içe aktarılamadı: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Sağlık verilerine erişim reddedildi';

  @override
  String get errorHealthUnavailable =>
      'Sağlık verileri bu cihazda kullanılamıyor';

  @override
  String get errorHealthReadFailed => 'Sağlık verileri okunamadı';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Sağlık verileriniz yüklenemedi. Lütfen tekrar deneyin.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Değişikliğiniz kaydedilemedi. Lütfen tekrar deneyin.';

  @override
  String get errorHealthEntryChanged =>
      'Bu arada başka bir yerde değiştirildi. Kontrol edip tekrar kaydedin.';

  @override
  String get errorHealthEntryExists =>
      'Bu gün için zaten kendinize ait bir kaydınız var. Onu değiştirmek için tekrar kaydedin.';

  @override
  String get errorHealthEntryInvalid =>
      'Sunucu bu değerleri kabul etmedi. Değerleri kontrol edip tekrar deneyin.';

  @override
  String get errorHealthFastOverlaps =>
      'Bu oruç başka bir oruçla çakışıyor ya da başka bir oruç hâlâ devam ediyor.';

  @override
  String get errorHealthSaveFailed =>
      'Antrenman Sağlık verilerine kaydedilemedi';

  @override
  String get errorLoginError => 'Oturum açılamadı';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Oturum açılamadı: $details';
  }

  @override
  String get errorLoginFailed => 'Oturum açma başarısız oldu';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Oturum açma başarısız oldu: $details';
  }

  @override
  String get errorMfaVerificationError => 'MFA kodu doğrulanamadı';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'MFA kodu doğrulanamadı: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA doğrulaması başarısız oldu';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA doğrulaması başarısız oldu: $details';
  }

  @override
  String get errorNoSessionIdReceived => 'Sunucudan oturum kimliği alınmadı';

  @override
  String get errorMfaSessionMissing =>
      'Oturum açma oturumunuz kayboldu. Lütfen tekrar oturum açın.';

  @override
  String get errorSsoCallbackFailed =>
      'Çoklu oturum açma (SSO) tamamlanamadı. Lütfen tekrar deneyin.';

  @override
  String get errorNotAuthenticated => 'Oturum açmadınız';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Oturum açma doğrulayıcısı bulunamadı. Lütfen oturum açmayı yeniden başlatın.';

  @override
  String get errorServerUrlNotConfigured => 'Sunucu URL\'si yapılandırılmadı';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Bu sunucu güvenli (HTTPS) bir bağlantı gerektiriyor';

  @override
  String get errorSessionExpired =>
      'Oturumunuzun süresi doldu. Lütfen tekrar oturum açın.';

  @override
  String get errorSsoTokenExchangeError => 'SSO oturum açma tamamlanamadı';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'SSO oturum açma tamamlanamadı: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Belirteç değişimi başarısız oldu';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Belirteç değişimi başarısız oldu: $details';
  }

  @override
  String get errorRequestTimeout =>
      'İstek zaman aşımına uğradı. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get errorNetworkUnavailable =>
      'Sunucuya ulaşılamadı. Bağlantınızı ve sunucu adresini kontrol edin';

  @override
  String get errorSecureConnectionFailed =>
      'Sunucuyla güvenli bağlantı kurulamadı. Sertifikasının geçerli olduğunu ve bu cihaz tarafından güvenilir kabul edildiğini, ayrıca cihazın tarih ve saatinin doğru olduğunu kontrol edin.';

  @override
  String get errorServerUpgradeInProgress =>
      'Sunucu yükseltiliyor. Daha sonra tekrar deneyin.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Bu sunucu Endurain\'in eski bir sürümünü çalıştırıyor. Uygulama Endurain $minimumVersion veya daha yeni bir sürüm gerektirir.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Güvenli depolamadan silinemiyor. Cihaz depolamanız kullanılamıyor olabilir.';

  @override
  String get errorSecureStorageReadFailed =>
      'Güvenli depolamadan okunamıyor. Cihaz depolamanız kullanılamıyor olabilir.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Güvenli depolamaya yazılamıyor. Cihaz depolamanız kullanılamıyor olabilir.';

  @override
  String get errorSettingSaveFailed => 'Bu ayar kaydedilemedi';

  @override
  String get errorUnexpectedResponseFormat =>
      'Sunucu beklenmeyen bir yanıt döndürdü';

  @override
  String get errorUnsupportedHttpMethod => 'Desteklenmeyen HTTP yöntemi';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Desteklenmeyen HTTP yöntemi: $details';
  }

  @override
  String get errorSignUpFailed => 'Hesap oluşturulamadı';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Hesap oluşturulamadı: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Doğrulama e-postası yeniden gönderilemedi. Daha sonra yeniden deneyin.';

  @override
  String get errorSignUpUsernameTaken => 'Bu kullanıcı adı zaten alınmış';

  @override
  String get errorSignUpDisabled => 'Bu sunucu yeni hesap kabul etmiyor';

  @override
  String get errorSignUpStepUnsupported =>
      'Sunucu kayda, uygulamanın bu sürümünün desteklemediği bir adımla yanıt verdi. Uygulamayı güncelleyip yeniden deneyin.';

  @override
  String get errorLoginInvalidCredentials =>
      'Kullanıcı adı veya parola yanlış. Yakın zamanda kaydolduysanız hesabınız hâlâ e-posta doğrulamasını veya bir yöneticinin onayını bekliyor olabilir.';

  @override
  String get loginTitle => 'Oturum aç';

  @override
  String get login => 'Oturum aç';

  @override
  String get logout => 'Oturumu kapat';

  @override
  String get logoutConfirmTitle => 'Oturumu kapat';

  @override
  String get logoutConfirmMessage =>
      'Oturumu kapatmak istediğinizden emin misiniz?';

  @override
  String get legacyDataTitle => 'Sunucu güncellemesinden önceki etkinlikler';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Bu cihazda, bu sunucudaki bir hesap için sunucu güncellenmeden önce kaydedilmiş etkinlikler var. Bunlar sizin mi, $username? Öyleyse hâlâ bekleyenler hesabınıza yüklenecek.';
  }

  @override
  String get legacyDataMessage =>
      'Bu cihazda, bu sunucudaki bir hesap için sunucu güncellenmeden önce kaydedilmiş etkinlikler var. Bunlar az önce oturum açtığınız hesaba mı ait? Öyleyse hâlâ bekleyenler o hesaba yüklenecek.';

  @override
  String get legacyDataConfirm => 'Benim';

  @override
  String get legacyDataDecline => 'Benim değil';

  @override
  String get errorActivityUploadLimit =>
      'Sunucuda devam eden çok fazla yüklemeniz var. Uygulama daha sonra yeniden deneyecek.';

  @override
  String get errorPasswordChangeFailed => 'Parola değiştirilemedi';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Parola değiştirilemedi: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Bu sunucu, uygulamanın bu sürümünün desteklemediği bir oturum açma adımı istedi. Uygulamayı güncelleyip yeniden deneyin.';

  @override
  String get errorSsoEmailMissing =>
      'Kimlik sağlayıcınız, hesabınızı oluşturmak için gereken e-posta adresini paylaşmadı.';

  @override
  String get errorSsoEmailUnverified =>
      'Kimlik sağlayıcınız e-posta adresinizi doğrulamadı. Orada doğrulayıp yeniden deneyin.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Bu oturum açmayla eşleşen bir hesap yok ve bu sunucu hesapları otomatik olarak oluşturmuyor. Yöneticinize danışın.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Bu e-posta adresini zaten bir hesap kullanıyor, ancak bu sağlayıcı o hesaba oturum açamıyor. Başka bir yolla oturum açın veya yöneticinize danışın.';

  @override
  String get errorSsoApprovalPending =>
      'Hesabınız bir yöneticinin onayını bekliyor.';

  @override
  String get errorSsoAccountDisabled =>
      'Bu hesap devre dışı. Yöneticinizle iletişime geçin.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Bu sunucu bu uygulamadan çoklu oturum açmaya izin vermiyor. Yöneticinizden com.endurain.endurain:/auth/sso/callback adresini ALLOWED_REDIRECT_URIS listesine eklemesini isteyin.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Yöneticiniz iki adımlı doğrulama istiyor. Endurain web uygulamasında kurun ve yeniden deneyin.';

  @override
  String get errorActivityFileTooLarge =>
      'Etkinlik dosyası bu sunucu için çok büyük';

  @override
  String get errorActivityUnsupportedFileType =>
      'Bu sunucu bu tür etkinlik dosyasını kabul etmiyor';

  @override
  String get errorTooManyRequests =>
      'Çok fazla deneme. Biraz bekleyip yeniden deneyin.';

  @override
  String get passwordChangeTitle => 'Yeni bir parola seçin';

  @override
  String get passwordChangeMessage =>
      'Bir yönetici parolanızı belirledi. Oturum açmayı tamamlamak için yeni bir parola seçin.';

  @override
  String get newPassword => 'Yeni parola';

  @override
  String get confirmNewPassword => 'Yeni parolayı onaylayın';

  @override
  String get passwordsDoNotMatch => 'Parolalar eşleşmiyor';

  @override
  String get changePassword => 'Parolayı değiştir';

  @override
  String get logoutServerFailedWarning =>
      'Sunucudan oturum kapatılamadı, ancak yerel olarak kapatıldı';

  @override
  String get logoutAndDeleteLocalData => 'Oturumu kapat ve yerel verileri sil';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Bu cihazda saklanan etkinlikler, rotalar, sağlık içe aktarımları ve saat oturumları, henüz yüklenmemiş etkinlikler dahil silinecek. Bu işlem geri alınamaz.';

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteAccountWarning =>
      'Bu işlem Endurain hesabınızı ve sunucunun hesabınız için tuttuğu her şeyi kalıcı olarak siler: etkinlikler, sağlık verileri, ekipman ve ayarlar. Bu cihazda saklanan etkinlikler ve sağlık içe aktarmaları da silinir.';

  @override
  String get deleteAccountInWebApp =>
      'Hesabınız bir kimlik sağlayıcı üzerinden oturum açtığından, silme işlemi Endurain web uygulamasında yeniden oturum açılarak onaylanır. Web uygulamasını açın ve hesabı güvenlik ayarlarından silin. Ardından bu cihazın sakladıklarını kaldırmak için burada “Oturumu kapat ve yerel verileri sil” seçeneğini kullanın.';

  @override
  String get deleteAccountOpenWebApp => 'Web uygulamasını aç';

  @override
  String get deleteAccountConfirmTitle => 'Hesabınız silinsin mi?';

  @override
  String get deleteAccountConfirmMessage =>
      'Hesabınız ve tüm verileri kalıcı olarak silinecek. Bu işlem geri alınamaz.';

  @override
  String get deleteAccountDone => 'Hesabınız silindi.';

  @override
  String get ssoBrowserLaunchFailed =>
      'SSO oturum açma sistem tarayıcısında açılamadı';

  @override
  String ssoSignInWith(String provider) {
    return '$provider ile oturum aç';
  }

  @override
  String get ssoOrDivider => 'VEYA';

  @override
  String get next => 'İleri';

  @override
  String get username => 'Kullanıcı adı';

  @override
  String get usernameHint => 'Kullanıcı adınızı girin';

  @override
  String get password => 'Parola';

  @override
  String get passwordHint => 'Parolanızı girin';

  @override
  String get showPassword => 'Parolayı göster';

  @override
  String get mfaTitle => 'İki faktörlü kimlik doğrulama';

  @override
  String get mfaCode => 'MFA kodu';

  @override
  String get mfaCodeHint => '6 haneli kodu girin';

  @override
  String get mfaCodeRequired => 'Lütfen MFA kodunu girin';

  @override
  String get mfaBackupCode => 'Yedek kod';

  @override
  String get mfaBackupCodeHint =>
      '8 karakterli yedek kodlarınızdan birini girin';

  @override
  String get mfaUseBackupCode => 'Yedek kod kullan';

  @override
  String get mfaUseAuthenticatorCode =>
      'Kimlik doğrulama uygulaması kodu kullan';

  @override
  String get verify => 'Doğrula';

  @override
  String get signUpLink => 'Hesabınız yok mu? Kaydolun';

  @override
  String get signUpCreateAccount => 'Hesap oluştur';

  @override
  String get signUpName => 'Ad';

  @override
  String get signUpEmail => 'E-posta';

  @override
  String get signUpConfirmPassword => 'Parolayı onaylayın';

  @override
  String get signUpPasswordFromEmail =>
      'Parolanızı size e-postayla göndereceğimiz bağlantıdan seçeceksiniz.';

  @override
  String get signUpInvalidUsername =>
      'Yalnızca Türkçe karakter içermeyen a–z harflerini, rakam, nokta, kısa çizgi ve alt çizgi kullanın';

  @override
  String get signUpInvalidEmail => 'Geçerli bir e-posta adresi girin';

  @override
  String signUpPasswordTooShort(int min) {
    return 'En az $min karakter kullanın';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'E-postanızı kontrol edin. Adresinizi doğrulamak ve parolanızı seçmek için $email adresine gönderdiğimiz bağlantıyı açın.';
  }

  @override
  String get signUpAwaitApproval =>
      'Hesabınız oluşturuldu. Oturum açabilmeniz için bir yöneticinin onaylaması gerekiyor.';

  @override
  String get signUpReady =>
      'Hesabınız oluşturuldu. Artık oturum açabilirsiniz.';

  @override
  String get signUpBackToLogin => 'Oturum açmaya dön';

  @override
  String get signUpResendVerification => 'Doğrulama e-postasını yeniden gönder';

  @override
  String get signUpResendSent =>
      'Bu adres doğrulama bekliyorsa yeni bir e-posta yolda.';

  @override
  String get activityDiscard => 'At';

  @override
  String get activityDiscardConfirmMessage =>
      'Bu, bu etkinlik için kaydedilen noktaları silecektir.';

  @override
  String get activityDiscardConfirmTitle => 'Etkinlik atılsın mı?';

  @override
  String get activityLocationPermissionDenied =>
      'Bir etkinlik kaydetmek için konum izni gereklidir.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Konum izni engellendi. Konum erişimine izin vermek için ayarları açın.';

  @override
  String get activityLocationPrecisionRequired =>
      'Kayıt için hassas konum gerekir. Hassas konuma izin vermek için ayarları açın.';

  @override
  String get activityLocationServiceDisabled => 'Konum hizmetleri devre dışı.';

  @override
  String get activityLocationStreamFailed =>
      'Konum güncellemeleri beklenmedik şekilde durdu.';

  @override
  String get activityGpxGenerationFailed =>
      'Etkinlik GPX dosyası oluşturulamadı.';

  @override
  String get activityLocalSaveFailed => 'Bu etkinlik bu cihaza kaydedilemedi.';

  @override
  String get activityOpenSettings => 'Ayarları aç';

  @override
  String get activityPause => 'Duraklat';

  @override
  String get activityRecordingEmpty => 'Hiç GPS noktası kaydedilmedi.';

  @override
  String get activityRecordingFailed => 'Kayıt başarısız oldu.';

  @override
  String get activityResume => 'Sürdür';

  @override
  String get activityRetryUpload => 'Yüklemeyi yeniden dene';

  @override
  String get activityDone => 'Bitti';

  @override
  String get activityViewHistory => 'Geçmişi görüntüle';

  @override
  String get activityDeleteLocal => 'Yerel kopyayı sil';

  @override
  String get activityExportFile => 'Etkinlik dosyasını paylaş';

  @override
  String get activityExportFileSubject => 'Endurain etkinliği';

  @override
  String get activityDeleteLocalConfirmTitle => 'Yerel etkinlik silinsin mi?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Bu, yerel etkinlik kaydını ve etkinlik dosyasını bu cihazdan kaldırır.';

  @override
  String get activityStart => 'Başlat';

  @override
  String get activityTrackingNotificationTitle => 'Etkinlik kaydediliyor';

  @override
  String get activityTrackingNotificationText =>
      'Endurain, bu etkinliği kaydetmek için konumunuzu izliyor.';

  @override
  String get activityStatDistance => 'Mesafe';

  @override
  String get activityStatDuration => 'Süre';

  @override
  String get activityStatElapsedTime => 'Geçen süre';

  @override
  String get activityStatSpeed => 'Hız';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Maks. hız';

  @override
  String get activityStatElevationGain => 'Yükselti kazancı';

  @override
  String get activityStatHeartRate => 'Nabız';

  @override
  String get activityStatAvgHeartRate => 'Ort. nabız';

  @override
  String get activityStatPower => 'Güç';

  @override
  String get activityStatAvgPower => 'Ort. güç';

  @override
  String get activityStatCadence => 'Kadans';

  @override
  String get activityStatAvgCadence => 'Ort. kadans';

  @override
  String get activityStop => 'Durdur';

  @override
  String get activityStopAndSave => 'Durdur ve kaydet';

  @override
  String get activityStopConfirmMessage =>
      'Bu kaydı tutmak mı yoksa atmak mı istediğinizi seçin.';

  @override
  String get activityStopConfirmTitle => 'Etkinlik sonlandırılsın mı?';

  @override
  String get activityStopping => 'Durduruluyor';

  @override
  String get activityTypeHike => 'Doğa yürüyüşü';

  @override
  String get activityTypeLabel => 'Etkinlik türü';

  @override
  String get activityTypeOther => 'Diğer';

  @override
  String get activityTypeRide => 'Bisiklet';

  @override
  String get activityTypeRun => 'Koşu';

  @override
  String get activityTypeWalk => 'Yürüyüş';

  @override
  String get activityTypeTrailRun => 'Patika koşusu';

  @override
  String get activityTypeTrackRun => 'Pist koşusu';

  @override
  String get activityTypeGravelRide => 'Gravel bisiklet';

  @override
  String get activityTypeMtbRide => 'Dağ bisikleti';

  @override
  String get activityTypeCommutingRide => 'İşe bisikletle gidiş';

  @override
  String get activityTypeEbikeRide => 'Elektrikli bisiklet';

  @override
  String get activityTypeEbikeMountainRide => 'Elektrikli dağ bisikleti';

  @override
  String get activityTypeSnowShoeing => 'Kar ayakkabısı yürüyüşü';

  @override
  String get activityTypeSailing => 'Yelken';

  @override
  String get activityTypeRowing => 'Kürek';

  @override
  String get activityTypeKayaking => 'Kano';

  @override
  String get activityTypeStandUpPaddling => 'Ayakta kürek (SUP)';

  @override
  String get activityTypeSurf => 'Sörf';

  @override
  String get activityTypeWindsurf => 'Rüzgâr sörfü';

  @override
  String get activityTypeOpenWaterSwimming => 'Açık su yüzme';

  @override
  String get activityTypeAlpineSki => 'Alp kayağı';

  @override
  String get activityTypeNordicSki => 'Kayaklı koşu';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Buz pateni';

  @override
  String get activityTypeInlineSkating => 'Paten';

  @override
  String get activityTypeGroupRunning => 'Koşu';

  @override
  String get activityTypeGroupCycling => 'Bisiklet';

  @override
  String get activityTypeGroupWalking => 'Yürüyüş ve doğa yürüyüşü';

  @override
  String get activityTypeGroupWater => 'Su sporları';

  @override
  String get activityTypeGroupWinter => 'Kış sporları';

  @override
  String get activityTypeMore => 'Diğer etkinlikler';

  @override
  String get activityUploadFailed => 'Yükleme başarısız oldu';

  @override
  String get activityUploadCleanupFailed =>
      'Yüklendi, ancak temizleme başarısız oldu';

  @override
  String get activityUploadReady => 'Yüklemeye hazır';

  @override
  String get activityUploadAwaitingSignIn =>
      'Bu cihaza kaydedildi. Oturum açtıktan sonra yüklenecek.';

  @override
  String get activityUploaded => 'Yüklendi';

  @override
  String get activityUploading => 'Yükleniyor';

  @override
  String get activityUploadStatusPending => 'Beklemede';

  @override
  String get activityUploadStatusUploaded => 'Yüklendi';

  @override
  String get activityUploadStatusFailed => 'Başarısız';

  @override
  String get activityHistoryTitle => 'Etkinlik geçmişi';

  @override
  String get activityHistorySettingsSubtitle =>
      'Bu cihaza kaydedilmiş tamamlanan etkinlikler';

  @override
  String get activityRetainUploadedFiles =>
      'Yüklenen etkinlik dosyalarını sakla';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Tamamlanan etkinlik dosyalarını yükledikten sonra uygulamanın özel deposunda saklar.';

  @override
  String get activityAutoPauseTitle => 'Otomatik duraklatma';

  @override
  String get activityAutoPauseSubtitle =>
      'Hareket etmeyi bıraktığınızda otomatik olarak duraklatır';

  @override
  String get activityAutoPauseToggleLabel => 'Otomatik duraklat';

  @override
  String get activityAutoPauseToggleDescription =>
      'Hareket etmeyi bıraktığınızda kayıt otomatik olarak duraklatılır ve tekrar hareket etmeye başladığınızda devam eder.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Duraklatmadan önce hareketsiz geçecek süreyi seçin.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Wear OS uygulaması da bu ayarı kullanır. Durduğunuz anda, gecikme olmadan duraklatır. Otomatik duraklatma yalnızca saatin desteklediği etkinliklerde çalışır. Saatte zaten devam eden bir antrenman, başladığı ayarı korur.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Apple Watch uygulaması da bu ayarları kullanır. Saatte zaten devam eden bir antrenman, başladığı ayarı korur.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds saniye';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Apple Sağlık\'tan nabız';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'AirPods Pro 3 gibi aygıtlardan nabzı kaydeder. Bu durumda kayıt başlatmak, başka bir uygulamada devam eden antrenmanı bitirir. Bluetooth nabız sensörü bağlıyken kullanılmaz.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Apple Sağlık\'taki nabız kullanılsın mı?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Böylece AirPods Pro 3 gibi aygıtlardan nabız kaydedilir. iOS buna yalnızca Endurain bir antrenman yürütürken izin verir ve bu, başka bir uygulamada devam eden antrenmanı bitirir. Bunu daha sonra Ayarlar > Sensörler bölümünden değiştirebilirsiniz.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Nabzı kullan';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Kullanma';

  @override
  String get activityAutoPausedIndicator => 'Otomatik duraklatıldı';

  @override
  String get activityPausedIndicator => 'Duraklatıldı';

  @override
  String get activityLiveActivityStale =>
      'Kayda devam etmek için Endurain\'i açın';

  @override
  String get startCountdownSettingsTitle => 'Başlangıç geri sayımı';

  @override
  String get startCountdownSettingsSubtitle => 'Kayıt başlamadan önce geri say';

  @override
  String get startCountdownToggleLabel => 'Başlamadan önce geri say';

  @override
  String get startCountdownToggleDescription =>
      'Kayıt başlamadan önce telefonunuzu kaldırmanız için zaman tanır.';

  @override
  String get startCountdownDurationHelperText =>
      'Geri sayımın ne kadar süreceğini seçin.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds saniye';
  }

  @override
  String get startCountdownVoiceLabel => 'Geri sayımı sesli oku';

  @override
  String get startCountdownVoiceDescription =>
      'Son saniyeleri sesli okur ve kayıt başladığında haber verir.';

  @override
  String get activityStartCountdownTitle => 'Kaydın başlamasına';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Kalan saniye: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Şimdi başlat';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds sn';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Kayıt başladı';

  @override
  String get audioAnnouncementsAutoPaused => 'Kayıt duraklatıldı';

  @override
  String get audioAnnouncementsAutoResumed => 'Kayıt sürdürüldü';

  @override
  String get activityHistoryEmpty =>
      'Bu cihaza kaydedilmiş tamamlanan etkinlik yok.';

  @override
  String get activityHistoryLoadFailed => 'Yerel etkinlikler yüklenemedi.';

  @override
  String get activityHistoryRefresh => 'Yenile';

  @override
  String get activityHistoryLocalActivities => 'Yerel etkinlikler';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Süre: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Mesafe: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Yükleme: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Daha fazla yükle';

  @override
  String get activityHistoryDetailsTitle => 'Etkinlik ayrıntıları';

  @override
  String get activityHistoryDetailsMissing =>
      'Bu yerel etkinlik artık kullanılamıyor.';

  @override
  String get activityHistorySummary => 'Özet';

  @override
  String get activityHistoryActions => 'İşlemler';

  @override
  String get activityHistoryType => 'Tür';

  @override
  String get activityHistoryStartedAt => 'Başladı';

  @override
  String get activityHistoryEndedAt => 'Bitti';

  @override
  String get activityHistoryDurationLabel => 'Süre';

  @override
  String get activityHistoryDistanceLabel => 'Mesafe';

  @override
  String get activityHistoryAverageSpeed => 'Ortalama hız';

  @override
  String get activityHistoryPointCount => 'GPS noktaları';

  @override
  String get activityHistoryUploadStatusLabel => 'Yükleme';

  @override
  String get activityHistoryFileStatus => 'Etkinlik dosyası';

  @override
  String get activityRouteMapSemanticsLabel => 'Etkinliğin rotasının haritası';

  @override
  String get activityHistoryFileAvailable => 'Bu cihaza kaydedildi';

  @override
  String get activityHistoryFileMissing => 'Bu cihazda kullanılamıyor';

  @override
  String get recordTab => 'Kayıt';

  @override
  String get myLocation => 'Konumum';

  @override
  String get mapSemanticsLabel => 'Konumunuzun ve kaydedilen rotanın haritası';

  @override
  String get settingsTab => 'Ayarlar';

  @override
  String get endurainTrademarkNotice =>
      'Endurain®, João Vitória Silva\'nın tescilli ticari markasıdır.';

  @override
  String get settingsScreen => 'Ayarlar';

  @override
  String get settingsSectionAccount => 'Hesap';

  @override
  String get settingsSectionGeneral => 'Genel';

  @override
  String get settingsSectionRecording => 'Kayıt';

  @override
  String get settingsSectionDevices => 'Cihazlar ve entegrasyonlar';

  @override
  String get settingsSectionData => 'Veriler';

  @override
  String get settingsSectionPrivacySupport => 'Gizlilik ve destek';

  @override
  String get deviceAccessTitle => 'Cihaz erişimi';

  @override
  String get deviceAccessSubtitle =>
      'Konum ve sağlık verilerine erişimi yönetin';

  @override
  String get deviceAccessLocationSection => 'Konum';

  @override
  String get deviceAccessHealthSection => 'Sağlık verileri';

  @override
  String get deviceAccessLocationTitle => 'Konum erişimi';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Bluetooth erişimi';

  @override
  String get deviceAccessBluetoothAllowed => 'İzin verildi';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth kapalı';

  @override
  String get deviceAccessBluetoothBlocked => 'Sistem ayarlarında engellendi';

  @override
  String get deviceAccessBluetoothNotAllowed => 'İzin verilmiyor';

  @override
  String get deviceAccessBluetoothUnavailable => 'Bu cihazda kullanılamıyor';

  @override
  String get deviceAccessChecking => 'Erişim kontrol ediliyor…';

  @override
  String get deviceAccessLocationServicesOff => 'Konum hizmetleri kapalı';

  @override
  String get deviceAccessLocationAlways => 'Her zaman izin verilir';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Uygulama kullanılırken izin verilir';

  @override
  String get deviceAccessLocationApproximate =>
      'İzin verildi, yalnızca yaklaşık konum';

  @override
  String get deviceAccessLocationBlocked => 'Sistem ayarlarında engellendi';

  @override
  String get deviceAccessLocationNotAllowed => 'İzin verilmiyor';

  @override
  String get deviceAccessHealthUnavailable => 'Bu cihazda kullanılamıyor';

  @override
  String get deviceAccessHealthRequired => 'Health Connect gerekli';

  @override
  String get deviceAccessHealthSetUp => 'Sağlık verilerine erişim ayarlandı';

  @override
  String get deviceAccessHealthNeedsAttention =>
      'Erişime dikkat edilmesi gerekiyor';

  @override
  String get deviceAccessHealthNotAllowed => 'İzin verilmiyor';

  @override
  String get language => 'Dil';

  @override
  String get languageSystemDefault => 'Sistem varsayılanı';

  @override
  String get serverSettings => 'Sunucu';

  @override
  String get signInConnectServer => 'Oturum aç';

  @override
  String get signInConnectServerSubtitle =>
      'Şimdi çevrimdışı kaydedin ve etkinliklerinizi daha sonra senkronize edin';

  @override
  String get serverSettingsTitle => 'Sunucu ayarları';

  @override
  String connectedToServer(String server) {
    return 'Bağlanılan sunucu: $server';
  }

  @override
  String get loggedIn => 'Oturum açıldı';

  @override
  String get serverNotSecure => 'Güvenli değil (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Endurain sunucunuzun $minimumVersion veya daha yeni bir sürüme güncellenmesi gerekiyor. O zamana kadar etkinlikler bu telefonda kalır ve güncellemeden sonra yüklenir.';
  }

  @override
  String get serverSignInHintBanner =>
      'Etkinlikler bu telefona kaydedilir. Yüklemek için Endurain sunucunuzda oturum açın.';

  @override
  String get serverSignInHintDismiss => 'Gizle';

  @override
  String get notConfigured => 'Yapılandırılmadı';

  @override
  String get notLoggedIn => 'Oturum açılmadı';

  @override
  String get serverUrl => 'Sunucu URL\'si';

  @override
  String get serverProtocol => 'Protokol';

  @override
  String get serverUrlHint => 'ornek.com';

  @override
  String loginDiscoveredServer(String url) {
    return '$url adresinde oturum açılıyor';
  }

  @override
  String get warnHttpServerUrlTitle => 'Güvenli olmayan bağlantı';

  @override
  String get warnHttpServerUrlMessage =>
      'Bu sunucu URL\'si düz HTTP kullanıyor. Oturum açma bilgileriniz ve verileriniz şifrelenmeden iletilecek. Yalnızca riski anlıyor ve kabul ediyorsanız devam edin.';

  @override
  String get warnHttpServerUrlConfirm => 'Yine de devam et';

  @override
  String get tileServerUrl => 'Harita döşeme sunucusu URL\'si';

  @override
  String get mapTilesSettingsTitle => 'Harita döşemeleri';

  @override
  String get mapTilesSettingsSubtitle =>
      'Haritaları çizmek için kullanılan döşeme sunucusu';

  @override
  String get mapTilesSettingsNote =>
      'Bu sunucuya bağlıyken geçerlidir. Yeniden oturum açınca, varsa sunucunuzun döşeme ayarıyla değiştirilir.';

  @override
  String get mapTilesSettingsLoadFailed => 'Harita döşemesi ayarı yüklenemedi.';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle =>
      'Farklı döşeme sunucusu ana bilgisayarı';

  @override
  String get tileServerHostWarningMessage =>
      'Döşeme sunucusu ana bilgisayarı, Endurain sunucunuzun ana bilgisayarından farklı. Döşemeler üçüncü taraf bir sunucudan yüklenecek. Devam etmek istiyor musunuz?';

  @override
  String get savedSuccessfully => 'Ayarlar başarıyla kaydedildi';

  @override
  String get diagnostics => 'Tanılama';

  @override
  String get diagnosticsSubtitle => 'Yerel çökme bağlamı';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get privacyPolicySubtitle => 'Endurain verilerinizi nasıl işler';

  @override
  String get openLinkFailed => 'Bağlantı açılamadı';

  @override
  String get diagnosticsTitle => 'Tanılama';

  @override
  String get diagnosticsCollection => 'Toplama';

  @override
  String get diagnosticsEnable => 'Tanılama verilerini topla';

  @override
  String get diagnosticsEnableSubtitle =>
      'Son uygulama olaylarını ve hataları bu cihazda sakla';

  @override
  String get diagnosticsDisabled =>
      'Tanılama verisi toplama kapalı. Bu cihazda uygulama olaylarını ve hataları kaydetmeye başlamak için açın.';

  @override
  String get diagnosticsEmpty => 'Henüz hiç tanılama verisi yakalanmadı.';

  @override
  String get diagnosticsCopy => 'Kopyala';

  @override
  String get diagnosticsCopied => 'Tanılama kopyalandı';

  @override
  String get diagnosticsClear => 'Temizle';

  @override
  String get diagnosticsCleared => 'Tanılama temizlendi';

  @override
  String get diagnosticsSummary => 'Özet';

  @override
  String get diagnosticsLastUpdated => 'Son güncelleme';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Olaylar: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Hatalar: $count';
  }

  @override
  String get diagnosticsEvents => 'Olaylar';

  @override
  String get diagnosticsNoEvents => 'Hiç olay yakalanmadı';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Olay: $event';
  }

  @override
  String get diagnosticsErrors => 'Hatalar';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Hata: $type';
  }

  @override
  String get diagnosticsActions => 'İşlemler';

  @override
  String get diagnosticsRawReport => 'Ham rapor';

  @override
  String get healthSyncSettingsTitle => 'Sağlık senkronizasyonu';

  @override
  String get healthSyncSettingsSubtitle =>
      'Sağlık platformunuzdan antrenmanları içe aktarın';

  @override
  String get healthSyncScreenTitle => 'Sağlık senkronizasyonu';

  @override
  String get healthAccessScreenTitle => 'Sağlık verilerine erişim';

  @override
  String get healthAccessSettingsSubtitle =>
      'Kayıtları kaydedin ve antrenmanları içe aktarın';

  @override
  String get healthAccessSaveSection => 'Kaydetme';

  @override
  String get healthAccessImportSection => 'İçe aktarma';

  @override
  String get healthAccessImportSignedOut =>
      'Antrenmanları içe aktarmak için bir Endurain sunucusunda oturum açın.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS, uygulamalara Sağlık verilerini okuyup okuyamayacaklarını söylemez. İçe aktarırken antrenmanlar eksikse Sağlık uygulamasında Endurain\'in okuma erişimini kontrol edin.';

  @override
  String get healthAccessHowToChange => 'Erişim nasıl değiştirilir';

  @override
  String get healthAccessHowToChangeIos =>
      'Sağlık uygulamasını açın, profil resminize, ardından Uygulamalar ve Hizmetler\'e dokunun ve Endurain\'i seçin. Kayıtlarınızı kaydetmek için Endurain\'in neleri paylaşabileceğini ve antrenmanlarınızı içe aktarmak için neleri okuyabileceğini açın.';

  @override
  String get healthAccessAllow => 'Erişime izin ver';

  @override
  String get healthAccessWorkouts => 'Antrenmanlar';

  @override
  String get healthAccessWorkoutRoutes => 'Egzersiz rotaları';

  @override
  String get healthAccessHeartRate => 'Kalp atış hızı';

  @override
  String get healthAccessDistance => 'Mesafe';

  @override
  String get healthAccessEnergy => 'Yakılan enerji';

  @override
  String get healthAccessAllowed => 'İzin verildi';

  @override
  String get healthAccessNeedsAttention => 'Dikkat edilmesi gerekiyor';

  @override
  String get healthAccessManagedBySystem => 'Sistem ayarlarında yönetilir';

  @override
  String get healthAccessBlockedTitle =>
      'Health Connect\'te erişime izin verin';

  @override
  String get healthAccessBlockedMessage =>
      'Erişim iki kez reddedildikten sonra Health Connect sormayı bırakır. Endurain\'in antrenmanları, rotaları, mesafeyi ve nabzı kaydetmesine ve okumasına izin vermek için Health Connect\'i açın.';

  @override
  String get healthAccessOpenHealthConnect => 'Health Connect\'i aç';

  @override
  String get healthSyncAuthorize => 'İçe aktarmayı başlat';

  @override
  String get healthSyncInstallProvider => 'Health Connect\'i yükle';

  @override
  String get healthSyncInstallProviderDescription =>
      'Antrenmanları senkronize etmek için Health Connect gereklidir. Devam etmek için yükleyin.';

  @override
  String get healthSyncUnsupported =>
      'Sağlık senkronizasyonu bu cihazda kullanılamıyor.';

  @override
  String get healthSyncSelectAll => 'Tümünü seç';

  @override
  String get healthSyncClearSelection => 'Temizle';

  @override
  String healthSyncImportSelected(int count) {
    return 'Seçilenleri içe aktar ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    return '$count antrenman içe aktarıldı.';
  }

  @override
  String get healthSyncNoRouteLabel => 'GPS rotası yok';

  @override
  String get healthSyncRouteWithheldLabel => 'Rota erişimi gerekli';

  @override
  String get healthSyncEmptyState => 'Seçilen dönemde antrenman bulunamadı.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Bir antrenman eksikse Sağlık uygulamasında Endurain\'in antrenmanları okumasına izin verildiğini kontrol edin. iOS, bu erişim kapalı olduğunda Endurain\'e bildirmez.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Egzersiz rotasına erişim izni verilene kadar bazı antrenmanlar içe aktarılamaz. Health Connect → İzinler\'i açın ve Endurain için egzersiz rotalarına izin verin.';

  @override
  String get healthSyncNoRouteHintIos =>
      'GPS rotası olmayan açık hava antrenmanları haritasız yüklenir. Sağlık uygulaması bunlardan biri için bir rota gösteriyorsa Sağlık uygulamasında profilinizi açın, ardından Uygulamalar ve Hizmetler\'e gidin, Endurain\'i seçin ve Antrenman Rotaları\'nı açın.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Bazı eski antrenmanlar eksik olabilir. \"Geçmiş verilere erişim\" izni vermezseniz Health Connect yalnızca Endurain\'e ilk kez erişim verdiğiniz tarihten 30 gün öncesinden itibaren olan antrenmanları paylaşır.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Endurain yalnızca Sağlık\'taki yakın geçmişinizi okuyabildiği için eski antrenmanlar gösterilmiyor. Bunları içe aktarmak için Sağlık uygulamasını açın, profil resminize, ardından Uygulamalar ve Hizmetler\'e dokunun, Endurain\'i seçin ve tüm geçmişinizi okumasına izin verin.';

  @override
  String get healthSyncReviewAccess => 'Erişimi incele';

  @override
  String get healthSyncAutoSyncTitle => 'Otomatik içe aktar';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Yeni antrenmanlar, uygulama açıldığında ve izin veriliyorsa arka planda.';

  @override
  String get healthSyncStopImporting => 'İçe aktarmayı durdur';

  @override
  String get healthSyncStopImportingTitle =>
      'Antrenmanları içe aktarma durdurulsun mu?';

  @override
  String get healthSyncStopImportingMessage =>
      'Otomatik içe aktarma kapanır ve bu telefon bu sunucu için hangi antrenmanları içe aktardığını unutur. İçe aktarılan etkinlikler geçmişinizde kalır ve Endurain sağlık verilerine erişimini korur.';

  @override
  String get healthSyncBadgeNonImportable => 'İçe aktarılamaz';

  @override
  String get healthSaveToggleLabel => 'Kayıtları kaydet';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Bu iPhone\'da kaydettiğiniz her antrenman rotası, mesafesi ve nabzıyla birlikte Apple Sağlık\'a eklenir. Apple Watch kendi antrenmanlarını kendisi kaydeder.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Bu telefonda veya Wear OS saatinizde kaydettiğiniz her antrenman rotası, mesafesi ve nabzıyla birlikte Health Connect\'e eklenir.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain\'in antrenman kaydetme izni yok.';

  @override
  String get healthSyncViewAvailable => 'Mevcut';

  @override
  String get healthSyncViewImported => 'İçe aktarılan';

  @override
  String get healthSyncDateRange => 'Antrenman dönemi';

  @override
  String get healthSyncRange30Days => 'Son 30 gün';

  @override
  String get healthSyncRange3Months => 'Son 3 ay';

  @override
  String get healthSyncRange6Months => 'Son 6 ay';

  @override
  String get healthSyncRangeYear => 'Son yıl';

  @override
  String get healthSyncRangeAll => 'Tüm geçmiş';

  @override
  String get healthSyncRangeCustom => 'Özel dönem';

  @override
  String get healthSyncImportedEmpty =>
      'Bu bağlantı için içe aktarılmış antrenman yok.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'İçe aktarıldı: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Geri yükle';

  @override
  String get healthTab => 'Sağlık';

  @override
  String get healthGroupRecovery => 'Toparlanma';

  @override
  String get healthGroupBody => 'Vücut';

  @override
  String get healthGroupHabits => 'Günlük alışkanlıklar';

  @override
  String get healthMetricSleep => 'Uyku';

  @override
  String get healthMetricRestingHeartRate => 'Dinlenme kalp atış hızı';

  @override
  String get healthMetricOvernightHrv => 'Gece HRV';

  @override
  String get healthMetricSkinTemperature => 'Cilt sıcaklığı';

  @override
  String get healthMetricWeight => 'Kilo';

  @override
  String get healthMetricSteps => 'Adımlar';

  @override
  String get healthMetricWater => 'Su tüketimi';

  @override
  String get healthMetricFasting => 'Oruç';

  @override
  String get healthMetricBowelMovements => 'Bağırsak hareketleri';

  @override
  String get healthFromBaseline => 'Normal değerinize göre';

  @override
  String get healthNoDataToday => 'Bugün veri yok';

  @override
  String get healthNoDataYet => 'Henüz veri yok';

  @override
  String healthTarget(String value) {
    return 'Hedef: $value';
  }

  @override
  String get healthNoTarget => 'Hedef yok';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$target değerinin $percent kadarı';
  }

  @override
  String get healthBmi => 'VKİ';

  @override
  String healthBmiValue(String value) {
    return 'VKİ $value';
  }

  @override
  String get healthToday => 'Bugün';

  @override
  String get healthYesterday => 'Dün';

  @override
  String healthCountToday(String count) {
    return 'Bugün $count';
  }

  @override
  String get healthLastFast => 'Son oruç';

  @override
  String get healthNotFasting => 'Oruçta değil';

  @override
  String get healthRangeWeek => '7 gün';

  @override
  String get healthRangeMonth => '30 gün';

  @override
  String get healthRangeQuarter => '90 gün';

  @override
  String get healthRangeYear => 'Yıl';

  @override
  String get healthRangeAll => 'Tümü';

  @override
  String healthAveragePerDay(String period) {
    return 'Günlük ortalama, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Ortalama, $period';
  }

  @override
  String healthLatest(String day) {
    return 'En son, $day';
  }

  @override
  String get healthBestDay => 'En iyi gün';

  @override
  String get healthBestWeek => 'En iyi hafta';

  @override
  String get healthBestMonth => 'En iyi ay';

  @override
  String get healthLongestNight => 'En uzun gece';

  @override
  String get healthLowest => 'En düşük';

  @override
  String get healthHighest => 'En yüksek';

  @override
  String get healthDaysOnTarget => 'Hedefe ulaşılan günler';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count/$total';
  }

  @override
  String get healthWeightChange => 'Değişim';

  @override
  String get healthBodyFat => 'Vücut yağı';

  @override
  String get healthDays => 'Günler';

  @override
  String get healthNights => 'Geceler';

  @override
  String get healthEntries => 'Kayıtlar';

  @override
  String get healthFasts => 'Oruçlar';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynak daha',
      one: '$count kaynak daha',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Endurain\'de girildi';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin, $app aracılığıyla';
  }

  @override
  String get healthSourceUnnamed => 'Adsız kaynak';

  @override
  String get healthWeeklyAverages => 'Her nokta bir haftanın ortalama günüdür.';

  @override
  String get healthMonthlyAverages => 'Her nokta bir ayın ortalama günüdür.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sunucunuz son $count güne ait sağlık verilerini gösteriyor.',
      one: 'Sunucunuz son $count güne ait sağlık verilerini gösteriyor.',
    );
    return '$_temp0';
  }

  @override
  String healthChartSummary(
    String metric,
    String period,
    String average,
    String lowest,
    String highest,
  ) {
    return '$metric, $period. Ortalama $average, en düşük $lowest, en yüksek $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, son eğilim';
  }

  @override
  String get healthNoRecords => 'Bu dönemde kayıt yok';

  @override
  String get healthGuestTitle => 'Sağlık verileriniz tek bir yerde';

  @override
  String get healthGuestMessage =>
      'Uykunuzu, kilonuzu, adımlarınızı ve daha fazlasını görmek için bir Endurain sunucusunda oturum açın.';

  @override
  String get healthServerTooOldTitle => 'Sunucunuzu güncelleyin';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Sağlık verileriniz, sunucunuz güncellendikten sonra burada görünür. Sunucu Endurain $version çalıştırıyor.';
  }

  @override
  String get healthEmptyTitle => 'Henüz sağlık verisi yok';

  @override
  String get healthLoadFailedTitle => 'Sağlık verileriniz yüklenemedi';

  @override
  String get healthRefreshFailed =>
      'Yenilenemedi. Bu değerler daha önceye ait.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Uykuda, $start – $end';
  }

  @override
  String get healthAsleep => 'Uykuda';

  @override
  String healthSleepScore(String score) {
    return 'Puan: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Puan: $score, Endurain tarafından hesaplandı';
  }

  @override
  String get healthStageAwake => 'Uyanık';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Hafif';

  @override
  String get healthStageDeep => 'Derin';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kez',
      one: '$count kez',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Uyku evreleri, $start – $end';
  }

  @override
  String get healthDuringTheNight => 'Gece boyunca';

  @override
  String get healthHeartRate => 'Kalp atış hızı';

  @override
  String get healthBloodOxygen => 'Kan oksijeni';

  @override
  String get healthBreathing => 'Solunum';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low – $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'En düşük: $value';
  }

  @override
  String get healthHrvBalanced => 'Dengeli';

  @override
  String get healthHrvUnbalanced => 'Dengesiz';

  @override
  String get healthHrvLow => 'Düşük';

  @override
  String get healthHrvPoor => 'Zayıf';

  @override
  String get healthFastInProgress => 'Oruç devam ediyor';

  @override
  String healthFastStarted(String time) {
    return 'Başlangıç: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Hedefe ulaşma zamanı: $time';
  }

  @override
  String get healthFastTargetReached => 'Hedefe ulaşıldı';

  @override
  String get healthFastTotal => 'Toplam oruç';

  @override
  String get healthFastStreak => 'Mevcut seri';

  @override
  String get healthFastLongestStreak => 'En uzun seri';

  @override
  String get healthFastAverage => 'Ortalama süre';

  @override
  String get healthFastTime => 'Toplam süre';

  @override
  String get healthFastCompletion => 'Tamamlama oranı';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '$count gün',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Günde tek öğün';

  @override
  String get healthFastCustom => 'Özel';

  @override
  String get healthFastStatusInProgress => 'Devam ediyor';

  @override
  String get healthFastStatusCompleted => 'Tamamlandı';

  @override
  String get healthFastStatusBroken => 'Bozuldu';

  @override
  String get healthFastStatusCancelled => 'İptal edildi';

  @override
  String get healthFastsEmpty => 'Henüz oruç yok';

  @override
  String healthBristolType(String type) {
    return 'Bristol tip $type';
  }

  @override
  String get healthStoolBrown => 'Kahverengi';

  @override
  String get healthStoolDarkBrown => 'Koyu kahverengi';

  @override
  String get healthStoolLightBrown => 'Açık kahverengi';

  @override
  String get healthStoolYellow => 'Sarı';

  @override
  String get healthStoolGreen => 'Yeşil';

  @override
  String get healthStoolBlack => 'Siyah';

  @override
  String get healthStoolRed => 'Kırmızı';

  @override
  String get healthStoolWhite => 'Beyaz';

  @override
  String healthWaterOwnNow(String value) {
    return 'Şu ana kadar $value';
  }

  @override
  String get healthAddComposition => 'Vücut kompozisyonu ekle';

  @override
  String get healthAddStages => 'Uyku evreleri ekle';

  @override
  String get healthEnterTotal => 'Toplam gir';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Bu, gelecekte bir zaman.';

  @override
  String get healthWaterTotal => 'Günlük toplam';

  @override
  String get healthFastLength => 'Süre';

  @override
  String get healthOrderUnsavedTitle => 'Yeni sıra atılsın mı?';

  @override
  String get healthOrderUnsavedMessage => 'Henüz kaydetmediniz.';

  @override
  String get healthLogTitle => 'Ne kaydetmek istiyorsunuz?';

  @override
  String get healthLogEntry => 'Kayıt ekle';

  @override
  String healthLogMetric(String metric) {
    return 'Kayıt ekle: $metric';
  }

  @override
  String get healthEditEntry => 'Kaydı düzenle';

  @override
  String get healthDeleteEntry => 'Kaydı sil';

  @override
  String get healthDeleteTitle => 'Bu kayıt silinsin mi?';

  @override
  String get healthDeleteMessage =>
      'Sunucunuzdan silinecek. Bu işlem geri alınamaz.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Sunucunuzdan silinecek, $source kaynağından silinmeyecek. Bu işlem geri alınamaz.';
  }

  @override
  String get healthDelete => 'Sil';

  @override
  String get healthDay => 'Gün';

  @override
  String get healthWokeUpOn => 'Uyanılan gün';

  @override
  String get healthEmptyMessage =>
      'İlk kaydınızı ekleyin veya telefonunuzda zaten olanları içe aktarın.';

  @override
  String healthSaveValue(String value) {
    return '$value kaydet';
  }

  @override
  String get healthFieldRequired => 'Bir değer girin.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return '$lowest ile $highest arasında bir değer girin.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Kendi kaydınız olarak kaydedilecek. Kaynak sıranızda $source kaynağını ilk sıraya koymadığınız sürece Endurain, $source verisi yerine bunu kullanır.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return 'Şu ana kadar $value, kaynak: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Vücut suyu';

  @override
  String get healthMuscleMass => 'Kas kütlesi';

  @override
  String get healthBoneMass => 'Kemik kütlesi';

  @override
  String get healthFellAsleep => 'Uykuya dalış';

  @override
  String get healthWokeUp => 'Uyanış';

  @override
  String get healthTimeAsleep => 'Uyku süresi';

  @override
  String get healthHours => 'Saat';

  @override
  String get healthMinutes => 'Dakika';

  @override
  String get healthSleepTooLong => 'Bu, gecenin süresinden uzun.';

  @override
  String get healthStagesTooLong =>
      'Derin, hafif ve REM uykusunun toplamı uyku süresini aşıyor.';

  @override
  String get healthNotSet => 'Ayarlanmadı';

  @override
  String get healthDateTime => 'Tarih ve saat';

  @override
  String get healthStoolType => 'Bristol dışkı türü';

  @override
  String get healthBristol1 => '1. Ayrı ayrı sert topaklar';

  @override
  String get healthBristol2 => '2. Topaklı sosis şeklinde';

  @override
  String get healthBristol3 => '3. Çatlaklı sosis şeklinde';

  @override
  String get healthBristol4 => '4. Pürüzsüz, yumuşak sosis şeklinde';

  @override
  String get healthBristol5 => '5. Kenarları belirgin yumuşak parçalar';

  @override
  String get healthBristol6 => '6. Lapa kıvamında, kenarları düzensiz';

  @override
  String get healthBristol7 => '7. Sıvı';

  @override
  String get healthStoolColor => 'Renk';

  @override
  String get healthNotes => 'Notlar';

  @override
  String get healthStartFast => 'Oruca başla';

  @override
  String get healthEditFast => 'Orucu düzenle';

  @override
  String get healthFastType => 'Oruç türü';

  @override
  String get healthFastStart => 'Başlangıç';

  @override
  String get healthFastEnd => 'Bitiş';

  @override
  String get healthFastResult => 'Sonuç';

  @override
  String get healthFastEndBeforeStart => 'Bitiş, başlangıçtan sonra olmalıdır.';

  @override
  String get healthCompleteFast => 'Orucu tamamla';

  @override
  String get healthBreakFast => 'Erken bitir';

  @override
  String get healthBreakFastTitle => 'Bu oruç erken bitirilsin mi?';

  @override
  String get healthBreakFastMessage =>
      'Oruç şimdi sona erer ve bozuldu olarak kaydedilir.';

  @override
  String get healthCancelFast => 'Orucu iptal et';

  @override
  String get healthCancelFastTitle => 'Bu oruç iptal edilsin mi?';

  @override
  String get healthCancelFastMessage =>
      'Oruç şimdi sona erer ve iptal edildi olarak kaydedilir.';

  @override
  String get healthKeepFasting => 'Oruca devam et';

  @override
  String get healthSetTarget => 'Hedef belirle';

  @override
  String healthTargetTitle(String metric) {
    return 'Hedef: $metric';
  }

  @override
  String get healthTargetPerDay => 'Günlük';

  @override
  String get healthTargetHint => 'Hedef istemiyorsanız boş bırakın.';

  @override
  String get healthUsed => 'Kullanılan';

  @override
  String get healthDaySourcesNote =>
      'Endurain, sıralamanızda değeri olan ilk kaynağı kullanır.';

  @override
  String get healthChangeOrder => 'Kaynak sırasını değiştir';

  @override
  String get healthSources => 'Kaynaklar';

  @override
  String get healthSourcesSubtitle =>
      'Verilerinizin nereden geldiği ve önce neyin kullanıldığı';

  @override
  String get healthSourcesOrderNote =>
      'Bir günde birden fazla değer olduğunda, bu listede değeri olan ilk kaynak kullanılır. Bu, geçmiş günler için de geçerlidir.';

  @override
  String get healthSaveOrder => 'Sırayı kaydet';

  @override
  String get healthOrderSaved => 'Sıra kaydedildi.';

  @override
  String get healthYourSources => 'Kaynaklarınız';

  @override
  String healthSourceSince(String date) {
    return '$date tarihinden beri';
  }

  @override
  String get healthRenameSource => 'Kaynağı yeniden adlandır';

  @override
  String get healthSourceName => 'Ad';

  @override
  String get healthSourceNameHint =>
      'Uygulamanın kendi adını kullanmak için boş bırakın.';

  @override
  String get sensorsTitle => 'Sensörler';

  @override
  String get sensorsSettingsSubtitle =>
      'Nabız monitörleri ve diğer harici sensörler';

  @override
  String get sensorsHeartRateSection => 'Nabız';

  @override
  String get sensorsHeartRateHelp =>
      'Nabzınızı canlı görmek için bir Bluetooth nabız monitörü eşleştirin.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth kapalı. Bir sensör bağlamak için açın.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Bir sensör bağlamak için Bluetooth erişimine izin verin.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Bu cihaz Bluetooth Low Energy\'yi desteklemiyor.';

  @override
  String get sensorsScan => 'Sensör ara';

  @override
  String get sensorsScanning => 'Aranıyor…';

  @override
  String get sensorsStopScan => 'Durdur';

  @override
  String get sensorsNoDevices => 'Henüz nabız sensörü bulunamadı.';

  @override
  String get sensorsAvailableSection => 'Kullanılabilir sensörler';

  @override
  String get sensorsSavedSection => 'Kayıtlı sensör';

  @override
  String get sensorsConnect => 'Bağlan';

  @override
  String get sensorsConnecting => 'Bağlanıyor…';

  @override
  String get sensorsConnected => 'Bağlandı';

  @override
  String get sensorsDisconnect => 'Bağlantıyı kes';

  @override
  String get sensorsForget => 'Unut';

  @override
  String get sensorsConnectionFailed => 'Bağlanılamadı. Tekrar deneyin.';

  @override
  String get sensorsPermissionRequired =>
      'Sensörleri bulmak için Bluetooth izni gerekli.';

  @override
  String get sensorsUnknownDevice => 'Bilinmeyen sensör';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Güç';

  @override
  String get sensorsPowerHelp =>
      'Gücünüzü canlı görmek için bir Bluetooth güç ölçer eşleştirin.';

  @override
  String get sensorsNoPowerDevices => 'Henüz güç ölçer bulunamadı.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadans';

  @override
  String get sensorsCadenceHelp =>
      'Kadansınızı canlı görmek için bir Bluetooth kadans sensörü eşleştirin.';

  @override
  String get sensorsNoCadenceDevices => 'Henüz kadans sensörü bulunamadı.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Uzaktan çökme raporlama';

  @override
  String get diagnosticsRemoteEnable => 'Çökme raporları gönder';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Çökme ve hata raporlarını bir tanılama sunucusuna gönderin. Bu, yerel tanılamadan bağımsızdır; ikisini de, birini ya da hiçbirini etkinleştirebilirsiniz.';

  @override
  String get diagnosticsRemoteActive => 'Çökme raporları gönderiliyor';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Uzaktan çökme raporlama bu sürümde kullanılamıyor.';

  @override
  String unitMeter(String value) {
    return '$value m';
  }

  @override
  String unitKilometer(String value) {
    return '$value km';
  }

  @override
  String unitFoot(String value) {
    return '$value ft';
  }

  @override
  String unitMile(String value) {
    return '$value mi';
  }

  @override
  String unitKilometersPerHour(String value) {
    return '$value km/h';
  }

  @override
  String unitMilesPerHour(String value) {
    return '$value mph';
  }

  @override
  String unitMinutesPerKilometer(String value) {
    return '$value min/km';
  }

  @override
  String unitMinutesPerMile(String value) {
    return '$value min/mi';
  }

  @override
  String unitBpm(String value) {
    return '$value bpm';
  }

  @override
  String unitWatt(String value) {
    return '$value W';
  }

  @override
  String unitRpm(String value) {
    return '$value rpm';
  }

  @override
  String unitKilogram(String value) {
    return '$value kg';
  }

  @override
  String unitPound(String value) {
    return '$value lb';
  }

  @override
  String unitMilliliter(String value) {
    return '$value ml';
  }

  @override
  String unitFluidOunce(String value) {
    return '$value fl oz';
  }

  @override
  String unitMilliseconds(String value) {
    return '$value ms';
  }

  @override
  String unitDegreeCelsius(String value) {
    return '$value °C';
  }

  @override
  String unitDegreeFahrenheit(String value) {
    return '$value °F';
  }

  @override
  String unitPerMinute(String value) {
    return '$value/min';
  }

  @override
  String durationHoursMinutes(String hours, String minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String durationHours(String hours) {
    return '$hours sa';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes dk';
  }

  @override
  String get unitsTitle => 'Birimler';

  @override
  String get unitsSubtitle => 'Mesafe, hız, yükseklik ve ağırlık birimleri';

  @override
  String get unitsSystemDefault => 'Cihaz bölgesini takip et';

  @override
  String get unitsMetric => 'Metrik (km, kg)';

  @override
  String get unitsImperial => 'İngiliz (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Sunucu güvenli olmayan bir bağlantıya yönlendirmeye çalıştı. Kimlik bilgilerinizi korumak için istek engellendi.';

  @override
  String get errorTooManyRedirects =>
      'Sunucu çok fazla kez yönlendirme yaptı. Sunucu adresini kontrol edin.';

  @override
  String get audioAnnouncementsTitle => 'Sesli Duyurular';

  @override
  String get audioAnnouncementsSubtitle =>
      'Mesafe, süre, tempo veya hız hakkında sesli güncellemeler';

  @override
  String get audioAnnouncementsMasterSwitch => 'Etkinlik ilerlemesini duyur';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Kayıt sırasında mesafenizi, sürenizi, temponuzu veya hızınızı sesli olarak söyler';

  @override
  String get audioAnnouncementsDuckSwitch => 'Konuşurken diğer sesi kıs';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Her duyuru sırasında diğer ses seviyesini geçici olarak azaltır';

  @override
  String get audioAnnouncementsActivitiesHeader => 'Bu etkinliklerde duyur';

  @override
  String get audioAnnouncementsByDistance => 'Mesafe';

  @override
  String get audioAnnouncementsByTime => 'Süre';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Her $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Her $minutes dk';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Aralığı azalt';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Aralığı artır';

  @override
  String get audioAnnouncementsPreview => 'Örneği dinle';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Duyuru önizlemesi bu cihazda kullanılamıyor';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Değişiklikler bir sonraki kaydınızda geçerli olur.';

  @override
  String get recordingViewStats => 'İstatistikler';

  @override
  String get activitySplitCurrent => 'Mevcut bölüm';

  @override
  String get activitySplitLast => 'Son bölüm';

  @override
  String get activityLap => 'Tur';

  @override
  String activityLapNumber(int number) {
    return 'Tur $number';
  }

  @override
  String get activityLapLast => 'Son tur';

  @override
  String activityLapProgress(String duration, String distance) {
    return '$duration · $distance';
  }

  @override
  String activityLapSummary(
    String duration,
    String distance,
    String paceOrSpeed,
  ) {
    return '$duration · $distance · $paceOrSpeed';
  }

  @override
  String get activityLapsHeading => 'Turlar';

  @override
  String get recordingScreenSettingsTitle => 'Kayıt ekranı';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Kayıt başladığında neyin gösterileceği';

  @override
  String get recordingScreenSettingsDescription =>
      'Yeni bir kaydın hangi görünümle başlayacağını seçin. İstediğiniz zaman istatistikler ile harita arasında geçiş yapabilirsiniz; geçiş yapmak bu ayarı değiştirmez.';

  @override
  String get splitSettingsTitle => 'Bölümler';

  @override
  String get splitSettingsSubtitle => 'Her etkinlik için bölüm uzunluğu';

  @override
  String get splitSettingsDescription =>
      'Bölümler kayıt sırasında gösterilir, duyurular ise her bölümün sonunda sesli okunur.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Favori etkinlikler';

  @override
  String get favoriteActivitiesSettingsSubtitle => 'İlk gösterilen etkinlikler';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Bu dört etkinlik, bir etkinlik seçerken uygulamada ve saatinizde ilk gösterilir. Diğerleri Diğer etkinlikler altındadır.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Favori $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Duyurular her bölümün sonunda okunur. Bölüm uzunluğunu Bölümler\'den ayarlayın.';

  @override
  String get recordingViewMap => 'Harita';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Mesafe $distance. Süre $duration. Tur: $lapMetric. Genel: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Tempo yok';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return 'kilometre başına $value';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return 'mil başına $value';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Tur $lap. Süre $duration. Mesafe $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Sağlık verilerinizi içe aktarmak için yeniden oturum açın.';

  @override
  String get errorHealthDataImportFailed =>
      'Sağlık verileriniz içe aktarılamadı. Lütfen yeniden deneyin.';

  @override
  String get errorHealthDataRefused => 'Sunucu bu değeri kabul etmedi.';

  @override
  String get errorHealthDataSourceLimit =>
      'Hesabınızda zaten sunucunun kabul ettiği en fazla sayıda uygulamadan sağlık verisi var. Yeni bir uygulamanın verileri içe aktarılamaz.';

  @override
  String get healthDataTitle => 'Günlük sağlık verileri';

  @override
  String get healthDataSettingsSubtitle =>
      'Adım, uyku, kilo ve su verilerini içe aktarın';

  @override
  String healthDataSetupIntro(String store) {
    return 'Endurain\'in $store kaynağından neleri okuyup sunucunuza gönderebileceğini seçin. Siz içe aktarmayı başlatana veya otomatik içe aktarmayı açana kadar hiçbir şey gönderilmez.';
  }

  @override
  String get healthDataTotalPerDay => 'Günlük toplam';

  @override
  String get healthDataSleepAndRecovery => 'Uyku ve toparlanma';

  @override
  String get healthDataSleepDescription =>
      'Gece boyunca uyku evreleri, kalp atış hızı, dinlenme kalp atış hızı, HRV, kan oksijeni, solunum ve cilt sıcaklığı';

  @override
  String get healthDataWeightDescription => 'Ölçüldüyse vücut yağıyla birlikte';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Ölçüldüyse vücut yağı ve vücut suyuyla birlikte';

  @override
  String get healthDataHowFarBack => 'Ne kadar geriye gidilsin';

  @override
  String get healthDataRange90Days => 'Son 90 gün';

  @override
  String healthDataSentTo(String server, String store) {
    return '$server sunucusuna gönderilir. Endurain burada $store verilerinizi asla değiştirmez.';
  }

  @override
  String get healthDataContinue => 'Devam';

  @override
  String get healthDataAutoSubtitle =>
      'Uygulama açıldığında ve izin veriliyorsa arka planda';

  @override
  String get healthDataWhatToImport => 'İçe aktarılacaklar';

  @override
  String get healthDataNothingSelected => 'Hiçbir şey seçilmedi';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adım verisi olan gün',
      one: 'Adım verisi olan gün',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uyku gecesi',
      one: 'Uyku gecesi',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kilo ölçümü',
      one: 'Kilo ölçümü',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Su verisi olan gün',
      one: 'Su verisi olan gün',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Henüz içe aktarılmayanlar';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted adım',
      one: '$formatted adım',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration uyku';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume su';
  }

  @override
  String get healthDataImport => 'İçe aktar';

  @override
  String healthDataImportFrom(String store) {
    return '$store kaynağından içe aktar';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günü içe aktar',
      one: '$count günü içe aktar',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'İçe aktarılıyor: $done/$total gün';
  }

  @override
  String get healthDataStop => 'Durdur';

  @override
  String get healthDataStopping => 'Durduruluyor…';

  @override
  String get healthDataUpToDate => 'Güncel';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Son içe aktarma: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Son içe aktarma tamamlanmadı';

  @override
  String get healthDataNoneFound => 'Bu günlerde sağlık verisi bulunamadı.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Endurain\'in erişimi kapalı olabilir. iOS, erişim kapalı olduğunda bunu uygulamalara bildirmez.';

  @override
  String get healthDataHowToChangeIos =>
      'Sağlık uygulamasını açın, profil resminize, ardından Uygulamalar ve Hizmetler\'e dokunun ve Endurain\'i seçin. İçe aktarmak istediğiniz verileri açın.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Health Connect\'te izin verilmedi: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect daha eski günleri yalnızca \"Geçmiş verilere erişim\" izni verirseniz paylaşır.';

  @override
  String get healthDataHistoryLimitIos =>
      'Endurain yalnızca Sağlık\'taki yakın geçmişinizi okuyabildiği için eski günler gösterilmiyor. Bunları içe aktarmak için Sağlık uygulamasını açın, profil resminize, ardından Uygulamalar ve Hizmetler\'e dokunun, Endurain\'i seçin ve tüm geçmişinizi okumasına izin verin.';

  @override
  String healthDataServerLimit(String date) {
    return 'Sunucunuz $date tarihinden itibaren olan sağlık verilerini kabul ediyor.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return '$date tarihinden itibaren olan günler. İçe aktarma tüm dönemi kapsar.';
  }

  @override
  String get healthDataImportedEmpty => 'Henüz hiçbir şey içe aktarılmadı.';

  @override
  String get healthDataInstallDescription =>
      'Sağlık verilerini içe aktarmak için Health Connect gereklidir. Devam etmek için yükleyin veya güncelleyin.';

  @override
  String get healthDataSignInTitle => 'İçe aktarmak için yeniden oturum açın';

  @override
  String get healthDataSignInMessage =>
      'Sunucunuzun bu verileri hangi uygulamanın gönderdiğini bilmesi gerekiyor. Oturumu, Endurain bunu bildirmeye başlamadan önce açmıştınız.';

  @override
  String get healthDataSignInKeepsData =>
      'Kayıtlarınız ve ayarlarınız bu telefonda kalır.';

  @override
  String get healthDataSignInButton => 'Yeniden oturum aç';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Cilt sıcaklığı değişimi';
}
