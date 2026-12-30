// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get error => 'Σφάλμα';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Άκυρο';

  @override
  String get save => 'Αποθήκευση';

  @override
  String get back => 'Πίσω';

  @override
  String get requiredField => 'Αυτό το πεδίο είναι υποχρεωτικό';

  @override
  String get invalidUrl => 'Εισαγάγετε έγκυρο URL';

  @override
  String get errorActivityUploadFailed =>
      'Δεν ήταν δυνατή η μεταφόρτωση της δραστηριότητας';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Δεν ήταν δυνατή η μεταφόρτωση της δραστηριότητας: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Η μορφή του αρχείου δεν υποστηρίζεται';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Το αρχείο είναι κατεστραμμένο ή δεν ήταν δυνατή η ανάγνωσή του';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Δεν βρέθηκαν δραστηριότητες στο αρχείο';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Παρουσιάστηκε σφάλμα κατά την εισαγωγή της δραστηριότητας. Δοκιμάστε ξανά.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Ο πάροχος δραστηριοτήτων δεν είναι διαθέσιμος αυτή τη στιγμή. Δοκιμάστε ξανά αργότερα.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Η μεταφόρτωση δραστηριοτήτων δεν έχει ρυθμιστεί ακόμη';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Δεν ήταν δυνατή η διαγραφή του προσωρινού αρχείου δραστηριότητας';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Δεν ήταν δυνατή η προετοιμασία του αρχείου μεταφόρτωσης της δραστηριότητας';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Δεν ήταν δυνατή η εύρεση αυτής της τοπικής δραστηριότητας';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Δεν ήταν δυνατή η διαγραφή της τοπικής δραστηριότητας';

  @override
  String get errorLocalDataDeleteFailed =>
      'Έγινε αποσύνδεση, αλλά ορισμένα τοπικά δεδομένα δεν ήταν δυνατό να διαγραφούν';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Ολοκληρώστε ή απορρίψτε την τρέχουσα καταγραφή πριν διαγράψετε τα τοπικά δεδομένα';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Αυτά τα δεδομένα αποθηκεύτηκαν από νεότερη έκδοση του Endurain. Ενημερώστε την εφαρμογή για να τα ανοίξετε.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Αυτός ο λογαριασμός διαγράφεται ήδη';

  @override
  String get errorAccountDeletionFailed =>
      'Δεν ήταν δυνατή η διαγραφή του λογαριασμού. Δοκιμάστε ξανά';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Είστε ο μοναδικός διαχειριστής αυτού του διακομιστή. Ορίστε άλλον χρήστη ως διαχειριστή πριν διαγράψετε τον λογαριασμό σας';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Δεν ήταν δυνατή η φόρτωση των στοιχείων του λογαριασμού σας. Δοκιμάστε ξανά';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Ο κωδικός πρόσβασης ή ο κωδικός είναι λανθασμένος';

  @override
  String get errorActivityLocalGpxMissing =>
      'Το τοπικό αρχείο δραστηριότητας δεν είναι διαθέσιμο';

  @override
  String get errorActivityLocalLoadFailed =>
      'Δεν ήταν δυνατή η φόρτωση των τοπικών δραστηριοτήτων';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Δεν ήταν δυνατή η αποθήκευση αυτής της δραστηριότητας';

  @override
  String get errorActivityLocalSaveFailed =>
      'Δεν ήταν δυνατή η τοπική αποθήκευση της δραστηριότητας';

  @override
  String get errorFetchProvidersFailed =>
      'Δεν ήταν δυνατή η φόρτωση των παρόχων σύνδεσης';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Δεν ήταν δυνατή η φόρτωση των παρόχων σύνδεσης: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Δεν ήταν δυνατή η φόρτωση των ρυθμίσεων διακομιστή';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Δεν ήταν δυνατή η φόρτωση των ρυθμίσεων διακομιστή: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Δεν ήταν δυνατή η μετατροπή της προπόνησης σε αρχείο δραστηριότητας';

  @override
  String get errorHealthImportFailed =>
      'Δεν ήταν δυνατή η εισαγωγή της προπόνησης';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Δεν ήταν δυνατή η εισαγωγή της προπόνησης: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Απορρίφθηκε η πρόσβαση στα δεδομένα υγείας';

  @override
  String get errorHealthUnavailable =>
      'Τα δεδομένα υγείας δεν είναι διαθέσιμα σε αυτή τη συσκευή';

  @override
  String get errorHealthReadFailed =>
      'Δεν ήταν δυνατή η ανάγνωση των δεδομένων υγείας';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Δεν ήταν δυνατή η φόρτωση των δεδομένων υγείας σας. Δοκιμάστε ξανά.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Δεν ήταν δυνατή η αποθήκευση της αλλαγής σας. Δοκιμάστε ξανά.';

  @override
  String get errorHealthEntryChanged =>
      'Στο μεταξύ έγινε αλλαγή από αλλού. Ελέγξτε το και αποθηκεύστε ξανά.';

  @override
  String get errorHealthEntryExists =>
      'Έχετε ήδη δική σας καταχώριση για αυτήν την ημέρα. Αποθηκεύστε ξανά για να την αλλάξετε.';

  @override
  String get errorHealthEntryInvalid =>
      'Ο διακομιστής δεν δέχτηκε αυτές τις τιμές. Ελέγξτε τις και δοκιμάστε ξανά.';

  @override
  String get errorHealthFastOverlaps =>
      'Αυτή η νηστεία επικαλύπτεται με άλλη ή μια άλλη νηστεία είναι ακόμη σε εξέλιξη.';

  @override
  String get errorHealthSaveFailed =>
      'Δεν ήταν δυνατή η αποθήκευση της προπόνησης στα δεδομένα υγείας';

  @override
  String get errorLoginError => 'Δεν ήταν δυνατή η σύνδεση';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Δεν ήταν δυνατή η σύνδεση: $details';
  }

  @override
  String get errorLoginFailed => 'Η σύνδεση απέτυχε';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Η σύνδεση απέτυχε: $details';
  }

  @override
  String get errorMfaVerificationError =>
      'Δεν ήταν δυνατή η επαλήθευση του κωδικού MFA';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Δεν ήταν δυνατή η επαλήθευση του κωδικού MFA: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Η επαλήθευση MFA απέτυχε';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Η επαλήθευση MFA απέτυχε: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Δεν ελήφθη αναγνωριστικό συνεδρίας από τον διακομιστή';

  @override
  String get errorMfaSessionMissing =>
      'Η συνεδρία σύνδεσής σας χάθηκε. Συνδεθείτε ξανά.';

  @override
  String get errorSsoCallbackFailed =>
      'Η ενιαία σύνδεση (SSO) δεν ολοκληρώθηκε. Δοκιμάστε ξανά.';

  @override
  String get errorNotAuthenticated => 'Δεν έχετε συνδεθεί';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Ο επαληθευτής σύνδεσης δεν βρέθηκε. Ξεκινήστε ξανά τη σύνδεση.';

  @override
  String get errorServerUrlNotConfigured =>
      'Το URL του διακομιστή δεν έχει ρυθμιστεί';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Αυτός ο διακομιστής απαιτεί ασφαλή σύνδεση (HTTPS)';

  @override
  String get errorSessionExpired => 'Η συνεδρία σας έληξε. Συνδεθείτε ξανά.';

  @override
  String get errorSsoTokenExchangeError =>
      'Δεν ήταν δυνατή η ολοκλήρωση της σύνδεσης SSO';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Δεν ήταν δυνατή η ολοκλήρωση της σύνδεσης SSO: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Η ανταλλαγή διακριτικών απέτυχε';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Η ανταλλαγή διακριτικών απέτυχε: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Το αίτημα έληξε. Ελέγξτε τη σύνδεσή σας και δοκιμάστε ξανά.';

  @override
  String get errorNetworkUnavailable =>
      'Δεν ήταν δυνατή η σύνδεση με τον διακομιστή. Ελέγξτε τη σύνδεσή σας και τη διεύθυνση του διακομιστή';

  @override
  String get errorSecureConnectionFailed =>
      'Δεν ήταν δυνατή η ασφαλής σύνδεση με τον διακομιστή. Ελέγξτε ότι το πιστοποιητικό του είναι έγκυρο και αξιόπιστο για αυτή τη συσκευή και ότι η ημερομηνία και η ώρα της συσκευής είναι σωστές.';

  @override
  String get errorServerUpgradeInProgress =>
      'Ο διακομιστής αναβαθμίζεται. Δοκιμάστε ξανά αργότερα.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Αυτός ο διακομιστής εκτελεί παλαιότερη έκδοση του Endurain. Η εφαρμογή χρειάζεται Endurain $minimumVersion ή νεότερη.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Δεν είναι δυνατή η διαγραφή από τον ασφαλή χώρο αποθήκευσης. Ο χώρος αποθήκευσης της συσκευής ενδέχεται να μην είναι διαθέσιμος.';

  @override
  String get errorSecureStorageReadFailed =>
      'Δεν είναι δυνατή η ανάγνωση από τον ασφαλή χώρο αποθήκευσης. Ο χώρος αποθήκευσης της συσκευής ενδέχεται να μην είναι διαθέσιμος.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Δεν είναι δυνατή η εγγραφή στον ασφαλή χώρο αποθήκευσης. Ο χώρος αποθήκευσης της συσκευής ενδέχεται να μην είναι διαθέσιμος.';

  @override
  String get errorSettingSaveFailed =>
      'Δεν ήταν δυνατή η αποθήκευση αυτής της ρύθμισης';

  @override
  String get errorUnexpectedResponseFormat =>
      'Ο διακομιστής επέστρεψε μια μη αναμενόμενη απόκριση';

  @override
  String get errorUnsupportedHttpMethod => 'Μη υποστηριζόμενη μέθοδος HTTP';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Μη υποστηριζόμενη μέθοδος HTTP: $details';
  }

  @override
  String get errorSignUpFailed =>
      'Δεν ήταν δυνατή η δημιουργία του λογαριασμού';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Δεν ήταν δυνατή η δημιουργία του λογαριασμού: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Δεν ήταν δυνατή η επανάληψη αποστολής του email επαλήθευσης. Δοκιμάστε ξανά αργότερα.';

  @override
  String get errorSignUpUsernameTaken =>
      'Αυτό το όνομα χρήστη χρησιμοποιείται ήδη';

  @override
  String get errorSignUpDisabled =>
      'Αυτός ο διακομιστής δεν δέχεται νέους λογαριασμούς';

  @override
  String get errorSignUpStepUnsupported =>
      'Ο διακομιστής απάντησε στην εγγραφή με ένα βήμα που αυτή η έκδοση της εφαρμογής δεν υποστηρίζει. Ενημερώστε την εφαρμογή και δοκιμάστε ξανά.';

  @override
  String get errorLoginInvalidCredentials =>
      'Λάθος όνομα χρήστη ή κωδικός πρόσβασης. Αν εγγραφήκατε πρόσφατα, ο λογαριασμός σας ίσως περιμένει ακόμη επαλήθευση του email ή έγκριση από διαχειριστή.';

  @override
  String get loginTitle => 'Σύνδεση';

  @override
  String get login => 'Σύνδεση';

  @override
  String get logout => 'Αποσύνδεση';

  @override
  String get logoutConfirmTitle => 'Αποσύνδεση';

  @override
  String get logoutConfirmMessage =>
      'Είστε βέβαιοι ότι θέλετε να αποσυνδεθείτε;';

  @override
  String get legacyDataTitle =>
      'Δραστηριότητες από πριν από την ενημέρωση του διακομιστή';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Αυτή η συσκευή έχει δραστηριότητες αποθηκευμένες για έναν λογαριασμό σε αυτόν τον διακομιστή από πριν από την ενημέρωσή του. Είναι δικές σας, $username; Αν ναι, όσες εκκρεμούν ακόμη θα μεταφορτωθούν στον λογαριασμό σας.';
  }

  @override
  String get legacyDataMessage =>
      'Αυτή η συσκευή έχει δραστηριότητες αποθηκευμένες για έναν λογαριασμό σε αυτόν τον διακομιστή από πριν από την ενημέρωσή του. Ανήκουν στον λογαριασμό με τον οποίο μόλις συνδεθήκατε; Αν ναι, όσες εκκρεμούν ακόμη θα μεταφορτωθούν σε αυτόν.';

  @override
  String get legacyDataConfirm => 'Είναι δικές μου';

  @override
  String get legacyDataDecline => 'Δεν είναι δικές μου';

  @override
  String get errorActivityUploadLimit =>
      'Ο διακομιστής έχει πάρα πολλές μεταφορτώσεις σας σε εξέλιξη. Η εφαρμογή θα προσπαθήσει ξανά αργότερα.';

  @override
  String get errorPasswordChangeFailed =>
      'Δεν ήταν δυνατή η αλλαγή του κωδικού πρόσβασης';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Δεν ήταν δυνατή η αλλαγή του κωδικού πρόσβασης: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Ο διακομιστής ζήτησε ένα βήμα σύνδεσης που δεν υποστηρίζει αυτή η έκδοση της εφαρμογής. Ενημερώστε την εφαρμογή και δοκιμάστε ξανά.';

  @override
  String get errorSsoEmailMissing =>
      'Ο πάροχος ταυτότητας δεν κοινοποίησε διεύθυνση email, η οποία χρειάζεται για τη δημιουργία του λογαριασμού σας.';

  @override
  String get errorSsoEmailUnverified =>
      'Ο πάροχος ταυτότητας δεν έχει επαληθεύσει τη διεύθυνση email σας. Επαληθεύστε την εκεί και δοκιμάστε ξανά.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Κανένας λογαριασμός δεν αντιστοιχεί σε αυτή τη σύνδεση και ο διακομιστής δεν δημιουργεί λογαριασμούς αυτόματα. Ρωτήστε τον διαχειριστή σας.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Ένας λογαριασμός χρησιμοποιεί ήδη αυτή τη διεύθυνση email, αλλά αυτός ο πάροχος δεν μπορεί να συνδεθεί σε αυτόν. Συνδεθείτε με άλλον τρόπο ή ρωτήστε τον διαχειριστή σας.';

  @override
  String get errorSsoApprovalPending =>
      'Ο λογαριασμός σας περιμένει έγκριση από διαχειριστή.';

  @override
  String get errorSsoAccountDisabled =>
      'Αυτός ο λογαριασμός είναι απενεργοποιημένος. Επικοινωνήστε με τον διαχειριστή σας.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Αυτός ο διακομιστής δεν επιτρέπει ενιαία σύνδεση από αυτή την εφαρμογή. Ζητήστε από τον διαχειριστή σας να προσθέσει το com.endurain.endurain:/auth/sso/callback στο ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Ο διαχειριστής σας απαιτεί επαλήθευση δύο βημάτων. Ρυθμίστε την στην εφαρμογή ιστού του Endurain και δοκιμάστε ξανά.';

  @override
  String get errorActivityFileTooLarge =>
      'Το αρχείο δραστηριότητας είναι πολύ μεγάλο για αυτόν τον διακομιστή';

  @override
  String get errorActivityUnsupportedFileType =>
      'Αυτός ο διακομιστής δεν δέχεται αυτό το είδος αρχείου δραστηριότητας';

  @override
  String get errorTooManyRequests =>
      'Πάρα πολλές προσπάθειες. Περιμένετε λίγο και δοκιμάστε ξανά.';

  @override
  String get passwordChangeTitle => 'Επιλέξτε νέο κωδικό πρόσβασης';

  @override
  String get passwordChangeMessage =>
      'Ένας διαχειριστής όρισε τον κωδικό πρόσβασής σας. Επιλέξτε νέο για να ολοκληρώσετε τη σύνδεση.';

  @override
  String get newPassword => 'Νέος κωδικός πρόσβασης';

  @override
  String get confirmNewPassword => 'Επιβεβαίωση νέου κωδικού πρόσβασης';

  @override
  String get passwordsDoNotMatch => 'Οι κωδικοί πρόσβασης δεν ταιριάζουν';

  @override
  String get changePassword => 'Αλλαγή κωδικού πρόσβασης';

  @override
  String get logoutServerFailedWarning =>
      'Δεν ήταν δυνατή η αποσύνδεση από τον διακομιστή, αλλά έγινε αποσύνδεση τοπικά';

  @override
  String get logoutAndDeleteLocalData =>
      'Αποσύνδεση και διαγραφή τοπικών δεδομένων';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Οι δραστηριότητες, οι διαδρομές, οι εισαγωγές δεδομένων υγείας και οι συνεδρίες ρολογιού που είναι αποθηκευμένες σε αυτή τη συσκευή θα διαγραφούν, μαζί με τις δραστηριότητες που δεν έχουν μεταφορτωθεί ακόμη. Αυτή η ενέργεια δεν μπορεί να αναιρεθεί.';

  @override
  String get deleteAccount => 'Διαγραφή λογαριασμού';

  @override
  String get deleteAccountWarning =>
      'Αυτό διαγράφει οριστικά τον λογαριασμό σας στο Endurain και ό,τι διατηρεί ο διακομιστής γι\' αυτόν: δραστηριότητες, δεδομένα υγείας, εξοπλισμό και ρυθμίσεις. Διαγράφονται επίσης οι δραστηριότητες και οι εισαγωγές υγείας που είναι αποθηκευμένες σε αυτήν τη συσκευή.';

  @override
  String get deleteAccountInWebApp =>
      'Ο λογαριασμός σας συνδέεται μέσω παρόχου ταυτότητας, επομένως η διαγραφή επιβεβαιώνεται με νέα σύνδεση στην εφαρμογή ιστού του Endurain. Ανοίξτε την εφαρμογή ιστού και διαγράψτε τον λογαριασμό από τις ρυθμίσεις ασφαλείας της. Στη συνέχεια, χρησιμοποιήστε εδώ το «Αποσύνδεση και διαγραφή τοπικών δεδομένων» για να αφαιρέσετε όσα διατηρεί αυτή η συσκευή.';

  @override
  String get deleteAccountOpenWebApp => 'Άνοιγμα της εφαρμογής ιστού';

  @override
  String get deleteAccountConfirmTitle => 'Διαγραφή του λογαριασμού σας;';

  @override
  String get deleteAccountConfirmMessage =>
      'Ο λογαριασμός σας και όλα τα δεδομένα του θα διαγραφούν οριστικά. Αυτή η ενέργεια δεν μπορεί να αναιρεθεί.';

  @override
  String get deleteAccountDone => 'Ο λογαριασμός σας διαγράφηκε.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Δεν ήταν δυνατό το άνοιγμα της σύνδεσης SSO στο πρόγραμμα περιήγησης συστήματος';

  @override
  String ssoSignInWith(String provider) {
    return 'Σύνδεση με $provider';
  }

  @override
  String get ssoOrDivider => 'Ή';

  @override
  String get next => 'Επόμενο';

  @override
  String get username => 'Όνομα χρήστη';

  @override
  String get usernameHint => 'Εισαγάγετε το όνομα χρήστη σας';

  @override
  String get password => 'Κωδικός πρόσβασης';

  @override
  String get passwordHint => 'Εισαγάγετε τον κωδικό πρόσβασής σας';

  @override
  String get showPassword => 'Εμφάνιση κωδικού πρόσβασης';

  @override
  String get mfaTitle => 'Έλεγχος ταυτότητας δύο παραγόντων';

  @override
  String get mfaCode => 'Κωδικός MFA';

  @override
  String get mfaCodeHint => 'Εισαγάγετε τον 6ψήφιο κωδικό';

  @override
  String get mfaCodeRequired => 'Εισαγάγετε τον κωδικό MFA';

  @override
  String get mfaBackupCode => 'Εφεδρικός κωδικός';

  @override
  String get mfaBackupCodeHint =>
      'Εισαγάγετε έναν από τους εφεδρικούς κωδικούς σας 8 χαρακτήρων';

  @override
  String get mfaUseBackupCode => 'Χρήση εφεδρικού κωδικού';

  @override
  String get mfaUseAuthenticatorCode =>
      'Χρήση κωδικού από εφαρμογή ελέγχου ταυτότητας';

  @override
  String get verify => 'Επαλήθευση';

  @override
  String get signUpLink => 'Δεν έχετε λογαριασμό; Εγγραφείτε';

  @override
  String get signUpCreateAccount => 'Δημιουργία λογαριασμού';

  @override
  String get signUpName => 'Όνομα';

  @override
  String get signUpEmail => 'Email';

  @override
  String get signUpConfirmPassword => 'Επιβεβαίωση κωδικού πρόσβασης';

  @override
  String get signUpPasswordFromEmail =>
      'Θα επιλέξετε τον κωδικό πρόσβασης από τον σύνδεσμο που θα σας στείλουμε με email.';

  @override
  String get signUpInvalidUsername =>
      'Χρησιμοποιήστε μόνο λατινικά γράμματα a–z χωρίς τόνους, αριθμούς, τελείες, παύλες και κάτω παύλες';

  @override
  String get signUpInvalidEmail => 'Εισαγάγετε μια έγκυρη διεύθυνση email';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Χρησιμοποιήστε τουλάχιστον $min χαρακτήρες';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Ελέγξτε το email σας. Ανοίξτε τον σύνδεσμο που στείλαμε στο $email για να επαληθεύσετε τη διεύθυνση και να επιλέξετε κωδικό πρόσβασης.';
  }

  @override
  String get signUpAwaitApproval =>
      'Ο λογαριασμός σας δημιουργήθηκε. Πρέπει να τον εγκρίνει ένας διαχειριστής πριν μπορέσετε να συνδεθείτε.';

  @override
  String get signUpReady =>
      'Ο λογαριασμός σας δημιουργήθηκε. Μπορείτε να συνδεθείτε τώρα.';

  @override
  String get signUpBackToLogin => 'Επιστροφή στη σύνδεση';

  @override
  String get signUpResendVerification =>
      'Επανάληψη αποστολής email επαλήθευσης';

  @override
  String get signUpResendSent =>
      'Αν αυτή η διεύθυνση περιμένει επαλήθευση, ένα νέο email είναι καθ\' οδόν.';

  @override
  String get activityDiscard => 'Απόρριψη';

  @override
  String get activityDiscardConfirmMessage =>
      'Αυτό θα διαγράψει τα καταγεγραμμένα σημεία αυτής της δραστηριότητας.';

  @override
  String get activityDiscardConfirmTitle => 'Απόρριψη δραστηριότητας;';

  @override
  String get activityLocationPermissionDenied =>
      'Απαιτείται άδεια τοποθεσίας για την καταγραφή μιας δραστηριότητας.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Η άδεια τοποθεσίας είναι αποκλεισμένη. Ανοίξτε τις ρυθμίσεις για να επιτρέψετε την πρόσβαση στην τοποθεσία.';

  @override
  String get activityLocationPrecisionRequired =>
      'Η καταγραφή απαιτεί ακριβή τοποθεσία. Ανοίξτε τις ρυθμίσεις για να επιτρέψετε την ακριβή τοποθεσία.';

  @override
  String get activityLocationServiceDisabled =>
      'Οι υπηρεσίες τοποθεσίας είναι απενεργοποιημένες.';

  @override
  String get activityLocationStreamFailed =>
      'Οι ενημερώσεις τοποθεσίας σταμάτησαν απροσδόκητα.';

  @override
  String get activityGpxGenerationFailed =>
      'Δεν ήταν δυνατή η δημιουργία του αρχείου GPX της δραστηριότητας.';

  @override
  String get activityLocalSaveFailed =>
      'Δεν ήταν δυνατή η αποθήκευση αυτής της δραστηριότητας σε αυτήν τη συσκευή.';

  @override
  String get activityOpenSettings => 'Άνοιγμα ρυθμίσεων';

  @override
  String get activityPause => 'Παύση';

  @override
  String get activityRecordingEmpty => 'Δεν καταγράφηκαν σημεία GPS.';

  @override
  String get activityRecordingFailed => 'Η καταγραφή απέτυχε.';

  @override
  String get activityResume => 'Συνέχεια';

  @override
  String get activityRetryUpload => 'Επανάληψη μεταφόρτωσης';

  @override
  String get activityDone => 'Τέλος';

  @override
  String get activityViewHistory => 'Προβολή ιστορικού';

  @override
  String get activityDeleteLocal => 'Διαγραφή τοπικού αντιγράφου';

  @override
  String get activityExportFile => 'Κοινή χρήση αρχείου δραστηριότητας';

  @override
  String get activityExportFileSubject => 'Δραστηριότητα Endurain';

  @override
  String get activityDeleteLocalConfirmTitle =>
      'Διαγραφή τοπικής δραστηριότητας;';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Αυτό αφαιρεί την εγγραφή τοπικής δραστηριότητας και το αρχείο δραστηριότητας από αυτήν τη συσκευή.';

  @override
  String get activityStart => 'Έναρξη';

  @override
  String get activityTrackingNotificationTitle => 'Καταγραφή δραστηριότητας';

  @override
  String get activityTrackingNotificationText =>
      'Το Endurain παρακολουθεί την τοποθεσία σας για να καταγράψει αυτήν τη δραστηριότητα.';

  @override
  String get activityStatDistance => 'Απόσταση';

  @override
  String get activityStatDuration => 'Χρόνος';

  @override
  String get activityStatElapsedTime => 'Χρόνος που πέρασε';

  @override
  String get activityStatSpeed => 'Ταχύτητα';

  @override
  String get activityStatPace => 'Ρυθμός';

  @override
  String get activityStatMaxSpeed => 'Μέγιστη ταχύτητα';

  @override
  String get activityStatElevationGain => 'Ανάβαση';

  @override
  String get activityStatHeartRate => 'Καρδιακός ρυθμός';

  @override
  String get activityStatAvgHeartRate => 'Μέσος καρδιακός ρυθμός';

  @override
  String get activityStatPower => 'Ισχύς';

  @override
  String get activityStatAvgPower => 'Μέση ισχύς';

  @override
  String get activityStatCadence => 'Καντένς';

  @override
  String get activityStatAvgCadence => 'Μέση καντένς';

  @override
  String get activityStop => 'Διακοπή';

  @override
  String get activityStopAndSave => 'Διακοπή και αποθήκευση';

  @override
  String get activityStopConfirmMessage =>
      'Επιλέξτε αν θέλετε να διατηρήσετε αυτήν την καταγραφή ή να την απορρίψετε.';

  @override
  String get activityStopConfirmTitle => 'Τερματισμός δραστηριότητας;';

  @override
  String get activityStopping => 'Διακοπή';

  @override
  String get activityTypeHike => 'Πεζοπορία';

  @override
  String get activityTypeLabel => 'Τύπος δραστηριότητας';

  @override
  String get activityTypeOther => 'Άλλο';

  @override
  String get activityTypeRide => 'Ποδηλασία';

  @override
  String get activityTypeRun => 'Τρέξιμο';

  @override
  String get activityTypeWalk => 'Περπάτημα';

  @override
  String get activityTypeTrailRun => 'Τρέξιμο σε μονοπάτια';

  @override
  String get activityTypeTrackRun => 'Τρέξιμο σε στίβο';

  @override
  String get activityTypeGravelRide => 'Ποδηλασία gravel';

  @override
  String get activityTypeMtbRide => 'Ποδηλασία βουνού';

  @override
  String get activityTypeCommutingRide => 'Ποδηλασία μετακίνησης';

  @override
  String get activityTypeEbikeRide => 'Ηλεκτρική ποδηλασία';

  @override
  String get activityTypeEbikeMountainRide => 'Ηλεκτρική ποδηλασία βουνού';

  @override
  String get activityTypeSnowShoeing => 'Πεζοπορία με χιονοπέδιλα';

  @override
  String get activityTypeSailing => 'Ιστιοπλοΐα';

  @override
  String get activityTypeRowing => 'Κωπηλασία';

  @override
  String get activityTypeKayaking => 'Καγιάκ';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up paddle';

  @override
  String get activityTypeSurf => 'Σερφ';

  @override
  String get activityTypeWindsurf => 'Ανεμοσανίδα';

  @override
  String get activityTypeOpenWaterSwimming => 'Κολύμβηση σε ανοιχτά νερά';

  @override
  String get activityTypeAlpineSki => 'Αλπικό σκι';

  @override
  String get activityTypeNordicSki => 'Σκι αντοχής';

  @override
  String get activityTypeSnowboard => 'Σνόουμπορντ';

  @override
  String get activityTypeIceSkate => 'Πατινάζ στον πάγο';

  @override
  String get activityTypeInlineSkating => 'Πατίνια inline';

  @override
  String get activityTypeGroupRunning => 'Τρέξιμο';

  @override
  String get activityTypeGroupCycling => 'Ποδηλασία';

  @override
  String get activityTypeGroupWalking => 'Περπάτημα και πεζοπορία';

  @override
  String get activityTypeGroupWater => 'Θαλάσσια σπορ';

  @override
  String get activityTypeGroupWinter => 'Χειμερινά σπορ';

  @override
  String get activityTypeMore => 'Περισσότερες δραστηριότητες';

  @override
  String get activityUploadFailed => 'Η μεταφόρτωση απέτυχε';

  @override
  String get activityUploadCleanupFailed =>
      'Μεταφορτώθηκε, αλλά ο καθαρισμός απέτυχε';

  @override
  String get activityUploadReady => 'Έτοιμο για μεταφόρτωση';

  @override
  String get activityUploadAwaitingSignIn =>
      'Αποθηκεύτηκε σε αυτήν τη συσκευή. Θα μεταφορτωθεί μόλις συνδεθείτε.';

  @override
  String get activityUploaded => 'Μεταφορτώθηκε';

  @override
  String get activityUploading => 'Μεταφόρτωση';

  @override
  String get activityUploadStatusPending => 'Σε εκκρεμότητα';

  @override
  String get activityUploadStatusUploaded => 'Μεταφορτώθηκε';

  @override
  String get activityUploadStatusFailed => 'Απέτυχε';

  @override
  String get activityHistoryTitle => 'Ιστορικό δραστηριοτήτων';

  @override
  String get activityHistorySettingsSubtitle =>
      'Ολοκληρωμένες δραστηριότητες αποθηκευμένες σε αυτήν τη συσκευή';

  @override
  String get activityRetainUploadedFiles =>
      'Διατήρηση μεταφορτωμένων αρχείων δραστηριότητας';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Αποθηκεύει τα ολοκληρωμένα αρχεία δραστηριότητας στον ιδιωτικό χώρο αποθήκευσης της εφαρμογής μετά τη μεταφόρτωση.';

  @override
  String get activityAutoPauseTitle => 'Αυτόματη παύση';

  @override
  String get activityAutoPauseSubtitle =>
      'Αυτόματη παύση όταν σταματήσετε να κινείστε';

  @override
  String get activityAutoPauseToggleLabel => 'Αυτόματη παύση';

  @override
  String get activityAutoPauseToggleDescription =>
      'Η καταγραφή τίθεται σε παύση αυτόματα όταν σταματήσετε να κινείστε και συνεχίζεται μόλις ξανακινηθείτε.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Επιλέξτε πόσο χρόνο χωρίς κίνηση θα περιμένει πριν από την παύση.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Η εφαρμογή Wear OS χρησιμοποιεί επίσης αυτή τη ρύθμιση. Κάνει παύση μόλις σταματήσετε, χωρίς την καθυστέρηση. Η αυτόματη παύση λειτουργεί μόνο για δραστηριότητες που υποστηρίζει το ρολόι. Μια προπόνηση που εκτελείται ήδη στο ρολόι διατηρεί τη ρύθμιση με την οποία ξεκίνησε.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Η εφαρμογή Apple Watch χρησιμοποιεί επίσης αυτές τις ρυθμίσεις. Μια προπόνηση που εκτελείται ήδη στο ρολόι διατηρεί τη ρύθμιση με την οποία ξεκίνησε.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds δευτερόλεπτα';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Καρδιακός ρυθμός από το Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Καταγράφει τον καρδιακό ρυθμό από συσκευές όπως τα AirPods Pro 3. Η έναρξη μιας καταγραφής τερματίζει τότε την προπόνηση που εκτελείται σε άλλη εφαρμογή. Δεν χρησιμοποιείται όσο είναι συνδεδεμένος αισθητήρας καρδιακών παλμών Bluetooth.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Χρήση καρδιακού ρυθμού από το Apple Health;';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Έτσι καταγράφεται ο καρδιακός ρυθμός από συσκευές όπως τα AirPods Pro 3. Το iOS το επιτρέπει μόνο όσο το Endurain εκτελεί μια προπόνηση, κάτι που τερματίζει κάθε προπόνηση που εκτελείται σε άλλη εφαρμογή. Μπορείτε να το αλλάξετε αργότερα στις Ρυθμίσεις > Αισθητήρες.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Χρήση καρδιακού ρυθμού';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Να μη χρησιμοποιηθεί';

  @override
  String get activityAutoPausedIndicator => 'Αυτόματη παύση';

  @override
  String get activityPausedIndicator => 'Σε παύση';

  @override
  String get activityLiveActivityStale =>
      'Ανοίξτε το Endurain για να συνεχιστεί η καταγραφή';

  @override
  String get startCountdownSettingsTitle => 'Αντίστροφη μέτρηση έναρξης';

  @override
  String get startCountdownSettingsSubtitle =>
      'Αντίστροφη μέτρηση πριν από την καταγραφή';

  @override
  String get startCountdownToggleLabel => 'Αντίστροφη μέτρηση πριν την έναρξη';

  @override
  String get startCountdownToggleDescription =>
      'Σας δίνει χρόνο να βάλετε το τηλέφωνο στην άκρη πριν ξεκινήσει η καταγραφή.';

  @override
  String get startCountdownDurationHelperText =>
      'Επιλέξτε πόσο διαρκεί η αντίστροφη μέτρηση.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds δευτερόλεπτα';
  }

  @override
  String get startCountdownVoiceLabel => 'Εκφώνηση αντίστροφης μέτρησης';

  @override
  String get startCountdownVoiceDescription =>
      'Εκφωνεί τα τελευταία δευτερόλεπτα και ανακοινώνει πότε ξεκίνησε η καταγραφή.';

  @override
  String get activityStartCountdownTitle => 'Η καταγραφή ξεκινά σε';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Δευτερόλεπτα που απομένουν: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Έναρξη τώρα';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds δ';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Η καταγραφή ξεκίνησε';

  @override
  String get audioAnnouncementsAutoPaused => 'Η καταγραφή τέθηκε σε παύση';

  @override
  String get audioAnnouncementsAutoResumed => 'Η καταγραφή συνεχίστηκε';

  @override
  String get activityHistoryEmpty =>
      'Δεν υπάρχουν ολοκληρωμένες δραστηριότητες αποθηκευμένες σε αυτήν τη συσκευή.';

  @override
  String get activityHistoryLoadFailed =>
      'Δεν ήταν δυνατή η φόρτωση των τοπικών δραστηριοτήτων.';

  @override
  String get activityHistoryRefresh => 'Ανανέωση';

  @override
  String get activityHistoryLocalActivities => 'Τοπικές δραστηριότητες';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Διάρκεια: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Απόσταση: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Μεταφόρτωση: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Φόρτωση περισσότερων';

  @override
  String get activityHistoryDetailsTitle => 'Λεπτομέρειες δραστηριότητας';

  @override
  String get activityHistoryDetailsMissing =>
      'Αυτή η τοπική δραστηριότητα δεν είναι πλέον διαθέσιμη.';

  @override
  String get activityHistorySummary => 'Σύνοψη';

  @override
  String get activityHistoryActions => 'Ενέργειες';

  @override
  String get activityHistoryType => 'Τύπος';

  @override
  String get activityHistoryStartedAt => 'Έναρξη';

  @override
  String get activityHistoryEndedAt => 'Λήξη';

  @override
  String get activityHistoryDurationLabel => 'Διάρκεια';

  @override
  String get activityHistoryDistanceLabel => 'Απόσταση';

  @override
  String get activityHistoryAverageSpeed => 'Μέση ταχύτητα';

  @override
  String get activityHistoryPointCount => 'Σημεία GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Μεταφόρτωση';

  @override
  String get activityHistoryFileStatus => 'Αρχείο δραστηριότητας';

  @override
  String get activityRouteMapSemanticsLabel =>
      'Χάρτης της διαδρομής της δραστηριότητας';

  @override
  String get activityHistoryFileAvailable => 'Αποθηκευμένο σε αυτήν τη συσκευή';

  @override
  String get activityHistoryFileMissing => 'Μη διαθέσιμο σε αυτήν τη συσκευή';

  @override
  String get recordTab => 'Καταγραφή';

  @override
  String get myLocation => 'Η τοποθεσία μου';

  @override
  String get mapSemanticsLabel =>
      'Χάρτης της τοποθεσίας σας και της καταγεγραμμένης διαδρομής';

  @override
  String get settingsTab => 'Ρυθμίσεις';

  @override
  String get endurainTrademarkNotice =>
      'Το Endurain® είναι καταχωρισμένο εμπορικό σήμα του João Vitória Silva';

  @override
  String get settingsScreen => 'Ρυθμίσεις';

  @override
  String get settingsSectionAccount => 'Λογαριασμός';

  @override
  String get settingsSectionGeneral => 'Γενικά';

  @override
  String get settingsSectionRecording => 'Καταγραφή';

  @override
  String get settingsSectionDevices => 'Συσκευές και ενσωματώσεις';

  @override
  String get settingsSectionData => 'Δεδομένα';

  @override
  String get settingsSectionPrivacySupport => 'Απόρρητο και υποστήριξη';

  @override
  String get deviceAccessTitle => 'Πρόσβαση στη συσκευή';

  @override
  String get deviceAccessSubtitle =>
      'Διαχειριστείτε την πρόσβαση σε δεδομένα τοποθεσίας και υγείας';

  @override
  String get deviceAccessLocationSection => 'Τοποθεσία';

  @override
  String get deviceAccessHealthSection => 'Δεδομένα υγείας';

  @override
  String get deviceAccessLocationTitle => 'Πρόσβαση στην τοποθεσία';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Πρόσβαση στο Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Επιτρέπεται';

  @override
  String get deviceAccessBluetoothOff => 'Το Bluetooth είναι απενεργοποιημένο';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Αποκλείστηκε στις ρυθμίσεις συστήματος';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Δεν επιτρέπεται';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Δεν είναι διαθέσιμο σε αυτήν τη συσκευή';

  @override
  String get deviceAccessChecking => 'Έλεγχος πρόσβασης…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Οι υπηρεσίες τοποθεσίας είναι απενεργοποιημένες';

  @override
  String get deviceAccessLocationAlways => 'Επιτρέπεται πάντα';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Επιτρέπεται κατά τη χρήση της εφαρμογής';

  @override
  String get deviceAccessLocationApproximate =>
      'Επιτρέπεται, μόνο κατά προσέγγιση τοποθεσία';

  @override
  String get deviceAccessLocationBlocked =>
      'Αποκλείστηκε στις ρυθμίσεις συστήματος';

  @override
  String get deviceAccessLocationNotAllowed => 'Δεν επιτρέπεται';

  @override
  String get deviceAccessHealthUnavailable =>
      'Δεν είναι διαθέσιμο σε αυτήν τη συσκευή';

  @override
  String get deviceAccessHealthRequired => 'Απαιτείται Health Connect';

  @override
  String get deviceAccessHealthSetUp =>
      'Η πρόσβαση στα δεδομένα υγείας έχει ρυθμιστεί';

  @override
  String get deviceAccessHealthNeedsAttention =>
      'Η πρόσβαση χρειάζεται προσοχή';

  @override
  String get deviceAccessHealthNotAllowed => 'Δεν επιτρέπεται';

  @override
  String get language => 'Γλώσσα';

  @override
  String get languageSystemDefault => 'Προεπιλογή συστήματος';

  @override
  String get serverSettings => 'Διακομιστής';

  @override
  String get signInConnectServer => 'Σύνδεση';

  @override
  String get signInConnectServerSubtitle =>
      'Καταγράψτε εκτός σύνδεσης τώρα και συγχρονίστε τις δραστηριότητές σας αργότερα';

  @override
  String get serverSettingsTitle => 'Ρυθμίσεις διακομιστή';

  @override
  String connectedToServer(String server) {
    return 'Συνδέθηκε με $server';
  }

  @override
  String get loggedIn => 'Συνδεδεμένος';

  @override
  String get serverNotSecure => 'Μη ασφαλές (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Ο διακομιστής Endurain σας πρέπει να ενημερωθεί στην έκδοση $minimumVersion ή νεότερη. Μέχρι τότε, οι δραστηριότητες παραμένουν σε αυτό το τηλέφωνο και θα μεταφορτωθούν μετά την ενημέρωση.';
  }

  @override
  String get serverSignInHintBanner =>
      'Οι δραστηριότητες αποθηκεύονται σε αυτό το τηλέφωνο. Συνδεθείτε στον διακομιστή Endurain σας για να τις μεταφορτώσετε.';

  @override
  String get serverSignInHintDismiss => 'Απόκρυψη';

  @override
  String get notConfigured => 'Δεν έχει ρυθμιστεί';

  @override
  String get notLoggedIn => 'Μη συνδεδεμένος';

  @override
  String get serverUrl => 'URL διακομιστή';

  @override
  String get serverProtocol => 'Πρωτόκολλο';

  @override
  String get serverUrlHint => 'example.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Σύνδεση στο $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Μη ασφαλής σύνδεση';

  @override
  String get warnHttpServerUrlMessage =>
      'Αυτό το URL διακομιστή χρησιμοποιεί απλό HTTP. Τα διαπιστευτήρια και τα δεδομένα σας θα μεταδοθούν χωρίς κρυπτογράφηση. Συνεχίστε μόνο αν κατανοείτε και αποδέχεστε τον κίνδυνο.';

  @override
  String get warnHttpServerUrlConfirm => 'Συνέχεια ούτως ή άλλως';

  @override
  String get tileServerUrl => 'URL διακομιστή πλακιδίων χάρτη';

  @override
  String get mapTilesSettingsTitle => 'Πλακίδια χάρτη';

  @override
  String get mapTilesSettingsSubtitle =>
      'Διακομιστής πλακιδίων για τη σχεδίαση χαρτών';

  @override
  String get mapTilesSettingsNote =>
      'Ισχύει όσο είστε συνδεδεμένοι σε αυτόν τον διακομιστή. Με νέα σύνδεση αντικαθίσταται από τη ρύθμιση πλακιδίων του διακομιστή σας, αν υπάρχει.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Δεν ήταν δυνατή η φόρτωση της ρύθμισης πλακιδίων χάρτη.';

  @override
  String get tryAgain => 'Δοκιμάστε ξανά';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle =>
      'Διαφορετικός κεντρικός υπολογιστής διακομιστή πλακιδίων';

  @override
  String get tileServerHostWarningMessage =>
      'Ο κεντρικός υπολογιστής του διακομιστή πλακιδίων διαφέρει από τον κεντρικό υπολογιστή του διακομιστή Endurain σας. Τα πλακίδια θα φορτωθούν από διακομιστή τρίτου μέρους. Θέλετε να συνεχίσετε;';

  @override
  String get savedSuccessfully => 'Οι ρυθμίσεις αποθηκεύτηκαν με επιτυχία';

  @override
  String get diagnostics => 'Διαγνωστικά';

  @override
  String get diagnosticsSubtitle => 'Τοπικό πλαίσιο σφαλμάτων';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Πολιτική απορρήτου';

  @override
  String get privacyPolicySubtitle =>
      'Πώς το Endurain διαχειρίζεται τα δεδομένα σας';

  @override
  String get openLinkFailed => 'Δεν ήταν δυνατό το άνοιγμα του συνδέσμου';

  @override
  String get diagnosticsTitle => 'Διαγνωστικά';

  @override
  String get diagnosticsCollection => 'Συλλογή';

  @override
  String get diagnosticsEnable => 'Συλλογή διαγνωστικών';

  @override
  String get diagnosticsEnableSubtitle =>
      'Αποθήκευση πρόσφατων συμβάντων και σφαλμάτων της εφαρμογής σε αυτή τη συσκευή';

  @override
  String get diagnosticsDisabled =>
      'Η συλλογή διαγνωστικών είναι απενεργοποιημένη. Ενεργοποιήστε την για να ξεκινήσετε την καταγραφή συμβάντων και σφαλμάτων της εφαρμογής σε αυτή τη συσκευή.';

  @override
  String get diagnosticsEmpty => 'Δεν έχουν καταγραφεί ακόμη διαγνωστικά.';

  @override
  String get diagnosticsCopy => 'Αντιγραφή';

  @override
  String get diagnosticsCopied => 'Τα διαγνωστικά αντιγράφηκαν';

  @override
  String get diagnosticsClear => 'Εκκαθάριση';

  @override
  String get diagnosticsCleared => 'Τα διαγνωστικά εκκαθαρίστηκαν';

  @override
  String get diagnosticsSummary => 'Σύνοψη';

  @override
  String get diagnosticsLastUpdated => 'Τελευταία ενημέρωση';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Συμβάντα: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Σφάλματα: $count';
  }

  @override
  String get diagnosticsEvents => 'Συμβάντα';

  @override
  String get diagnosticsNoEvents => 'Δεν καταγράφηκαν συμβάντα';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Συμβάν: $event';
  }

  @override
  String get diagnosticsErrors => 'Σφάλματα';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Σφάλμα: $type';
  }

  @override
  String get diagnosticsActions => 'Ενέργειες';

  @override
  String get diagnosticsRawReport => 'Ακατέργαστη αναφορά';

  @override
  String get healthSyncSettingsTitle => 'Συγχρονισμός υγείας';

  @override
  String get healthSyncSettingsSubtitle =>
      'Εισαγάγετε προπονήσεις από την πλατφόρμα υγείας σας';

  @override
  String get healthSyncScreenTitle => 'Συγχρονισμός υγείας';

  @override
  String get healthAccessScreenTitle => 'Πρόσβαση σε δεδομένα υγείας';

  @override
  String get healthAccessSettingsSubtitle =>
      'Αποθήκευση καταγραφών και εισαγωγή προπονήσεων';

  @override
  String get healthAccessSaveSection => 'Αποθήκευση';

  @override
  String get healthAccessImportSection => 'Εισαγωγή';

  @override
  String get healthAccessImportSignedOut =>
      'Συνδεθείτε σε έναν διακομιστή Endurain για να εισαγάγετε προπονήσεις.';

  @override
  String get healthAccessReadNoticeIos =>
      'Το iOS δεν ενημερώνει τις εφαρμογές αν μπορούν να διαβάζουν δεδομένα της Υγείας. Αν λείπουν προπονήσεις κατά την εισαγωγή, ελέγξτε την πρόσβαση ανάγνωσης του Endurain στην εφαρμογή Υγεία.';

  @override
  String get healthAccessHowToChange => 'Πώς να αλλάξετε την πρόσβαση';

  @override
  String get healthAccessHowToChangeIos =>
      'Ανοίξτε την εφαρμογή Υγεία, πατήστε τη φωτογραφία του προφίλ σας, έπειτα Εφαρμογές και Υπηρεσίες και επιλέξτε Endurain. Ενεργοποιήστε ό,τι μπορεί να κοινοποιεί το Endurain για να αποθηκεύει τις καταγραφές σας και ό,τι μπορεί να διαβάζει για να εισάγει τις προπονήσεις σας.';

  @override
  String get healthAccessAllow => 'Να επιτρέπεται η πρόσβαση';

  @override
  String get healthAccessWorkouts => 'Προπονήσεις';

  @override
  String get healthAccessWorkoutRoutes => 'Διαδρομές προπόνησης';

  @override
  String get healthAccessHeartRate => 'Καρδιακός ρυθμός';

  @override
  String get healthAccessDistance => 'Απόσταση';

  @override
  String get healthAccessEnergy => 'Ενέργεια που καταναλώθηκε';

  @override
  String get healthAccessAllowed => 'Επιτρέπεται';

  @override
  String get healthAccessNeedsAttention => 'Χρειάζεται προσοχή';

  @override
  String get healthAccessManagedBySystem =>
      'Διαχείριση στις ρυθμίσεις συστήματος';

  @override
  String get healthAccessBlockedTitle =>
      'Επιτρέψτε την πρόσβαση στο Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Το Health Connect σταματά να ρωτά αφού η πρόσβαση απορριφθεί δύο φορές. Ανοίξτε το Health Connect για να επιτρέψετε στο Endurain να αποθηκεύει και να διαβάζει προπονήσεις, διαδρομές, απόσταση και καρδιακούς παλμούς.';

  @override
  String get healthAccessOpenHealthConnect => 'Άνοιγμα του Health Connect';

  @override
  String get healthSyncAuthorize => 'Έναρξη εισαγωγής';

  @override
  String get healthSyncInstallProvider => 'Εγκατάσταση του Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Απαιτείται Health Connect για τον συγχρονισμό των προπονήσεων. Εγκαταστήστε το για να συνεχίσετε.';

  @override
  String get healthSyncUnsupported =>
      'Ο συγχρονισμός υγείας δεν είναι διαθέσιμος σε αυτήν τη συσκευή.';

  @override
  String get healthSyncSelectAll => 'Επιλογή όλων';

  @override
  String get healthSyncClearSelection => 'Εκκαθάριση';

  @override
  String healthSyncImportSelected(int count) {
    return 'Εισαγωγή επιλεγμένων ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Εισήχθησαν $count προπονήσεις.',
      one: 'Εισήχθη $count προπόνηση.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Δεν υπάρχει διαδρομή GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Απαιτείται πρόσβαση στη διαδρομή';

  @override
  String get healthSyncEmptyState =>
      'Δεν βρέθηκαν προπονήσεις στο επιλεγμένο χρονικό διάστημα.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Αν λείπει κάποια προπόνηση, ελέγξτε στην εφαρμογή Υγεία ότι το Endurain έχει άδεια να διαβάζει τις προπονήσεις. Το iOS δεν ενημερώνει το Endurain όταν αυτή η πρόσβαση είναι απενεργοποιημένη.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Ορισμένες προπονήσεις δεν μπορούν να εισαχθούν μέχρι να παραχωρηθεί πρόσβαση στη διαδρομή άσκησης. Ανοίξτε το Health Connect → Άδειες και επιτρέψτε διαδρομές άσκησης για το Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Οι προπονήσεις σε εξωτερικό χώρο χωρίς διαδρομή GPS ανεβαίνουν χωρίς χάρτη. Αν η εφαρμογή Υγεία εμφανίζει διαδρομή για κάποια, ανοίξτε το προφίλ σας στην εφαρμογή Υγεία, έπειτα Εφαρμογές και Υπηρεσίες, επιλέξτε Endurain και ενεργοποιήστε τις Διαδρομές προπόνησης.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Μπορεί να λείπουν ορισμένες παλαιότερες προπονήσεις. Αν δεν επιτρέψετε την «Πρόσβαση σε προηγούμενα δεδομένα», το Health Connect κοινοποιεί μόνο προπονήσεις από 30 ημέρες πριν δώσετε για πρώτη φορά πρόσβαση στο Endurain και μετά.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Οι παλαιότερες προπονήσεις δεν εμφανίζονται, επειδή το Endurain μπορεί να διαβάζει μόνο το πρόσφατο ιστορικό σας στην Υγεία. Για να τις εισαγάγετε, ανοίξτε την εφαρμογή Υγεία, πατήστε τη φωτογραφία του προφίλ σας, έπειτα Εφαρμογές και Υπηρεσίες, επιλέξτε Endurain και επιτρέψτε του να διαβάζει όλο το ιστορικό σας.';

  @override
  String get healthSyncReviewAccess => 'Έλεγχος πρόσβασης';

  @override
  String get healthSyncAutoSyncTitle => 'Αυτόματη εισαγωγή';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Νέες προπονήσεις, όταν ανοίγει η εφαρμογή και, αν επιτρέπεται, στο παρασκήνιο.';

  @override
  String get healthSyncStopImporting => 'Διακοπή εισαγωγής';

  @override
  String get healthSyncStopImportingTitle => 'Διακοπή εισαγωγής προπονήσεων;';

  @override
  String get healthSyncStopImportingMessage =>
      'Η αυτόματη εισαγωγή απενεργοποιείται και αυτό το τηλέφωνο ξεχνά ποιες προπονήσεις εισήγαγε για αυτόν τον διακομιστή. Οι εισαγμένες δραστηριότητες παραμένουν στο ιστορικό σας και το Endurain διατηρεί την πρόσβασή του στα δεδομένα υγείας.';

  @override
  String get healthSyncBadgeNonImportable => 'Δεν εισάγεται';

  @override
  String get healthSaveToggleLabel => 'Αποθήκευση καταγραφών';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Κάθε προπόνηση που καταγράφετε σε αυτό το iPhone προστίθεται στο Apple Health, με τη διαδρομή, την απόσταση και τον καρδιακό ρυθμό. Το Apple Watch αποθηκεύει μόνο του τις προπονήσεις του.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Κάθε προπόνηση που καταγράφετε σε αυτό το τηλέφωνο ή στο ρολόι Wear OS προστίθεται στο Health Connect, με τη διαδρομή, την απόσταση και τον καρδιακό ρυθμό.';

  @override
  String get healthSaveAccessMissing =>
      'Το Endurain δεν έχει άδεια να αποθηκεύει προπονήσεις.';

  @override
  String get healthSyncViewAvailable => 'Διαθέσιμα';

  @override
  String get healthSyncViewImported => 'Εισαγμένα';

  @override
  String get healthSyncDateRange => 'Περίοδος προπονήσεων';

  @override
  String get healthSyncRange30Days => 'Τελευταίες 30 ημέρες';

  @override
  String get healthSyncRange3Months => 'Τελευταίοι 3 μήνες';

  @override
  String get healthSyncRange6Months => 'Τελευταίοι 6 μήνες';

  @override
  String get healthSyncRangeYear => 'Τελευταίο έτος';

  @override
  String get healthSyncRangeAll => 'Όλο το ιστορικό';

  @override
  String get healthSyncRangeCustom => 'Προσαρμοσμένη περίοδος';

  @override
  String get healthSyncImportedEmpty =>
      'Δεν υπάρχουν εισαγμένες προπονήσεις για αυτή τη σύνδεση.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Εισαγωγή: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Επαναφορά';

  @override
  String get healthTab => 'Υγεία';

  @override
  String get healthGroupRecovery => 'Αποκατάσταση';

  @override
  String get healthGroupBody => 'Σώμα';

  @override
  String get healthGroupHabits => 'Καθημερινές συνήθειες';

  @override
  String get healthMetricSleep => 'Ύπνος';

  @override
  String get healthMetricRestingHeartRate => 'Παλμός ηρεμίας';

  @override
  String get healthMetricOvernightHrv => 'Νυχτερινό HRV';

  @override
  String get healthMetricSkinTemperature => 'Θερμοκρασία δέρματος';

  @override
  String get healthMetricWeight => 'Βάρος';

  @override
  String get healthMetricSteps => 'Βήματα';

  @override
  String get healthMetricWater => 'Νερό';

  @override
  String get healthMetricFasting => 'Νηστεία';

  @override
  String get healthMetricBowelMovements => 'Κενώσεις';

  @override
  String get healthFromBaseline => 'Σε σχέση με τη συνήθη τιμή σας';

  @override
  String get healthNoDataToday => 'Χωρίς δεδομένα σήμερα';

  @override
  String get healthNoDataYet => 'Δεν υπάρχουν ακόμη δεδομένα';

  @override
  String healthTarget(String value) {
    return 'Στόχος: $value';
  }

  @override
  String get healthNoTarget => 'Χωρίς στόχο';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent από $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Σήμερα';

  @override
  String get healthYesterday => 'Χθες';

  @override
  String healthCountToday(String count) {
    return 'Σήμερα: $count';
  }

  @override
  String get healthLastFast => 'Τελευταία νηστεία';

  @override
  String get healthNotFasting => 'Χωρίς νηστεία';

  @override
  String get healthRangeWeek => '7 ημ.';

  @override
  String get healthRangeMonth => '30 ημ.';

  @override
  String get healthRangeQuarter => '90 ημ.';

  @override
  String get healthRangeYear => 'Έτος';

  @override
  String get healthRangeAll => 'Όλα';

  @override
  String healthAveragePerDay(String period) {
    return 'Μέσος όρος ανά ημέρα, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Μέσος όρος, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Τελευταία τιμή, $day';
  }

  @override
  String get healthBestDay => 'Καλύτερη ημέρα';

  @override
  String get healthBestWeek => 'Καλύτερη εβδομάδα';

  @override
  String get healthBestMonth => 'Καλύτερος μήνας';

  @override
  String get healthLongestNight => 'Μεγαλύτερη νύχτα';

  @override
  String get healthLowest => 'Ελάχιστο';

  @override
  String get healthHighest => 'Μέγιστο';

  @override
  String get healthDaysOnTarget => 'Ημέρες εντός στόχου';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count από $total';
  }

  @override
  String get healthWeightChange => 'Μεταβολή';

  @override
  String get healthBodyFat => 'Σωματικό λίπος';

  @override
  String get healthDays => 'Ημέρες';

  @override
  String get healthNights => 'Νύχτες';

  @override
  String get healthEntries => 'Καταχωρίσεις';

  @override
  String get healthFasts => 'Νηστείες';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ακόμη πηγές',
      one: '$count ακόμη πηγή',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Καταχωρίστηκε στο Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin μέσω $app';
  }

  @override
  String get healthSourceUnnamed => 'Πηγή χωρίς όνομα';

  @override
  String get healthWeeklyAverages =>
      'Κάθε σημείο είναι η μέση ημέρα μιας εβδομάδας.';

  @override
  String get healthMonthlyAverages =>
      'Κάθε σημείο είναι η μέση ημέρα ενός μήνα.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ο διακομιστής σας εμφανίζει τα δεδομένα υγείας των τελευταίων $count ημερών.',
      one:
          'Ο διακομιστής σας εμφανίζει τα δεδομένα υγείας της τελευταίας $count ημέρας.',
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
    return '$metric, $period. Μέσος όρος $average, ελάχιστο $lowest, μέγιστο $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, πρόσφατη τάση';
  }

  @override
  String get healthNoRecords => 'Δεν υπάρχουν καταγραφές σε αυτήν την περίοδο';

  @override
  String get healthGuestTitle => 'Τα δεδομένα υγείας σας, σε ένα μέρος';

  @override
  String get healthGuestMessage =>
      'Συνδεθείτε σε έναν διακομιστή Endurain για να δείτε τον ύπνο, το βάρος, τα βήματά σας και άλλα.';

  @override
  String get healthServerTooOldTitle => 'Ενημερώστε τον διακομιστή σας';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Τα δεδομένα υγείας σας θα εμφανιστούν εδώ μόλις ενημερωθεί ο διακομιστής σας. Εκτελεί Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Δεν υπάρχουν ακόμη δεδομένα υγείας';

  @override
  String get healthLoadFailedTitle =>
      'Δεν ήταν δυνατή η φόρτωση των δεδομένων υγείας σας';

  @override
  String get healthRefreshFailed =>
      'Δεν ήταν δυνατή η ανανέωση. Αυτές οι τιμές είναι παλαιότερες.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Ύπνος, $start–$end';
  }

  @override
  String get healthAsleep => 'Ύπνος';

  @override
  String healthSleepScore(String score) {
    return 'Βαθμολογία: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Βαθμολογία: $score, υπολογισμένη από το Endurain';
  }

  @override
  String get healthStageAwake => 'Ξύπνιος';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Ελαφρύς';

  @override
  String get healthStageDeep => 'Βαθύς';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count φορές',
      one: '$count φορά',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Στάδια ύπνου, από $start έως $end';
  }

  @override
  String get healthDuringTheNight => 'Κατά τη διάρκεια της νύχτας';

  @override
  String get healthHeartRate => 'Καρδιακός παλμός';

  @override
  String get healthBloodOxygen => 'Οξυγόνο αίματος';

  @override
  String get healthBreathing => 'Αναπνοή';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low έως $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Ελάχιστο: $value';
  }

  @override
  String get healthHrvBalanced => 'Ισορροπημένο';

  @override
  String get healthHrvUnbalanced => 'Μη ισορροπημένο';

  @override
  String get healthHrvLow => 'Χαμηλό';

  @override
  String get healthHrvPoor => 'Κακό';

  @override
  String get healthFastInProgress => 'Νηστεία σε εξέλιξη';

  @override
  String healthFastStarted(String time) {
    return 'Έναρξη: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Φτάνετε τον στόχο σας: $time';
  }

  @override
  String get healthFastTargetReached => 'Ο στόχος επιτεύχθηκε';

  @override
  String get healthFastTotal => 'Νηστείες';

  @override
  String get healthFastStreak => 'Τρέχον σερί';

  @override
  String get healthFastLongestStreak => 'Μεγαλύτερο σερί';

  @override
  String get healthFastAverage => 'Μέση διάρκεια';

  @override
  String get healthFastTime => 'Συνολικός χρόνος';

  @override
  String get healthFastCompletion => 'Ολοκληρωμένες';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ημέρες',
      one: '$count ημέρα',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Ένα γεύμα την ημέρα';

  @override
  String get healthFastCustom => 'Προσαρμοσμένη';

  @override
  String get healthFastStatusInProgress => 'Σε εξέλιξη';

  @override
  String get healthFastStatusCompleted => 'Ολοκληρώθηκε';

  @override
  String get healthFastStatusBroken => 'Διακόπηκε';

  @override
  String get healthFastStatusCancelled => 'Ακυρώθηκε';

  @override
  String get healthFastsEmpty => 'Δεν υπάρχουν ακόμη νηστείες';

  @override
  String healthBristolType(String type) {
    return 'Τύπος Bristol $type';
  }

  @override
  String get healthStoolBrown => 'Καφέ';

  @override
  String get healthStoolDarkBrown => 'Σκούρο καφέ';

  @override
  String get healthStoolLightBrown => 'Ανοιχτό καφέ';

  @override
  String get healthStoolYellow => 'Κίτρινο';

  @override
  String get healthStoolGreen => 'Πράσινο';

  @override
  String get healthStoolBlack => 'Μαύρο';

  @override
  String get healthStoolRed => 'Κόκκινο';

  @override
  String get healthStoolWhite => 'Λευκό';

  @override
  String healthWaterOwnNow(String value) {
    return '$value έως τώρα';
  }

  @override
  String get healthAddComposition => 'Προσθήκη σύστασης σώματος';

  @override
  String get healthAddStages => 'Προσθήκη σταδίων ύπνου';

  @override
  String get healthEnterTotal => 'Εισαγωγή συνόλου';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Αυτή η ώρα είναι στο μέλλον.';

  @override
  String get healthWaterTotal => 'Σύνολο ημέρας';

  @override
  String get healthFastLength => 'Διάρκεια';

  @override
  String get healthOrderUnsavedTitle => 'Απόρριψη της νέας σειράς;';

  @override
  String get healthOrderUnsavedMessage => 'Δεν την έχετε αποθηκεύσει ακόμη.';

  @override
  String get healthLogTitle => 'Τι θέλετε να καταγράψετε;';

  @override
  String get healthLogEntry => 'Προσθήκη καταχώρισης';

  @override
  String healthLogMetric(String metric) {
    return 'Καταγραφή: $metric';
  }

  @override
  String get healthEditEntry => 'Επεξεργασία καταχώρισης';

  @override
  String get healthDeleteEntry => 'Διαγραφή καταχώρισης';

  @override
  String get healthDeleteTitle => 'Διαγραφή αυτής της καταχώρισης;';

  @override
  String get healthDeleteMessage =>
      'Θα διαγραφεί από τον διακομιστή σας. Αυτή η ενέργεια δεν αναιρείται.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Διαγράφεται από τον διακομιστή σας, όχι όμως από την πηγή «$source». Αυτή η ενέργεια δεν αναιρείται.';
  }

  @override
  String get healthDelete => 'Διαγραφή';

  @override
  String get healthDay => 'Ημέρα';

  @override
  String get healthWokeUpOn => 'Ημέρα αφύπνισης';

  @override
  String get healthEmptyMessage =>
      'Προσθέστε την πρώτη σας καταχώριση ή εισαγάγετε όσα υπάρχουν ήδη στο τηλέφωνό σας.';

  @override
  String healthSaveValue(String value) {
    return 'Αποθήκευση $value';
  }

  @override
  String get healthFieldRequired => 'Εισαγάγετε μια τιμή.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Εισαγάγετε μια τιμή από $lowest έως $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Αποθηκεύεται ως δική σας καταχώριση. Το Endurain τη χρησιμοποιεί τότε αντί για την πηγή «$source», εκτός αν βάλετε την πηγή «$source» πρώτη στη σειρά των πηγών σας.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value έως τώρα, πηγή: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Σωματικό νερό';

  @override
  String get healthMuscleMass => 'Μυϊκή μάζα';

  @override
  String get healthBoneMass => 'Οστική μάζα';

  @override
  String get healthFellAsleep => 'Ώρα ύπνου';

  @override
  String get healthWokeUp => 'Ώρα αφύπνισης';

  @override
  String get healthTimeAsleep => 'Διάρκεια ύπνου';

  @override
  String get healthHours => 'Ώρες';

  @override
  String get healthMinutes => 'Λεπτά';

  @override
  String get healthSleepTooLong =>
      'Αυτή η διάρκεια ξεπερνά τη διάρκεια της νύχτας.';

  @override
  String get healthStagesTooLong =>
      'Ο βαθύς, ο ελαφρύς και ο ύπνος REM μαζί ξεπερνούν τη διάρκεια ύπνου.';

  @override
  String get healthNotSet => 'Δεν ορίστηκε';

  @override
  String get healthDateTime => 'Ημερομηνία και ώρα';

  @override
  String get healthStoolType => 'Τύπος κοπράνων Bristol';

  @override
  String get healthBristol1 => '1. Ξεχωριστοί σκληροί σβώλοι';

  @override
  String get healthBristol2 => '2. Σαν λουκάνικο με σβώλους';

  @override
  String get healthBristol3 => '3. Σαν λουκάνικο με ρωγμές';

  @override
  String get healthBristol4 => '4. Σαν λουκάνικο, λεία και μαλακά';

  @override
  String get healthBristol5 => '5. Μαλακά κομμάτια με σαφή όρια';

  @override
  String get healthBristol6 => '6. Πολτώδη, με ακανόνιστα όρια';

  @override
  String get healthBristol7 => '7. Υδαρή';

  @override
  String get healthStoolColor => 'Χρώμα';

  @override
  String get healthNotes => 'Σημειώσεις';

  @override
  String get healthStartFast => 'Έναρξη νηστείας';

  @override
  String get healthEditFast => 'Επεξεργασία νηστείας';

  @override
  String get healthFastType => 'Τύπος νηστείας';

  @override
  String get healthFastStart => 'Έναρξη';

  @override
  String get healthFastEnd => 'Λήξη';

  @override
  String get healthFastResult => 'Αποτέλεσμα';

  @override
  String get healthFastEndBeforeStart =>
      'Η λήξη πρέπει να είναι μετά την έναρξη.';

  @override
  String get healthCompleteFast => 'Ολοκλήρωση νηστείας';

  @override
  String get healthBreakFast => 'Πρόωρος τερματισμός';

  @override
  String get healthBreakFastTitle => 'Πρόωρος τερματισμός αυτής της νηστείας;';

  @override
  String get healthBreakFastMessage =>
      'Τερματίζεται τώρα και αποθηκεύεται ως νηστεία που διακόπηκε.';

  @override
  String get healthCancelFast => 'Ακύρωση νηστείας';

  @override
  String get healthCancelFastTitle => 'Ακύρωση αυτής της νηστείας;';

  @override
  String get healthCancelFastMessage =>
      'Τερματίζεται τώρα και αποθηκεύεται ως ακυρωμένη νηστεία.';

  @override
  String get healthKeepFasting => 'Συνέχιση νηστείας';

  @override
  String get healthSetTarget => 'Ορισμός στόχου';

  @override
  String healthTargetTitle(String metric) {
    return 'Στόχος: $metric';
  }

  @override
  String get healthTargetPerDay => 'Ανά ημέρα';

  @override
  String get healthTargetHint => 'Αφήστε το κενό για να μην υπάρχει στόχος.';

  @override
  String get healthUsed => 'Σε χρήση';

  @override
  String get healthDaySourcesNote =>
      'Το Endurain χρησιμοποιεί την πρώτη πηγή στη σειρά σας που έχει τιμή.';

  @override
  String get healthChangeOrder => 'Αλλαγή σειράς των πηγών';

  @override
  String get healthSources => 'Πηγές';

  @override
  String get healthSourcesSubtitle =>
      'Από πού προέρχονται τα δεδομένα σας και τι χρησιμοποιείται πρώτα';

  @override
  String get healthSourcesOrderNote =>
      'Όταν μια ημέρα έχει πολλές τιμές, χρησιμοποιείται η πρώτη πηγή εδώ που έχει τιμή. Αυτό ισχύει και για προηγούμενες ημέρες.';

  @override
  String get healthSaveOrder => 'Αποθήκευση σειράς';

  @override
  String get healthOrderSaved => 'Η σειρά αποθηκεύτηκε.';

  @override
  String get healthYourSources => 'Οι πηγές σας';

  @override
  String healthSourceSince(String date) {
    return 'Από: $date';
  }

  @override
  String get healthRenameSource => 'Μετονομασία πηγής';

  @override
  String get healthSourceName => 'Όνομα';

  @override
  String get healthSourceNameHint =>
      'Αφήστε το κενό για να χρησιμοποιηθεί το όνομα της ίδιας της εφαρμογής.';

  @override
  String get sensorsTitle => 'Αισθητήρες';

  @override
  String get sensorsSettingsSubtitle =>
      'Μετρητές καρδιακών παλμών και άλλοι εξωτερικοί αισθητήρες';

  @override
  String get sensorsHeartRateSection => 'Καρδιακός ρυθμός';

  @override
  String get sensorsHeartRateHelp =>
      'Συζεύξτε έναν μετρητή καρδιακών παλμών Bluetooth για να βλέπετε τον καρδιακό σας ρυθμό σε πραγματικό χρόνο.';

  @override
  String get sensorsBluetoothOff =>
      'Το Bluetooth είναι απενεργοποιημένο. Ενεργοποιήστε το για να συνδέσετε έναν αισθητήρα.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Επιτρέψτε την πρόσβαση στο Bluetooth για να συνδέσετε έναν αισθητήρα.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Αυτή η συσκευή δεν υποστηρίζει Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Αναζήτηση αισθητήρων';

  @override
  String get sensorsScanning => 'Αναζήτηση…';

  @override
  String get sensorsStopScan => 'Διακοπή';

  @override
  String get sensorsNoDevices =>
      'Δεν βρέθηκαν ακόμη αισθητήρες καρδιακών παλμών.';

  @override
  String get sensorsAvailableSection => 'Διαθέσιμοι αισθητήρες';

  @override
  String get sensorsSavedSection => 'Αποθηκευμένος αισθητήρας';

  @override
  String get sensorsConnect => 'Σύνδεση';

  @override
  String get sensorsConnecting => 'Σύνδεση…';

  @override
  String get sensorsConnected => 'Συνδέθηκε';

  @override
  String get sensorsDisconnect => 'Αποσύνδεση';

  @override
  String get sensorsForget => 'Κατάργηση';

  @override
  String get sensorsConnectionFailed => 'Η σύνδεση απέτυχε. Δοκιμάστε ξανά.';

  @override
  String get sensorsPermissionRequired =>
      'Απαιτείται άδεια Bluetooth για την εύρεση αισθητήρων.';

  @override
  String get sensorsUnknownDevice => 'Άγνωστος αισθητήρας';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Ισχύς';

  @override
  String get sensorsPowerHelp =>
      'Συζεύξτε έναν μετρητή ισχύος Bluetooth για να βλέπετε την ισχύ σας σε πραγματικό χρόνο.';

  @override
  String get sensorsNoPowerDevices => 'Δεν βρέθηκαν ακόμη μετρητές ισχύος.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Καντένς';

  @override
  String get sensorsCadenceHelp =>
      'Συζεύξτε έναν αισθητήρα καντένς Bluetooth για να βλέπετε την καντένς σας σε πραγματικό χρόνο.';

  @override
  String get sensorsNoCadenceDevices =>
      'Δεν βρέθηκαν ακόμη αισθητήρες καντένς.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Απομακρυσμένη αναφορά καταρρεύσεων';

  @override
  String get diagnosticsRemoteEnable => 'Αποστολή αναφορών κατάρρευσης';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Στείλτε αναφορές κατάρρευσης και σφαλμάτων σε έναν διακομιστή διαγνωστικών. Είναι ανεξάρτητο από τα τοπικά διαγνωστικά· μπορείτε να ενεργοποιήσετε και τα δύο, ένα ή κανένα.';

  @override
  String get diagnosticsRemoteActive => 'Οι αναφορές κατάρρευσης αποστέλλονται';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Η απομακρυσμένη αναφορά καταρρεύσεων δεν είναι διαθέσιμη σε αυτήν την έκδοση.';

  @override
  String unitMeter(String value) {
    return '$value μ';
  }

  @override
  String unitKilometer(String value) {
    return '$value χλμ';
  }

  @override
  String unitFoot(String value) {
    return '$value πόδ';
  }

  @override
  String unitMile(String value) {
    return '$value μί';
  }

  @override
  String unitKilometersPerHour(String value) {
    return '$value χλμ/ώ';
  }

  @override
  String unitMilesPerHour(String value) {
    return '$value μί/ώ';
  }

  @override
  String unitMinutesPerKilometer(String value) {
    return '$value λεπ/χλμ';
  }

  @override
  String unitMinutesPerMile(String value) {
    return '$value λεπ/μί';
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
    return '$value/λ.';
  }

  @override
  String durationHoursMinutes(String hours, String minutes) {
    return '$hours ώ. $minutes λ.';
  }

  @override
  String durationHours(String hours) {
    return '$hours ώ.';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes λ.';
  }

  @override
  String get unitsTitle => 'Μονάδες';

  @override
  String get unitsSubtitle =>
      'Μονάδες απόστασης, ταχύτητας, υψομέτρου και βάρους';

  @override
  String get unitsSystemDefault => 'Σύμφωνα με την περιοχή συσκευής';

  @override
  String get unitsMetric => 'Μετρικές (χλμ, kg)';

  @override
  String get unitsImperial => 'Αυτοκρατορικές (μί, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Ο διακομιστής προσπάθησε να ανακατευθύνει σε μη ασφαλή σύνδεση. Το αίτημα αποκλείστηκε για την προστασία των διαπιστευτηρίων σας.';

  @override
  String get errorTooManyRedirects =>
      'Ο διακομιστής έκανε υπερβολικά πολλές ανακατευθύνσεις. Ελέγξτε τη διεύθυνση του διακομιστή.';

  @override
  String get audioAnnouncementsTitle => 'Φωνητικές ανακοινώσεις';

  @override
  String get audioAnnouncementsSubtitle =>
      'Φωνητικές ενημερώσεις για απόσταση, χρόνο, ρυθμό ή ταχύτητα';

  @override
  String get audioAnnouncementsMasterSwitch =>
      'Ανακοίνωση προόδου δραστηριότητας';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Εκφωνεί την απόσταση, τον χρόνο, τον ρυθμό ή την ταχύτητά σας κατά την καταγραφή';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Χαμήλωμα άλλου ήχου κατά την ομιλία';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Μειώνει προσωρινά την ένταση άλλου ήχου κατά τη διάρκεια κάθε ανακοίνωσης';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Ανακοινώσεις σε αυτές τις δραστηριότητες';

  @override
  String get audioAnnouncementsByDistance => 'Απόσταση';

  @override
  String get audioAnnouncementsByTime => 'Χρόνος';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Κάθε $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Κάθε $minutes λεπτά';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Μείωση διαστήματος';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Αύξηση διαστήματος';

  @override
  String get audioAnnouncementsPreview => 'Ακρόαση δείγματος';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Το δείγμα ανακοίνωσης δεν είναι διαθέσιμο σε αυτή τη συσκευή';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Οι αλλαγές ισχύουν από την επόμενη καταγραφή σας.';

  @override
  String get recordingViewStats => 'Στατιστικά';

  @override
  String get activitySplitCurrent => 'Τρέχον τμήμα';

  @override
  String get activitySplitLast => 'Τελευταίο τμήμα';

  @override
  String get activityLap => 'Γύρος';

  @override
  String activityLapNumber(int number) {
    return 'Γύρος $number';
  }

  @override
  String get activityLapLast => 'Τελευταίος γύρος';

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
  String get activityLapsHeading => 'Γύροι';

  @override
  String get recordingScreenSettingsTitle => 'Οθόνη καταγραφής';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Τι εμφανίζει μια καταγραφή όταν ξεκινά';

  @override
  String get recordingScreenSettingsDescription =>
      'Επιλέξτε την προβολή με την οποία ξεκινά μια νέα καταγραφή. Μπορείτε να εναλλάσσεστε ανά πάσα στιγμή μεταξύ στατιστικών και χάρτη· η εναλλαγή δεν αλλάζει αυτή τη ρύθμιση.';

  @override
  String get splitSettingsTitle => 'Τμήματα';

  @override
  String get splitSettingsSubtitle =>
      'Διάρκεια τμήματος για κάθε δραστηριότητα';

  @override
  String get splitSettingsDescription =>
      'Τα τμήματα εμφανίζονται κατά την καταγραφή και οι ανακοινώσεις εκφωνούνται στο τέλος κάθε τμήματος.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Αγαπημένες δραστηριότητες';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Οι δραστηριότητες που εμφανίζονται πρώτες';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Αυτές οι τέσσερις δραστηριότητες εμφανίζονται πρώτες όταν επιλέγετε δραστηριότητα, στην εφαρμογή και στο ρολόι σας. Οι υπόλοιπες βρίσκονται στο Περισσότερες δραστηριότητες.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Αγαπημένη $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Οι ανακοινώσεις εκφωνούνται στο τέλος κάθε τμήματος. Ορίστε τη διάρκειά του στα Τμήματα.';

  @override
  String get recordingViewMap => 'Χάρτης';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Απόσταση $distance. Χρόνος $duration. Γύρος: $lapMetric. Συνολικά: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Χωρίς ρυθμό';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value ανά χιλιόμετρο';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value ανά μίλι';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Γύρος $lap. Χρόνος $duration. Απόσταση $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Συνδεθείτε ξανά για να εισαγάγετε τα δεδομένα υγείας σας.';

  @override
  String get errorHealthDataImportFailed =>
      'Δεν ήταν δυνατή η εισαγωγή των δεδομένων υγείας σας. Δοκιμάστε ξανά.';

  @override
  String get errorHealthDataRefused =>
      'Ο διακομιστής δεν δέχτηκε αυτήν την τιμή.';

  @override
  String get errorHealthDataSourceLimit =>
      'Ο λογαριασμός σας έχει ήδη δεδομένα υγείας από τόσες εφαρμογές όσες δέχεται το πολύ ο διακομιστής. Δεν είναι δυνατή η εισαγωγή δεδομένων από νέα εφαρμογή.';

  @override
  String get healthDataTitle => 'Ημερήσια δεδομένα υγείας';

  @override
  String get healthDataSettingsSubtitle =>
      'Εισαγωγή βημάτων, ύπνου, βάρους και νερού';

  @override
  String healthDataSetupIntro(String store) {
    return 'Επιλέξτε τι μπορεί να διαβάζει το Endurain από το $store και να στέλνει στον διακομιστή σας. Τίποτα δεν αποστέλλεται μέχρι να ξεκινήσετε μια εισαγωγή ή να ενεργοποιήσετε την αυτόματη εισαγωγή.';
  }

  @override
  String get healthDataTotalPerDay => 'Σύνολο ανά ημέρα';

  @override
  String get healthDataSleepAndRecovery => 'Ύπνος και αποκατάσταση';

  @override
  String get healthDataSleepDescription =>
      'Στάδια, καρδιακός παλμός, παλμός ηρεμίας, HRV, οξυγόνο αίματος, αναπνοή και θερμοκρασία δέρματος κατά τη νύχτα';

  @override
  String get healthDataWeightDescription =>
      'Με το σωματικό λίπος, όταν έχει μετρηθεί';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Με το σωματικό λίπος και το σωματικό νερό, όταν έχουν μετρηθεί';

  @override
  String get healthDataHowFarBack => 'Πόσο πίσω';

  @override
  String get healthDataRange90Days => 'Τελευταίες 90 ημέρες';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Αποστέλλονται στο $server. Εδώ το Endurain δεν αλλάζει ποτέ τα δεδομένα σας στο $store.';
  }

  @override
  String get healthDataContinue => 'Συνέχεια';

  @override
  String get healthDataAutoSubtitle =>
      'Όταν ανοίγει η εφαρμογή και, αν επιτρέπεται, στο παρασκήνιο';

  @override
  String get healthDataWhatToImport => 'Τι θα εισαχθεί';

  @override
  String get healthDataNothingSelected => 'Δεν έχει επιλεγεί τίποτα';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ημέρες με βήματα',
      one: 'Ημέρα με βήματα',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Νύχτες ύπνου',
      one: 'Νύχτα ύπνου',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Μετρήσεις βάρους',
      one: 'Μέτρηση βάρους',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ημέρες με νερό',
      one: 'Ημέρα με νερό',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Δεν έχουν εισαχθεί ακόμη';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted βήματα',
      one: '$formatted βήμα',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration ύπνου';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume νερό';
  }

  @override
  String get healthDataImport => 'Εισαγωγή';

  @override
  String healthDataImportFrom(String store) {
    return 'Εισαγωγή από $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Εισαγωγή $count ημερών',
      one: 'Εισαγωγή $count ημέρας',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Εισαγωγή: $done από $total ημέρες';
  }

  @override
  String get healthDataStop => 'Διακοπή';

  @override
  String get healthDataStopping => 'Γίνεται διακοπή…';

  @override
  String get healthDataUpToDate => 'Ενημερωμένα';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Τελευταία εισαγωγή: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Η τελευταία εισαγωγή δεν ολοκληρώθηκε';

  @override
  String get healthDataNoneFound =>
      'Δεν βρέθηκαν δεδομένα υγείας για αυτές τις ημέρες.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Η πρόσβαση του Endurain μπορεί να είναι απενεργοποιημένη. Το iOS δεν ενημερώνει τις εφαρμογές όταν συμβαίνει αυτό.';

  @override
  String get healthDataHowToChangeIos =>
      'Ανοίξτε την εφαρμογή Υγεία, πατήστε τη φωτογραφία του προφίλ σας, έπειτα Εφαρμογές και Υπηρεσίες και επιλέξτε Endurain. Ενεργοποιήστε τα δεδομένα που θέλετε να εισαγάγετε.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Δεν επιτρέπονται στο Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Το Health Connect κοινοποιεί παλαιότερες ημέρες μόνο αν επιτρέψετε την «Πρόσβαση σε προηγούμενα δεδομένα».';

  @override
  String get healthDataHistoryLimitIos =>
      'Οι παλαιότερες ημέρες δεν εμφανίζονται, επειδή το Endurain μπορεί να διαβάζει μόνο το πρόσφατο ιστορικό σας στην Υγεία. Για να τις εισαγάγετε, ανοίξτε την εφαρμογή Υγεία, πατήστε τη φωτογραφία του προφίλ σας, έπειτα Εφαρμογές και Υπηρεσίες, επιλέξτε Endurain και επιτρέψτε του να διαβάζει όλο το ιστορικό σας.';

  @override
  String healthDataServerLimit(String date) {
    return 'Ο διακομιστής σας δέχεται δεδομένα υγείας από $date και μετά.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Ημέρες από $date. Η εισαγωγή καλύπτει ολόκληρη την περίοδο.';
  }

  @override
  String get healthDataImportedEmpty => 'Δεν έχει εισαχθεί τίποτα ακόμη.';

  @override
  String get healthDataInstallDescription =>
      'Για την εισαγωγή δεδομένων υγείας απαιτείται το Health Connect. Εγκαταστήστε ή ενημερώστε το για να συνεχίσετε.';

  @override
  String get healthDataSignInTitle => 'Συνδεθείτε ξανά για εισαγωγή';

  @override
  String get healthDataSignInMessage =>
      'Ο διακομιστής σας πρέπει να γνωρίζει ποια εφαρμογή στέλνει αυτά τα δεδομένα. Συνδεθήκατε προτού το Endurain αρχίσει να του το δηλώνει.';

  @override
  String get healthDataSignInKeepsData =>
      'Οι καταγραφές και οι ρυθμίσεις σας παραμένουν σε αυτό το τηλέφωνο.';

  @override
  String get healthDataSignInButton => 'Νέα σύνδεση';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from έως $to';
  }

  @override
  String get healthDataSkinTemperatureChange =>
      'Μεταβολή θερμοκρασίας δέρματος';
}
