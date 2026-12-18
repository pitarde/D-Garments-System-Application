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
  String get welcomeTitle => 'Maligayang pagdating!';

  @override
  String get welcomeSubtitle =>
      'Mag-sign in para magpatuloy sa Dina\'s Garments.';

  @override
  String get signInWithGoogle => 'Mag-sign in gamit ang Google';

  @override
  String get signUp => 'Mag-sign up';

  @override
  String get checkRequestStatus => 'Tingnan ang aking kahilingan';

  @override
  String get needHelp => 'Kailangan ng tulong? Magtanong kay Dina.';

  @override
  String get signupTitle => 'Humingi ng account';

  @override
  String get signupSubtitle =>
      'Ipapadala ang iyong detalye sa Super Admin para masuri.';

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
  String get workerInside => 'Sa loob (sa patahian)';

  @override
  String get workerOutside => 'Sa labas (sa bahay)';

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
  String get mobileInvalid => 'Maglagay ng tamang numero ng cellphone.';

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
      'Susuriin ng Super Admin ang iyong detalye. Makakatanggap ka ng email sa iyong Gmail kapag handa na ang iyong account.';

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
      'Handa na ang iyong account. Mag-sign in gamit ang Gmail na ginamit mo.';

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
  String get logoutConfirmBody =>
      'Kailangan mong mag-sign in muli (password o Google) para magamit ang account na ito.';

  @override
  String get profileTitle => 'Aking profile';

  @override
  String get profileSubtitle =>
      'Panatilihing tama ang iyong contact at detalye ng bayad.';

  @override
  String get profileReadOnlyNote =>
      'Ang pangalan, tungkulin at detalye ng trabaho ay ang Super Admin lang ang makakapagbago.';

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
  String get profileSaved => 'Na-save ang iyong profile.';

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
  String get welcomeBackTitle => 'Maligayang pagbabalik!';

  @override
  String get or => 'o';

  @override
  String get noAccountYet => 'Wala ka pang account?';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'Ilagay ang iyong rehistradong Gmail';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Ilagay ang iyong password';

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
  String get resetSubtitle =>
      'Gamitin din ito para gumawa ng una mong password.';

  @override
  String get resetEmailBody =>
      'Ilagay ang iyong rehistradong Gmail. Kung may account ito, padadalhan ka namin ng code sa email.';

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
      'Nag-sign in ka gamit ang pansamantalang password mula sa Super Admin. Gumawa ng sarili mong password para magpatuloy. Pagkatapos, hindi na gagana ang pansamantalang password.';

  @override
  String get changePasswordBody =>
      'Papalitan ng bago mong password ang dati, kasama ang anumang password na ginawa ng Super Admin para sa iyo.';

  @override
  String get saveMyPassword => 'I-save ang aking password';

  @override
  String get passwordChangedDone => 'Napalitan ang iyong password.';

  @override
  String get oldPasswordLabel => 'Lumang password';

  @override
  String get temporaryPasswordLabel =>
      'Pansamantalang password (mula sa email)';

  @override
  String get wrongOldPassword => 'Mali ang lumang password. Walang binago.';

  @override
  String get samePassword => 'Pumili ng bagong password na iba sa luma.';

  @override
  String get forgotOldPassword => 'Nakalimutan ang lumang password?';

  @override
  String get oldPasswordRequired => 'I-type ang iyong lumang password.';

  @override
  String get logoutOfflineTitle => 'Walang internet – naka-sign in ka pa rin';

  @override
  String get logoutOfflineBody =>
      'Kailangan ng internet para mag-log out, para walang mawala sa phone na ito. Kumonekta sa Wi-Fi o mobile data, saka pindutin muli ang Log out.';
}
