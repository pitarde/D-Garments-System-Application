// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Filipino Pilipino (`fil`).
class AppLocalizationsFil extends AppLocalizations {
  AppLocalizationsFil([String locale = 'fil']) : super(locale);

  @override
  String get appTitle => 'Dina\'s Garments';

  @override
  String get appFullName => 'Sistema ng Bayad-Kada-Piraso ng Dina\'s Garments';

  @override
  String get tagline => 'Malinaw na bayad sa bawat piraso.';

  @override
  String get languageLabel => 'Wika';

  @override
  String get english => 'English';

  @override
  String get filipino => 'Filipino';

  @override
  String get cancel => 'Kanselahin';

  @override
  String get retry => 'Subukang muli';

  @override
  String get refresh => 'I-refresh';

  @override
  String get backToStart => 'Bumalik sa simula';

  @override
  String get getStarted => 'Magsimula';

  @override
  String get back => 'Bumalik';

  @override
  String get backToLogin => 'Bumalik sa pag-log in';

  @override
  String get loginSubtitle =>
      'Ilagay ang iyong rehistradong Gmail at password.';

  @override
  String get signInWithGoogle => 'Mag-sign in gamit ang Google';

  @override
  String get signUp => 'Mag-sign up';

  @override
  String get checkRequestStatus => 'Tingnan ang aking kahilingan';

  @override
  String get needHelp => 'Kailangan ng tulong? Magtanong kay Dina.';

  @override
  String get signupTitle => 'Humiling ng account';

  @override
  String get signupSubtitle => 'Susuriin ng Super Admin ang iyong kahilingan.';

  @override
  String get fullNameLabel => 'Buong pangalan';

  @override
  String get fullNameHint => 'hal. Maria Reyes';

  @override
  String get gmailLabel => 'Gmail address';

  @override
  String get gmailHint => 'pangalan@gmail.com';

  @override
  String get mobileLabel => 'Numero ng cellphone';

  @override
  String get mobileHint => 'hal. 0917 123 4567';

  @override
  String get addressLabel => 'Tirahan';

  @override
  String get workerTypeLabel => 'Saan ka nagtatrabaho?';

  @override
  String get workerInside => 'Sa loob';

  @override
  String get workerOutside => 'Sa labas';

  @override
  String get jobRoleLabel => 'Trabaho';

  @override
  String get chooseOption => 'Pumili…';

  @override
  String get submitRequest => 'Ipadala ang kahilingan';

  @override
  String get alreadyHaveAccount => 'May account na?';

  @override
  String get fieldRequired => 'Pakisagutan ito.';

  @override
  String get nameInvalid =>
      'Ilagay ang buong pangalan (hindi bababa sa 2 letra).';

  @override
  String get gmailInvalid =>
      'Maglagay ng Gmail address, hal. pangalan@gmail.com.';

  @override
  String get mobileInvalid =>
      'Maglagay ng 11 numero na nagsisimula sa 09, hal. 0917 123 4567.';

  @override
  String get addressInvalid => 'Ilagay ang tirahan (hindi bababa sa 3 titik).';

  @override
  String get jobRolesLoadFailed =>
      'Hindi makuha ang listahan ng trabaho. Tingnan ang internet at subukang muli.';

  @override
  String get errorNoInternet =>
      'Walang internet. Tingnan ang koneksyon at subukang muli.';

  @override
  String get errorGeneric => 'May nangyaring mali. Pakisubukang muli.';

  @override
  String get updateCheck => 'Tingnan kung may update';

  @override
  String get updateChecking => 'Tinitingnan kung may bagong bersyon';

  @override
  String updateNone(String version) {
    return 'Nasa iyo na ang pinakabagong bersyon ($version).';
  }

  @override
  String get updateNewTitle => 'May bagong bersyon';

  @override
  String get updateNewVersion => 'Bagong bersyon';

  @override
  String get updateYourVersion => 'Iyong bersyon';

  @override
  String get updateWhatsNew => 'Ano ang bago';

  @override
  String get updateHow =>
      'Ida-download ito ng app habang nagtatrabaho ka. Kapag handa na, pindutin ang I-update: magsasara ang app, i-install ito, at buksan mo itong muli.';

  @override
  String get updateDownload => 'I-download';

  @override
  String get updateLater => 'Mamaya na';

  @override
  String get updateFailed =>
      'Hindi masuri ngayon kung may bagong bersyon. Subukan muli mamaya.';

  @override
  String get errNotAccepted => 'Hindi ito na-save. Sabihin ito kay Dina.';

  @override
  String get tooManySignups =>
      'Masyadong maraming hiling sa pag-sign up ngayon. Subukan muli pagkalipas ng isang oras.';

  @override
  String get deactivatedBadge => 'Naka-deactivate';

  @override
  String get deactivatedNote =>
      'Naka-deactivate ang account na ito. Puwede mo pa ring bayaran ang naghihintay.';

  @override
  String lineNotSaved(String line) {
    return 'Hindi na-save: $line. Sabihin kay Dina para maidagdag niya.';
  }

  @override
  String get errorAlreadyRegistered =>
      'May account na ang Gmail na ito. Mag-sign in gamit ang password nito o ang Google.';

  @override
  String get errorRequestPending =>
      'May kahilingan na para sa Gmail na ito na naghihintay ng pagsusuri.';

  @override
  String get errorRequestDeclined =>
      'Kailangang burahin muna ng Super Admin ang tinanggihang kahilingan bago ka muling mag-apply.';

  @override
  String get requestSentTitle => 'Naipadala ang kahilingan';

  @override
  String get requestSentBody =>
      'Susuriin ng Super Admin ang iyong detalye. Mag-e-email kami kapag handa na ang iyong account. Tingnan din ang Spam folder.';

  @override
  String get requestStatusTitle => 'Kahilingan sa pag-sign up';

  @override
  String get statusPending => 'Naghihintay';

  @override
  String get statusApproved => 'Aprubado';

  @override
  String get statusDeclined => 'Tinanggihan';

  @override
  String get requestPendingBody =>
      'Naghihintay pa ng pagsusuri ang iyong kahilingan. Tingnan muli mamaya.';

  @override
  String get requestApprovedBody =>
      'Handa na ang iyong account. Mag-sign in gamit ang Google sa Gmail na ito, saka gumawa ng sarili mong password.';

  @override
  String get requestDeclinedBody =>
      'Tinanggihan ang iyong kahilingan. Basahin ang dahilan sa ibaba. Maaari kang mag-apply muli kapag binura na ng Super Admin ang kahilingang ito.';

  @override
  String get declineReasonLabel => 'Dahilan';

  @override
  String get requestDeletedBody =>
      'Binura na ang kahilingang ito. Maaari kang magpadala ng bagong kahilingan.';

  @override
  String submittedOn(String date) {
    return 'Ipinadala $date';
  }

  @override
  String get newRequest => 'Magpadala ng bagong kahilingan';

  @override
  String get recentAccounts => 'Mga account na ginamit sa teleponong ito';

  @override
  String get recentAccountHint =>
      'Pindutin ang account para mailagay ang Gmail nito, saka ilagay ang password o gamitin ang Google.';

  @override
  String get removeRecent => 'Alisin sa listahan';

  @override
  String get notRegisteredError =>
      'Hindi naka-rehistro ang account na ito. Magpadala muna ng sign-up request, o piliin ang iyong rehistradong Gmail.';

  @override
  String get inactiveError =>
      'Naka-deactivate ang account na ito. Humingi ng tulong sa Super Admin.';

  @override
  String get autoLoggedOut =>
      'Na-log out ka dahil hindi nagamit ang app nang 15 araw. Pakisign in muli.';

  @override
  String get googleNotConfigured =>
      'Hindi pa naka-set up ang Google sign-in sa bersyong ito.';

  @override
  String get signInCanceled => 'Kinansela ang pag-sign in.';

  @override
  String homeHello(String name) {
    return 'Kumusta, $name';
  }

  @override
  String get roleEmployee => 'Manggagawa';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get employeeHomeBody =>
      'Lalabas dito ang iyong trabaho, output at kita sa mga susunod na update.';

  @override
  String get adminHomeBody =>
      'Lalabas dito ang pagsusuri, payroll at mga gamit sa produksyon sa mga susunod na update.';

  @override
  String signedInAs(String email) {
    return 'Naka-sign in bilang $email';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navProfile => 'Profile';

  @override
  String get logout => 'Mag-log out';

  @override
  String get logoutConfirmTitle => 'Mag-log out?';

  @override
  String get logoutConfirmBody => 'Babalik ka sa login screen.';

  @override
  String get profileTitle => 'Aking profile';

  @override
  String get nameLabel => 'Pangalan';

  @override
  String get roleLabel => 'Tungkulin';

  @override
  String get paymentMethodLabel => 'Paraan ng bayad';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentGcash => 'GCash';

  @override
  String get gcashLabel => 'Numero ng GCash';

  @override
  String get gcashHint => 'hal. 0917 123 4567';

  @override
  String get gcashRequired => 'Ilagay ang numero ng GCash, o piliin ang Cash.';

  @override
  String get saveChanges => 'I-save ang mga pagbabago';

  @override
  String get profileSaved => 'Na-save ang mga pagbabago.';

  @override
  String get serverChecking => 'Sinusuri ang koneksyon sa server…';

  @override
  String get serverOnline => 'Nakakonekta sa server';

  @override
  String get serverOffline => 'Walang koneksyon sa server';

  @override
  String get serverNotConfigured =>
      'Hindi pa naka-set up ang server (walang env.json)';

  @override
  String get ok => 'OK';

  @override
  String get signInProblemTitle => 'Hindi maka-sign in';

  @override
  String get signedOutTitle => 'Na-log out ka';

  @override
  String get or => 'o';

  @override
  String get noAccountYet => 'Wala ka pang account?';

  @override
  String get emailLabel => 'Email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Ipakita ang password';

  @override
  String get hidePassword => 'Itago ang password';

  @override
  String get useSavedLogin => 'Gumamit ng naka-save na login';

  @override
  String get forgotPassword => 'Nakalimutan ang password?';

  @override
  String get login => 'Mag-log in';

  @override
  String get orContinueWith => 'o magpatuloy gamit ang';

  @override
  String get passwordRequired => 'Ilagay ang iyong password.';

  @override
  String get wrongLogin =>
      'Mali ang email o password. Wala pang password? Pindutin ang Nakalimutan ang password para gumawa, o gamitin ang Google.';

  @override
  String get tooManyTries =>
      'Masyadong maraming subok. Maghintay ng ilang minuto, saka subukan muli.';

  @override
  String get codeInvalid =>
      'Mali o expired na ang code. Magpadala ng bagong code.';

  @override
  String get weakPassword =>
      'Hindi sumusunod ang password sa mga patakaran sa ibaba.';

  @override
  String get resetTitle => 'I-reset ang iyong password';

  @override
  String get resetSubtitle => 'Dito mo rin magagawa ang una mong password.';

  @override
  String get resetEmailBody =>
      'Ilagay ang iyong rehistradong Gmail address. Kung may account ito, padadalhan ka namin ng code sa email.';

  @override
  String get sendCode => 'Ipadala ang code';

  @override
  String codeSent(String email) {
    return 'Kung may account ang $email, may code na ipinadala dito. Tingnan ang inbox at ang Spam folder.';
  }

  @override
  String get codeLabel => 'Code mula sa email';

  @override
  String get codeRequired => 'Ilagay ang code mula sa email.';

  @override
  String get newPasswordLabel => 'Bagong password';

  @override
  String get confirmPasswordLabel => 'I-type muli ang bagong password';

  @override
  String get passwordsDontMatch => 'Hindi magkapareho ang mga password.';

  @override
  String get ruleLength => 'Hindi bababa sa 12 character';

  @override
  String get ruleCapital => 'Hindi bababa sa 1 malaking titik';

  @override
  String get ruleSpecial =>
      'Hindi bababa sa 1 espesyal na character (hal. ! @ # ?)';

  @override
  String get savePasswordAndSignIn => 'I-save ang password at mag-sign in';

  @override
  String get sendNewCode => 'Magpadala ng bagong code';

  @override
  String get useDifferentEmail => 'Gumamit ng ibang Gmail';

  @override
  String get codeResent => 'May bagong code na ipinadala.';

  @override
  String get signIn => 'Mag-sign in';

  @override
  String get changePasswordTitle => 'Palitan ang password';

  @override
  String get mustChangeTitle => 'Gumawa ng sarili mong password';

  @override
  String get mustChangeBody =>
      'Magagamit mo ito kasama ng iyong Gmail sa susunod mong pag-log in.';

  @override
  String get saveMyPassword => 'I-save ang aking password';

  @override
  String get passwordChangedDone => 'Napalitan ang iyong password.';

  @override
  String get oldPasswordLabel => 'Kasalukuyang password';

  @override
  String get wrongOldPassword =>
      'Mali ang kasalukuyang password. Walang binago.';

  @override
  String get samePassword => 'Pumili ng bagong password na iba sa luma.';

  @override
  String get forgotOldPassword => 'Nakalimutan ang password?';

  @override
  String get oldPasswordRequired => 'I-type ang iyong kasalukuyang password.';

  @override
  String get logoutOfflineTitle => 'Walang internet – naka-sign in ka pa rin';

  @override
  String get logoutOfflineBody =>
      'Kailangan ng internet para mag-log out, para walang mawala sa phone na ito. Kumonekta sa Wi-Fi o mobile data, saka pindutin muli ang Log out.';

  @override
  String get navRecordInput => 'Itala ang Gawa';

  @override
  String get navYourOutput => 'Iyong Output';

  @override
  String get recordSubtitle =>
      'Mag-time in, itala ang natapos mong gawa, saka mag-time out para i-save ang araw mo.';

  @override
  String todayDate(String date) {
    return 'Ngayon · $date';
  }

  @override
  String get notTimedIn => 'Hindi pa naka-time in';

  @override
  String get notTimedInHelp => 'Mag-time in pagsimula mo ng trabaho.';

  @override
  String get recordingToday => 'Nagtatala ngayon';

  @override
  String get statusNotStarted => 'Hindi pa nagsisimula';

  @override
  String get statusRecording => 'Nagtatala';

  @override
  String get statusAwaitingDina => 'Hinihintay si Dina';

  @override
  String timedInAt(String time) {
    return 'Time in · $time';
  }

  @override
  String timeInOut(String start, String end) {
    return 'Time in $start · Time out $end';
  }

  @override
  String get timeIn => 'Mag-time in';

  @override
  String get timeOutSubmit => 'Mag-time out';

  @override
  String get addOutput => 'Magdagdag ng output';

  @override
  String get editOutput => 'Baguhin ang output';

  @override
  String get editEntry => 'Baguhin';

  @override
  String get todaysOutput => 'Output ngayong araw';

  @override
  String entryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entry',
      one: '$count entry',
      zero: 'Walang entry',
    );
    return '$_temp0';
  }

  @override
  String get noOutputYet =>
      'Wala pang naitalang output. Idagdag ang gawa mo pagkatapos mo ito.';

  @override
  String piecesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piraso',
      one: '$count piraso',
    );
    return '$_temp0';
  }

  @override
  String get styleLabel => 'Estilo';

  @override
  String get operationLabel => 'Operasyon';

  @override
  String get piecesLabel => 'Natapos na piraso';

  @override
  String get piecesHint => 'Ilagay ang bilang';

  @override
  String get piecesInvalid => 'Maglagay ng buong bilang na higit sa 0.';

  @override
  String get chooseStyle => 'Pumili ng estilo';

  @override
  String get chooseOperation => 'Pumili ng operasyon';

  @override
  String get chooseStyleFirst => 'Pumili muna ng estilo';

  @override
  String get saveOutput => 'I-save ang output';

  @override
  String get deleteEntry => 'Burahin ang entry';

  @override
  String get deleteEntryTitle => 'Burahin ang entry na ito?';

  @override
  String deleteEntryBody(String operation, String pieces) {
    return 'Aalisin sa araw na ito ang $operation · $pieces.';
  }

  @override
  String get pickerNoMatch => 'Walang tumugma sa hinanap mo.';

  @override
  String get pickerNoOperations =>
      'Wala pang operasyon ang estilong ito. Sabihan si Dina na idagdag ang mga ito.';

  @override
  String get timeOutTitle => 'Mag-time out na ngayong araw?';

  @override
  String get timeOutBody =>
      'Mase-save ang mga entry mo sa iyong talaan. Hindi mo na ito mababago, at hindi ka na makakapag-time in ulit ngayong araw.';

  @override
  String get keepWorking => 'Magpatuloy';

  @override
  String get zeroTitle => 'Mag-time out nang walang output?';

  @override
  String get zeroBody =>
      'Wala kang naitalang piraso ngayon. Sabihin kay Dina kung bakit.';

  @override
  String get zeroReasonLabel => 'Dahilan';

  @override
  String get zeroReasonHint => 'Halimbawa: walang handang gupit na piraso';

  @override
  String get zeroReasonRequired => 'Maglagay ng dahilan bago mag-time out.';

  @override
  String get submitFailed =>
      'Hindi na-save. Tingnan ang internet, saka pindutin ulit ang Mag-time out. Nakatabi ang mga entry mo.';

  @override
  String get daySubmitted => 'Naitala na ang araw';

  @override
  String get todayPaidNote =>
      'Bayad na ang output mo ngayong araw. Makikita mo ito sa Kasaysayan.';

  @override
  String get dayPaidHint => 'Puwede kang mag-time in ulit bukas.';

  @override
  String get daySubmittedHint =>
      'Puwede kang mag-time in ulit bukas. Nasa Iyong Output ang araw na ito.';

  @override
  String get sampleDataNote =>
      'Sample na datos para subukan ang disenyo: wala pang nase-save, at hindi pa pinal ang mga presyo.';

  @override
  String thisWeek(String range) {
    return 'Ngayong linggo · $range';
  }

  @override
  String get estimatedLabel => 'Tantiya';

  @override
  String get colPieces => 'Piraso';

  @override
  String get colRate => 'Presyo';

  @override
  String get colAmount => 'Halaga';

  @override
  String get totalLabel => 'Kabuuan';

  @override
  String get ratePending => 'Pending';

  @override
  String get ratePendingNote =>
      'May mga operasyong wala pang presyo, kaya hindi pa kasama sa kabuuan.';

  @override
  String correctedFrom(String was, String now) {
    return 'Binago: $was naging $now';
  }

  @override
  String zeroDayNote(String reason) {
    return 'Walang naitalang piraso. Dahilan: $reason';
  }

  @override
  String get noDaysYet =>
      'Wala pang naitalang araw. Mag-time in sa Itala ang Gawa para magsimula.';

  @override
  String dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count araw',
      one: '$count araw',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'Lahat';

  @override
  String get noDaysForFilter => 'Walang araw sa status na ito';

  @override
  String openDayDetails(String date) {
    return 'Buksan ang detalye ng $date';
  }

  @override
  String get closeLabel => 'Isara';

  @override
  String get submitShort => 'Ipasa';

  @override
  String get statusRecorded => 'Naitala';

  @override
  String get statusPaid => 'Bayad na';

  @override
  String get paidLabel => 'Bayad na';

  @override
  String get unpaidLabel => 'Hindi pa bayad';

  @override
  String get requestPayment => 'Humingi ng bayad';

  @override
  String get requestTitle => 'Humingi ng bayad?';

  @override
  String get requestBody =>
      'Ipapadala ang mga araw na ito kay Dina para suriin. Hindi na makakansela ang hiling kapag naipadala na.';

  @override
  String get nothingToRequest =>
      'Wala pang mahihiling. Mag-record muna ng gawa at mag-time out.';

  @override
  String get todayNotIncluded =>
      'Hindi kasama ang ngayong araw hangga\'t hindi ka nagta-time out.';

  @override
  String get waitForPayment =>
      'Makakahiling ka ulit kapag nabayaran na ito ni Dina.';

  @override
  String get requestFailed =>
      'Hindi naipadala. Tingnan ang internet at subukang muli.';

  @override
  String get paidHistory => 'Mga nabayaran';

  @override
  String get noPaymentsYet => 'Wala pang bayad.';

  @override
  String paidOn(String date) {
    return 'Binayaran $date';
  }

  @override
  String get requestTotal => 'Kabuuan';

  @override
  String get noteLabel => 'Paalala';

  @override
  String get daysIncluded => 'Mga araw na kasama';

  @override
  String get sampleTools =>
      'Pansubok – sample lang, aalisin kapag nakakonekta na ang app:';

  @override
  String get sampleDinaCorrects => 'Itatama ni Dina ang isang bilang';

  @override
  String get sampleDinaPays => 'Magbabayad si Dina';

  @override
  String seeAllPaid(int count) {
    return 'Tingnan lahat ($count)';
  }

  @override
  String get navHistory => 'Kasaysayan';

  @override
  String historySubtitle(int days) {
    return 'Ang mga ibinayad ni Dina sa nakaraang $days araw, pinakabago muna.';
  }

  @override
  String get navRequests => 'Kahilingan';

  @override
  String get navEmployees => 'Empleyado';

  @override
  String get adminHomeSubtitle => 'Mga dapat mong asikasuhin ngayon.';

  @override
  String get requestsWaiting => 'Naghihintay ng bayad';

  @override
  String pricedSoFar(String amount) {
    return '$amount na may presyo sa ngayon';
  }

  @override
  String get todayRecording => 'Nagtatala';

  @override
  String get todayTimedOut => 'Nag-time out';

  @override
  String get todayNotIn => 'Hindi pa nag-time in';

  @override
  String get warningsTitle => 'Babala';

  @override
  String ratePendingWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hiling ang may',
      one: '$count hiling ang may',
    );
    return '$_temp0 linyang walang presyo. Hindi ito mababayaran hangga\'t hindi naglalagay ng presyo ang Super Admin.';
  }

  @override
  String zeroDaysWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count araw',
      one: '$count araw',
    );
    return '$_temp0 na walang output (may dahilan) sa mga naghihintay na hiling.';
  }

  @override
  String get noWarnings => 'Walang kailangang asikasuhin.';

  @override
  String get requestsTitle => 'Mga hiling na bayad';

  @override
  String get requestsSubtitle =>
      'Suriin ang output bago magbayad. Pinakaluma muna.';

  @override
  String get filterAwaiting => 'Naghihintay';

  @override
  String get searchEmployee => 'Maghanap ng empleyado';

  @override
  String get noRequestsWaiting => 'Walang naghihintay na hiling.';

  @override
  String ratePendingCount(int count) {
    return '$count walang presyo';
  }

  @override
  String adjustedBy(String name) {
    return 'Inayos ni $name';
  }

  @override
  String get reviewerLabel => 'Sumusuri';

  @override
  String get nobodyYet => 'Wala pa';

  @override
  String get requestTotalLabel => 'Kabuuan ng hiling';

  @override
  String paidLine(String amount, String date) {
    return 'Binayaran $amount · $date';
  }

  @override
  String adjustedNote(String date, String amount) {
    return 'Inayos $date · dati ay $amount';
  }

  @override
  String ratePendingBlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linya ang',
      one: '$count linya ang',
    );
    return '$_temp0 walang presyo. Ipalagay muna ito sa Super Admin bago magbayad.';
  }

  @override
  String otherReviewing(String name) {
    return 'Sinusuri ni $name ang hiling na ito. Puwede mong tingnan pero hindi mo ito mababago o mababayaran.';
  }

  @override
  String get daysInRequest => 'Mga araw sa hiling na ito';

  @override
  String get markAsPaid => 'Markahan bilang bayad';

  @override
  String get pricedForDay => 'May presyong output sa araw na ito';

  @override
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linya',
      one: '$count linya',
    );
    return '$_temp0';
  }

  @override
  String get operationsRecorded => 'Mga naitalang operasyon';

  @override
  String lineActions(String operation) {
    return 'Mga aksyon para sa $operation';
  }

  @override
  String get deleteLine => 'Burahin';

  @override
  String get addMissingLine => 'Magdagdag';

  @override
  String get lineFormNote => 'Makikita ito ng empleyado at aabisuhan siya.';

  @override
  String get deleteLineTitle => 'Burahin ang linyang ito?';

  @override
  String deleteLineBody(String line) {
    return 'Tatanggalin ang $line. Makikita ito ng empleyado.';
  }

  @override
  String get addedInReview => 'Idinagdag sa pagsusuri';

  @override
  String changedFromLine(String what) {
    return 'Binago mula sa $what';
  }

  @override
  String removedLine(String what) {
    return 'Tinanggal: $what';
  }

  @override
  String get noRateForPaid =>
      'Walang presyo ang linyang ito. Ipalagay muna ito sa Super Admin bago baguhin ang nabayarang hiling.';

  @override
  String get notYourRequest => 'Ibang admin ang sumusuri sa hiling na ito.';

  @override
  String get markPaidTitle => 'Markahan bilang bayad ang hiling?';

  @override
  String markPaidBody(String amount, String name) {
    return 'Buong bayad na $amount para kay $name. Ang petsa ngayon ang itatalang petsa ng bayad. Hindi na ito maibabalik.';
  }

  @override
  String get noteOptional => 'Paalala (hindi kailangan)';

  @override
  String get noteHint => 'hal. GCash reference';

  @override
  String paidSuccess(String amount, String name) {
    return 'Nabayaran si $name ng $amount.';
  }

  @override
  String get payFailed =>
      'Hindi na-save. Tingnan ang internet at subukang muli. Walang nabayaran nang dalawang beses.';

  @override
  String get employeesSubtitle =>
      'Hanapin ang empleyado at tingnan ang tala niya.';

  @override
  String get searchName => 'Maghanap ng pangalan';

  @override
  String get allJobRoles => 'Lahat ng trabaho';

  @override
  String get noEmployeesMatch => 'Walang empleyadong tumugma sa mga filter.';

  @override
  String get requestWaitingBadge => 'May hiling';

  @override
  String get profileReadOnly => 'Basahin lang · inaayos ng Super Admin';

  @override
  String get unrequestedDays => 'Mga araw na hindi pa hinihiling';

  @override
  String get noUnrequestedDays => 'Walang araw na naghihintay na hilingin.';

  @override
  String get noOpenRequest => 'Walang naghihintay na hiling.';

  @override
  String get openRequestTitleAdmin => 'Hiling na naghihintay ng bayad';

  @override
  String get notSet => 'Wala';

  @override
  String get changedBadge => 'Binago sa pagsusuri';

  @override
  String get todayAll => 'Ngayon · lahat ng manggagawa';

  @override
  String get todayLabel => 'Ngayon';

  @override
  String get errAlreadyTimedOut => 'Nakapag-time out ka na ngayong araw.';

  @override
  String get errDayClosed =>
      'Naka-save na ang araw na ito at hindi na mababago.';

  @override
  String get errOperationNotAllowed =>
      'Wala ang operasyong ito sa listahan ng trabaho mo.';

  @override
  String get errRatePending =>
      'May mga linyang wala pang presyo. Ipalagay muna ito sa Super Admin.';

  @override
  String get errAlreadyPaid => 'Bayad na ang hiling na ito.';

  @override
  String get loadFailed =>
      'Hindi makuha ang datos mo. Tingnan ang internet at subukang muli.';

  @override
  String get tryAgain => 'Subukang muli';

  @override
  String get notSavedTryAgain =>
      'Hindi na-save. Tingnan ang internet at subukang muli.';

  @override
  String get noticesTitle => 'Mga binago ng admin';

  @override
  String get noticesNone => 'Wala pang binago.';

  @override
  String noticesButton(int count) {
    return 'Mga binago ng admin ($count bago)';
  }

  @override
  String get offlineBar => 'Wala kang internet';

  @override
  String get savedOffline => 'Na-save nang offline';

  @override
  String get autoTimeOutBadge => 'Kusang time out';

  @override
  String get autoTimeOutReasonText =>
      'Nakalimutang mag-time out (kusang time out nang 12:00 AM)';

  @override
  String get timeInOpensAt5 => 'Bukas ang Time in mula 5:00 AM';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navReports => 'Mga ulat';

  @override
  String get anWorkValue => 'Halaga ng gawa';

  @override
  String get anWorkDays => 'Mga araw ng trabaho';

  @override
  String get anUnpaidNow => 'Hindi pa bayad (ngayon)';

  @override
  String anWorkersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count empleyado',
      one: '$count empleyado',
    );
    return '$_temp0';
  }

  @override
  String anPaidPeriod(Object amount) {
    return 'Nabayaran sa panahong ito: $amount';
  }

  @override
  String anMore(Object percent) {
    return '$percent% na mas mataas kaysa dati';
  }

  @override
  String anLess(Object percent) {
    return '$percent% na mas mababa kaysa dati';
  }

  @override
  String get anSame => 'Pareho sa dati';

  @override
  String get anNoCompare => 'Wala pang maihahambing';

  @override
  String anComparedWith(Object from, Object to) {
    return 'Ang \"dati\" ay $from hanggang $to.';
  }

  @override
  String anUnpricedNote(Object count) {
    return 'Hindi kasama sa halaga ang mga linyang walang presyo: $count.';
  }

  @override
  String get anHappened => 'Ano ang nangyari';

  @override
  String get anMeasure => 'Ipakita sa tsart';

  @override
  String get anPerDay => 'Output bawat araw';

  @override
  String get anPerWeek => 'Output bawat linggo';

  @override
  String get anNoWork => 'Walang naitalang output sa panahong ito.';

  @override
  String get anNextWeek => 'Ano ang maaaring mangyari sa susunod na linggo';

  @override
  String anAbout(Object value) {
    return 'Mga $value';
  }

  @override
  String anAboutPieces(Object count) {
    return 'Mga $count piraso';
  }

  @override
  String anForecastHow(Object count) {
    return 'Average ng huling $count buong linggo. Tantiya lamang ito, hindi tiyak.';
  }

  @override
  String anNotEnough(Object count) {
    return 'Kulang pa ang datos. Kailangan ng hindi bababa sa 2 buong linggo (Lunes hanggang Linggo); $count pa lang ngayon.';
  }

  @override
  String get anDo => 'Ano ang dapat gawin';

  @override
  String get anNothingToDo => 'Walang kailangang gawin sa ngayon.';

  @override
  String anDoLowOutput(Object name, Object percent) {
    return 'Alamin kung ano ang nagpabagal kay $name: $percent% na mas mababa sa karaniwan niya bawat araw.';
  }

  @override
  String anDoLowOutputZero(Object name, Object percent, Object zeroDays) {
    return 'Alamin kung ano ang nagpabagal kay $name: $percent% na mas mababa sa karaniwan niya bawat araw. Mga araw na walang output: $zeroDays.';
  }

  @override
  String anDoOperationBehind(
    Object style,
    Object operation,
    Object pieces,
    Object middle,
  ) {
    return 'Dagdagan ang gawa sa $style · $operation: $pieces piraso lang, habang nasa $middle ang ibang operasyon ng estilong ito.';
  }

  @override
  String anDoForgotTimeOut(Object name, Object count) {
    return 'Ipaalala kay $name na mag-time out. Ilang beses nakalimutan: $count.';
  }

  @override
  String get anWhy => 'Bakit nagbago';

  @override
  String get anChangeTotal => 'Pagbabago sa halaga ng gawa';

  @override
  String get anFromDays => 'Dahil sa dami ng araw ng trabaho';

  @override
  String get anFromPerDay => 'Dahil sa output bawat araw ng trabaho';

  @override
  String anBeforeNow(Object before, Object now) {
    return '($before dati, $now ngayon)';
  }

  @override
  String get anEmployees => 'Mga empleyado kumpara sa sarili nilang karaniwan';

  @override
  String get anLowRule =>
      'Mababa = 20% o higit pang mas mababa sa sariling average ng empleyado bawat araw sa nakaraang 4 na linggo. Hindi binibilang ang araw na nagtatala pa.';

  @override
  String get anPerDayShort => 'Bawat araw';

  @override
  String get anUsual => 'Karaniwan bawat araw';

  @override
  String get anLow => 'Mababa';

  @override
  String get anNoUsual => 'Wala pang karaniwan';

  @override
  String get anBehind => 'Nahuhuli';

  @override
  String get repContents =>
      'Nasa file ang buod, mga empleyado, mga operasyon, mga bayad, bawat linya ng output at bawat araw ng trabaho sa panahong ito.';

  @override
  String get repMaking => 'Ginagawa ang file…';

  @override
  String get repFailed => 'Hindi nagawa ang file. Subukan muli.';

  @override
  String get repReportTitle => 'Ulat ng produksyon at bayad';

  @override
  String get repArchiveTitle => '3-linggong archive';

  @override
  String repSubtitle(Object from, Object to, Object made) {
    return '$from hanggang $to · Mga tala noong $made';
  }

  @override
  String repPage(Object page, Object pages) {
    return 'Pahina $page ng $pages';
  }

  @override
  String get repNothing => 'Wala sa panahong ito';

  @override
  String get repSummary => 'Buod';

  @override
  String get repItem => 'Aytem';

  @override
  String get repValue => 'Kabuuan';

  @override
  String get repEmployees => 'Mga empleyado';

  @override
  String get repOperations => 'Mga operasyon';

  @override
  String get repPayments => 'Mga bayad';

  @override
  String get repLines => 'Mga linya ng output';

  @override
  String get repDays => 'Mga araw ng trabaho (detalye)';

  @override
  String get repUnpriced => 'Mga linyang walang presyo';

  @override
  String get repPaidOn => 'Binayaran noong';

  @override
  String get repMethod => 'Paraan';

  @override
  String get repRequestedOn => 'Hiniling';

  @override
  String get repPaidBy => 'Nagbayad';

  @override
  String repAdjusted(Object name, Object amount) {
    return 'Inayos ni $name, dating PHP $amount';
  }

  @override
  String get repTimeIn => 'Time in';

  @override
  String get repTimeOut => 'Time out';

  @override
  String get repArchives => 'Awtomatikong 3-linggong archive';

  @override
  String get repArchivesHelp =>
      'Kusang nase-save pagkatapos ng bawat 3 buong linggo at hindi na nababago. Nananatili sa sistema ang iyong mga tala.';

  @override
  String get repNoArchives => 'Wala pang archive.';

  @override
  String get colEmployee => 'Empleyado';

  @override
  String get colJobRole => 'Trabaho';

  @override
  String get colWorkerType => 'Uri ng manggagawa';

  @override
  String get colDays => 'Araw';

  @override
  String get colStyle => 'Style';

  @override
  String get colOperation => 'Operasyon';

  @override
  String get colStatus => 'Status';

  @override
  String get colDate => 'Petsa';

  @override
  String get colNotes => 'Tala';

  @override
  String get colPaid => 'Bayad';

  @override
  String get filterPeriod => 'Panahon';

  @override
  String get periodThisWeek => 'Ngayong linggo (Lun–Lin)';

  @override
  String get periodLastWeek => 'Nakaraang linggo (Lun–Lin)';

  @override
  String get periodThisMonth => 'Ngayong buwan';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get analyticsSubtitle =>
      'Kumusta ang produksyon at ano ang susunod na gagawin.';

  @override
  String get reportsSubtitle =>
      'Ibahagi ang mga tala ng panahon bilang PDF o Excel.';

  @override
  String anDoPriceMissing(Object style, Object operation, Object count) {
    return 'Hilingin sa Super Admin na lagyan ng presyo ang $style · $operation. Mga linyang hindi mabayaran: $count.';
  }

  @override
  String anDoRequestWaiting(Object name, Object days) {
    return 'Suriin ang hiling sa bayad ni $name. Mga araw na naghihintay: $days.';
  }

  @override
  String anSeeAll(Object count) {
    return 'Tingnan lahat ($count)';
  }

  @override
  String get anShowFewer => 'Ipakita ang mas kaunti';

  @override
  String get repShareIt => 'Ibahagi ang PDF';

  @override
  String get repShareExcel => 'Ibahagi ang Excel';

  @override
  String repSharePdfOf(Object from, Object to) {
    return 'PDF ng $from hanggang $to';
  }

  @override
  String repShareExcelOf(Object from, Object to) {
    return 'Excel ng $from hanggang $to';
  }

  @override
  String get anOpenRequests => 'Buksan ang Mga Hiling';

  @override
  String get navInputTab => 'Itala';

  @override
  String get navOutputTab => 'Output';

  @override
  String get backToOutput => 'Bumalik sa output';

  @override
  String get emptyOutputTitle => 'Wala pang naitalang output';

  @override
  String get emptyRecording => 'Idagdag ang gawa mo pagkatapos mo ito.';

  @override
  String get emptyDaySaved => 'Na-save ang araw na ito nang walang piraso.';

  @override
  String daySavedAt(Object time) {
    return 'Na-save ang araw noong $time';
  }

  @override
  String get saidTimedIn =>
      'Naka-time in ka na. Puwede ka nang magdagdag ng output.';

  @override
  String get saidOutputSaved => 'Na-save ang output.';

  @override
  String get saidOutputUpdated => 'Nabago ang output.';

  @override
  String get pickerNoStyles =>
      'Wala pang estilo. Sabihan si Dina na magdagdag.';

  @override
  String get statusAwaiting => 'Naghihintay';

  @override
  String get workDays => 'Mga araw ng trabaho';

  @override
  String get sortBy => 'Ayusin ayon sa';

  @override
  String get allStatuses => 'Lahat ng status';

  @override
  String availableToRequest(Object amount) {
    return '$amount ang puwedeng hilingin';
  }

  @override
  String availableWithEarlier(Object amount) {
    return '$amount ang puwedeng hilingin, kasama ang mga nakaraang linggo';
  }

  @override
  String availableAfterPayment(Object amount) {
    return 'Puwedeng hilingin ang $amount kapag nabayaran na ni Dina ang kasalukuyan mong hiling.';
  }

  @override
  String requestWaiting(Object amount) {
    return 'Nahiling na ang $amount. Hinihintay ang bayad ni Dina.';
  }

  @override
  String get requestWaitingNoAmount =>
      'Nahiling na ang bayad. Hinihintay si Dina.';

  @override
  String get loadingLabel => 'Naglo-load';

  @override
  String get showFewer => 'Ipakita ang mas kaunti';

  @override
  String get legalTitle => 'Mga Tuntunin at Privacy';

  @override
  String get legalTerms => 'Tuntunin';

  @override
  String get legalPrivacy => 'Privacy';

  @override
  String legalUpdated(Object date) {
    return 'Binago noong $date';
  }

  @override
  String get legalSignup => 'Sa pagpapadala nito, sumasang-ayon ka sa';

  @override
  String get legalFirstUse => 'Sa paggamit ng app, sumasang-ayon ka sa';

  @override
  String get loggingIn => 'Nagla-log in…';

  @override
  String get loggingOut => 'Nagla-log out…';

  @override
  String get leaveTitle => 'Umalis nang hindi nagse-save?';

  @override
  String get leaveBody => 'Mawawala ang mga binago mo sa page na ito.';

  @override
  String get leaveDiscard => 'Huwag i-save';

  @override
  String get nothingAvailable => 'Walang araw ng trabaho na puwedeng hilingin.';

  @override
  String get noOutputToRequest => 'Wala pang gawa na puwedeng hilingin.';

  @override
  String get paymentSentTitle => 'Naipadala ang hiling na bayad';

  @override
  String get paymentSentBody => 'Susuriin ni Dina ang hiling mo.';

  @override
  String get notifications => 'Mga abiso';

  @override
  String get outputUpdated => 'Binago ang output';

  @override
  String get outputLineAdded => 'May idinagdag na linya';

  @override
  String get outputLineRemoved => 'May tinanggal na linya';

  @override
  String get workday => 'Araw ng trabaho';

  @override
  String get changedBy => 'Binago ni';

  @override
  String get updatedAt => 'Oras ng pagbabago';

  @override
  String get seeWorkday => 'Tingnan ang araw na ito';

  @override
  String get goBack => 'Bumalik';

  @override
  String get newLabel => 'Bago';

  @override
  String get contactPreferences => 'Contact at bayad';

  @override
  String get contactDetails => 'Contact';

  @override
  String get workLocation => 'Lugar ng trabaho';

  @override
  String get chooseLanguage => 'Pumili ng wika';

  @override
  String get confirmNewPassword => 'Kumpirmahin ang bagong password';

  @override
  String get savePassword => 'I-save ang password';

  @override
  String get selectAll => 'Piliin lahat';

  @override
  String get unselectAll => 'Alisin ang pili';

  @override
  String selectedCount(int count) {
    return '$count ang napili';
  }

  @override
  String get deleteLabel => 'Burahin';

  @override
  String deleteNoticesTitle(int count) {
    return 'Burahin ang $count abiso?';
  }

  @override
  String get deleteNoticesBody =>
      'Aalisin ito sa iyong listahan. Hindi magbabago ang iyong output.';

  @override
  String noticesDeleted(int count) {
    return 'Nabura ang $count abiso.';
  }

  @override
  String get noticesNotDeleted =>
      'Hindi nabura. Tingnan ang internet at subukang muli.';

  @override
  String noRecentPayments(int days) {
    return 'Walang bayad sa nakaraang $days araw.';
  }

  @override
  String requestsPaidSubtitle(int days) {
    return 'Mga tapos na bayad sa nakaraang $days araw, pinakabago muna.';
  }

  @override
  String get reviewedBy => 'Sinuri ni';

  @override
  String get pricedSoFarLabel => 'May presyo sa ngayon';

  @override
  String get paidForDay => 'Bayad na output sa araw na ito';

  @override
  String get addMissingTitle => 'Idagdag ang nakalimutang output';

  @override
  String get clearFilters => 'Alisin ang mga filter';

  @override
  String get employeeProfile => 'Profile ng empleyado';

  @override
  String get estimatedOutput => 'Tantiyang output';

  @override
  String get noOperations => 'Walang naitalang operasyon.';

  @override
  String get anNoPrevious => 'Walang datos sa nakaraang panahon';

  @override
  String get anNoOutput => 'Walang naitalang output';

  @override
  String get anStyles => 'Mga estilo';

  @override
  String get anStyleNoOutput => 'Walang output sa panahong ito';

  @override
  String anOperationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count operasyon',
      one: '$count operasyon',
    );
    return '$_temp0';
  }

  @override
  String get anNoOperations => 'Walang naitalang operasyon sa panahong ito.';

  @override
  String get anIdle => 'Mga operasyong walang output';

  @override
  String get repNextTitle => 'Susunod na archive';

  @override
  String repNextDates(Object from, Object to, Object on) {
    return '$from – $to · Mase-save sa $on';
  }

  @override
  String paidHistoryNote(int days) {
    return 'Mga bayad sa nakaraang $days araw.';
  }

  @override
  String get viewImage => 'Tingnan';

  @override
  String viewImageOf(String name) {
    return 'Tingnan ang larawan ng $name';
  }

  @override
  String imageOf(String name) {
    return 'Larawan ng $name';
  }

  @override
  String get imageLoading => 'Nilo-load ang larawan';

  @override
  String get noImageYet => 'Wala pang larawan.';

  @override
  String get imageNoInternet =>
      'Kumonekta sa internet para makita ang larawang ito sa unang beses. Pagkatapos, bubukas ito kahit walang internet.';

  @override
  String get imageFailed => 'Hindi mabuksan ang larawan.';

  @override
  String get zoomHint => 'I-pinch para palakihin, i-drag para igalaw.';

  @override
  String get zoomIn => 'Palakihin';

  @override
  String get zoomOut => 'Paliitin';

  @override
  String updateDownloading(String version) {
    return 'Dina-download ang update $version';
  }

  @override
  String updateReady(String version) {
    return 'Handa na ang update $version.';
  }

  @override
  String get updateNow => 'I-update';

  @override
  String get updateCancel => 'Itigil ang pag-download';

  @override
  String get updateStopped => 'Huminto ang pag-download.';

  @override
  String get updateStoppedOffline =>
      'Huminto ang pag-download. Suriin ang internet mo.';

  @override
  String get updateInstalling => 'Ini-install. Kusang magsasara ang app.';

  @override
  String get updateAllow =>
      'Isang beses lang: payagan ang app na ito na mag-install ng update nito.';

  @override
  String get updateAllowButton => 'Payagan';

  @override
  String get updateNoSpace => 'Kulang ang libreng espasyo sa cellphone.';

  @override
  String get updateNotInstalled => 'Hindi na-install ang update. Subukan muli.';
}
