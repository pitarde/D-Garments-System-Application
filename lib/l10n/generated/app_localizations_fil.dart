// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Filipino Pilipino (`fil`).
class AppLocalizationsFil extends AppLocalizations {
  AppLocalizationsFil([String locale = 'fil']) : super(locale);

  @override
  String get appTitle => 'D-Garments';

  @override
  String get appFullName => 'Sistema ng Bayad-Kada-Piraso ng Dina\'s Garments';

  @override
  String get loginTitle => 'Mag-sign in';

  @override
  String get usernameLabel => 'Username';

  @override
  String get pinLabel => '6-digit na PIN';

  @override
  String get pinHelp => 'Ilagay ang 6-digit na PIN na ibinigay ng Super Admin.';

  @override
  String get signInButton => 'Mag-sign in';

  @override
  String get usernameRequired => 'Pakilagay ang iyong username.';

  @override
  String get pinInvalid => 'Dapat eksaktong 6 na numero ang PIN.';

  @override
  String get loginComingSoon =>
      'Gagana ang pag-sign in sa Sprint 1 (Accounts at Login).';

  @override
  String get languageLabel => 'Wika';

  @override
  String get serverChecking => 'Sinusuri ang koneksyon sa server…';

  @override
  String get serverOnline => 'Nakakonekta sa server';

  @override
  String get serverOffline => 'Walang koneksyon sa server';

  @override
  String get serverNotConfigured =>
      'Hindi pa naka-set up ang server (walang env.json)';
}
