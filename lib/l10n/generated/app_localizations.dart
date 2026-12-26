import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fil.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fil'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Dina\'s Garments'**
  String get appTitle;

  /// No description provided for @appFullName.
  ///
  /// In en, this message translates to:
  /// **'Dina\'s Garments Piece-Rate System'**
  String get appFullName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Piece-rate work, made clear.'**
  String get tagline;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @filipino.
  ///
  /// In en, this message translates to:
  /// **'Filipino'**
  String get filipino;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @backToStart.
  ///
  /// In en, this message translates to:
  /// **'Back to start'**
  String get backToStart;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get backToLogin;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered Gmail and password.'**
  String get loginSubtitle;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @checkRequestStatus.
  ///
  /// In en, this message translates to:
  /// **'Check my sign-up request'**
  String get checkRequestStatus;

  /// No description provided for @needHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help? Ask Dina.'**
  String get needHelp;

  /// No description provided for @signupTitle.
  ///
  /// In en, this message translates to:
  /// **'Request an account'**
  String get signupTitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The Super Admin will review your request.'**
  String get signupSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Maria Reyes'**
  String get fullNameHint;

  /// No description provided for @gmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Gmail address'**
  String get gmailLabel;

  /// No description provided for @gmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@gmail.com'**
  String get gmailHint;

  /// No description provided for @mobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileLabel;

  /// No description provided for @mobileHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0917 123 4567'**
  String get mobileHint;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @workerTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Where do you work?'**
  String get workerTypeLabel;

  /// No description provided for @workerInside.
  ///
  /// In en, this message translates to:
  /// **'Inside'**
  String get workerInside;

  /// No description provided for @workerOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside'**
  String get workerOutside;

  /// No description provided for @jobRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Job role'**
  String get jobRoleLabel;

  /// No description provided for @chooseOption.
  ///
  /// In en, this message translates to:
  /// **'Choose…'**
  String get chooseOption;

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get submitRequest;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Please fill this in.'**
  String get fieldRequired;

  /// No description provided for @nameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name (at least 2 letters).'**
  String get nameInvalid;

  /// No description provided for @gmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a Gmail address, e.g. name@gmail.com.'**
  String get gmailInvalid;

  /// No description provided for @mobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 11 digits starting with 09, e.g. 0917 123 4567.'**
  String get mobileInvalid;

  /// No description provided for @addressInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter your address (at least 3 characters).'**
  String get addressInvalid;

  /// No description provided for @jobRolesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the job roles. Check your internet and try again.'**
  String get jobRolesLoadFailed;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorNoInternet;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @updateCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get updateCheck;

  /// No description provided for @updateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for a new version'**
  String get updateChecking;

  /// No description provided for @updateNone.
  ///
  /// In en, this message translates to:
  /// **'You have the newest version ({version}).'**
  String updateNone(String version);

  /// No description provided for @updateNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New version available'**
  String get updateNewTitle;

  /// No description provided for @updateNewVersion.
  ///
  /// In en, this message translates to:
  /// **'New version'**
  String get updateNewVersion;

  /// No description provided for @updateYourVersion.
  ///
  /// In en, this message translates to:
  /// **'Your version'**
  String get updateYourVersion;

  /// No description provided for @updateWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get updateWhatsNew;

  /// No description provided for @updateHow.
  ///
  /// In en, this message translates to:
  /// **'The app downloads it while you keep working. When it is ready, tap Update: the app closes, installs it, and you open it again.'**
  String get updateHow;

  /// No description provided for @updateDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get updateDownload;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check for a new version now. Try again later.'**
  String get updateFailed;

  /// No description provided for @errNotAccepted.
  ///
  /// In en, this message translates to:
  /// **'This could not be saved. Tell Dina about it.'**
  String get errNotAccepted;

  /// No description provided for @tooManySignups.
  ///
  /// In en, this message translates to:
  /// **'Too many sign-up requests right now. Try again in an hour.'**
  String get tooManySignups;

  /// No description provided for @deactivatedBadge.
  ///
  /// In en, this message translates to:
  /// **'Deactivated'**
  String get deactivatedBadge;

  /// No description provided for @deactivatedNote.
  ///
  /// In en, this message translates to:
  /// **'This account is deactivated. You can still pay what is waiting.'**
  String get deactivatedNote;

  /// No description provided for @lineNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved: {line}. Tell Dina so she can add it.'**
  String lineNotSaved(String line);

  /// No description provided for @errorAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This Gmail already has an account. Sign in with its password or with Google.'**
  String get errorAlreadyRegistered;

  /// No description provided for @errorRequestPending.
  ///
  /// In en, this message translates to:
  /// **'A request for this Gmail is already waiting for review.'**
  String get errorRequestPending;

  /// No description provided for @errorRequestDeclined.
  ///
  /// In en, this message translates to:
  /// **'A declined request for this Gmail must be deleted by the Super Admin before you can apply again.'**
  String get errorRequestDeclined;

  /// No description provided for @requestSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get requestSentTitle;

  /// No description provided for @requestSentBody.
  ///
  /// In en, this message translates to:
  /// **'The Super Admin will review your details. We will email you when your account is ready. Check your Spam folder too.'**
  String get requestSentBody;

  /// No description provided for @requestStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-up request'**
  String get requestStatusTitle;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get statusDeclined;

  /// No description provided for @requestPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Your request is waiting for review. Check again later.'**
  String get requestPendingBody;

  /// No description provided for @requestApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready. Sign in with Google using this Gmail, then make your own password.'**
  String get requestApprovedBody;

  /// No description provided for @requestDeclinedBody.
  ///
  /// In en, this message translates to:
  /// **'Your request was declined. Read the reason below. You can apply again after the Super Admin deletes this request.'**
  String get requestDeclinedBody;

  /// No description provided for @declineReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get declineReasonLabel;

  /// No description provided for @requestDeletedBody.
  ///
  /// In en, this message translates to:
  /// **'This request was deleted. You can send a new sign-up request.'**
  String get requestDeletedBody;

  /// No description provided for @submittedOn.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String submittedOn(String date);

  /// No description provided for @newRequest.
  ///
  /// In en, this message translates to:
  /// **'Send a new request'**
  String get newRequest;

  /// No description provided for @recentAccounts.
  ///
  /// In en, this message translates to:
  /// **'Recent accounts on this phone'**
  String get recentAccounts;

  /// No description provided for @recentAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an account to fill in its Gmail, then enter the password or use Google.'**
  String get recentAccountHint;

  /// No description provided for @removeRecent.
  ///
  /// In en, this message translates to:
  /// **'Remove from this list'**
  String get removeRecent;

  /// No description provided for @notRegisteredError.
  ///
  /// In en, this message translates to:
  /// **'This account is not registered. Send a sign-up request first, or choose your registered Gmail.'**
  String get notRegisteredError;

  /// No description provided for @inactiveError.
  ///
  /// In en, this message translates to:
  /// **'This account is deactivated. Ask the Super Admin for help.'**
  String get inactiveError;

  /// No description provided for @autoLoggedOut.
  ///
  /// In en, this message translates to:
  /// **'You were logged out because the app was not used for 15 days. Please sign in again.'**
  String get autoLoggedOut;

  /// No description provided for @googleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not set up yet on this build.'**
  String get googleNotConfigured;

  /// No description provided for @signInCanceled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was canceled.'**
  String get signInCanceled;

  /// No description provided for @homeHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeHello(String name);

  /// No description provided for @roleEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get roleEmployee;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @employeeHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your work, output and earnings will appear here in the next updates.'**
  String get employeeHomeBody;

  /// No description provided for @adminHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Review, payroll and production tools will appear here in the next updates.'**
  String get adminHomeBody;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String signedInAs(String email);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll return to the login screen.'**
  String get logoutConfirmBody;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get profileTitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @paymentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethodLabel;

  /// No description provided for @paymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// No description provided for @paymentGcash.
  ///
  /// In en, this message translates to:
  /// **'GCash'**
  String get paymentGcash;

  /// No description provided for @gcashLabel.
  ///
  /// In en, this message translates to:
  /// **'GCash number'**
  String get gcashLabel;

  /// No description provided for @gcashHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0917 123 4567'**
  String get gcashHint;

  /// No description provided for @gcashRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your GCash number, or choose Cash.'**
  String get gcashRequired;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get profileSaved;

  /// No description provided for @serverChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking server connection…'**
  String get serverChecking;

  /// No description provided for @serverOnline.
  ///
  /// In en, this message translates to:
  /// **'Server connected'**
  String get serverOnline;

  /// No description provided for @serverOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server'**
  String get serverOffline;

  /// No description provided for @serverNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Server not set up (env.json missing)'**
  String get serverNotConfigured;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @signInProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t sign in'**
  String get signInProblemTitle;

  /// No description provided for @signedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'You were signed out'**
  String get signedOutTitle;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @noAccountYet.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccountYet;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @useSavedLogin.
  ///
  /// In en, this message translates to:
  /// **'Use a saved login'**
  String get useSavedLogin;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get orContinueWith;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @wrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password. No password yet? Tap Forgot password to make one, or use Google.'**
  String get wrongLogin;

  /// No description provided for @tooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a few minutes, then try again.'**
  String get tooManyTries;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired. Send a new code.'**
  String get codeInvalid;

  /// No description provided for @weakPassword.
  ///
  /// In en, this message translates to:
  /// **'This password does not follow the rules below.'**
  String get weakPassword;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get resetTitle;

  /// No description provided for @resetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can also set your first password here.'**
  String get resetSubtitle;

  /// No description provided for @resetEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered Gmail address. If it\'s linked to an account, we\'ll email you a code.'**
  String get resetEmailBody;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @codeSent.
  ///
  /// In en, this message translates to:
  /// **'If {email} has an account, a code was sent to it. Check the inbox and the Spam folder.'**
  String codeSent(String email);

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code from the email'**
  String get codeLabel;

  /// No description provided for @codeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from the email.'**
  String get codeRequired;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Type the new password again'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordsDontMatch;

  /// No description provided for @ruleLength.
  ///
  /// In en, this message translates to:
  /// **'At least 12 characters'**
  String get ruleLength;

  /// No description provided for @ruleCapital.
  ///
  /// In en, this message translates to:
  /// **'At least 1 capital letter'**
  String get ruleCapital;

  /// No description provided for @ruleSpecial.
  ///
  /// In en, this message translates to:
  /// **'At least 1 special character (e.g. ! @ # ?)'**
  String get ruleSpecial;

  /// No description provided for @savePasswordAndSignIn.
  ///
  /// In en, this message translates to:
  /// **'Save password and sign in'**
  String get savePasswordAndSignIn;

  /// No description provided for @sendNewCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get sendNewCode;

  /// No description provided for @useDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different Gmail'**
  String get useDifferentEmail;

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'A new code was sent.'**
  String get codeResent;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @mustChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Make your own password'**
  String get mustChangeTitle;

  /// No description provided for @mustChangeBody.
  ///
  /// In en, this message translates to:
  /// **'You can use it with your Gmail the next time you log in.'**
  String get mustChangeBody;

  /// No description provided for @saveMyPassword.
  ///
  /// In en, this message translates to:
  /// **'Save my password'**
  String get saveMyPassword;

  /// No description provided for @passwordChangedDone.
  ///
  /// In en, this message translates to:
  /// **'Your password was changed.'**
  String get passwordChangedDone;

  /// No description provided for @oldPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get oldPasswordLabel;

  /// No description provided for @wrongOldPassword.
  ///
  /// In en, this message translates to:
  /// **'The current password is wrong. Nothing was changed.'**
  String get wrongOldPassword;

  /// No description provided for @samePassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password that is different from the old one.'**
  String get samePassword;

  /// No description provided for @forgotOldPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your current password?'**
  String get forgotOldPassword;

  /// No description provided for @oldPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Type your current password.'**
  String get oldPasswordRequired;

  /// No description provided for @logoutOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet – you are still signed in'**
  String get logoutOfflineTitle;

  /// No description provided for @logoutOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Logging out needs internet, so nothing on this phone is lost. Connect to Wi-Fi or mobile data, then tap Log out again.'**
  String get logoutOfflineBody;

  /// No description provided for @navRecordInput.
  ///
  /// In en, this message translates to:
  /// **'Record Input'**
  String get navRecordInput;

  /// No description provided for @navYourOutput.
  ///
  /// In en, this message translates to:
  /// **'Your Output'**
  String get navYourOutput;

  /// No description provided for @recordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Time in, record your finished work, then time out to save your day.'**
  String get recordSubtitle;

  /// No description provided for @todayDate.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String todayDate(String date);

  /// No description provided for @notTimedIn.
  ///
  /// In en, this message translates to:
  /// **'Not timed in yet'**
  String get notTimedIn;

  /// No description provided for @notTimedInHelp.
  ///
  /// In en, this message translates to:
  /// **'Time in when you start work.'**
  String get notTimedInHelp;

  /// No description provided for @recordingToday.
  ///
  /// In en, this message translates to:
  /// **'Recording today'**
  String get recordingToday;

  /// No description provided for @statusNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get statusNotStarted;

  /// No description provided for @statusRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get statusRecording;

  /// No description provided for @statusAwaitingDina.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Dina'**
  String get statusAwaitingDina;

  /// No description provided for @timedInAt.
  ///
  /// In en, this message translates to:
  /// **'Time in · {time}'**
  String timedInAt(String time);

  /// No description provided for @timeInOut.
  ///
  /// In en, this message translates to:
  /// **'Time in {start} · Time out {end}'**
  String timeInOut(String start, String end);

  /// No description provided for @timeIn.
  ///
  /// In en, this message translates to:
  /// **'Time in'**
  String get timeIn;

  /// No description provided for @timeOutSubmit.
  ///
  /// In en, this message translates to:
  /// **'Time out'**
  String get timeOutSubmit;

  /// No description provided for @addOutput.
  ///
  /// In en, this message translates to:
  /// **'Add output'**
  String get addOutput;

  /// No description provided for @editOutput.
  ///
  /// In en, this message translates to:
  /// **'Edit output'**
  String get editOutput;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editEntry;

  /// No description provided for @todaysOutput.
  ///
  /// In en, this message translates to:
  /// **'Today\'s output'**
  String get todaysOutput;

  /// No description provided for @entryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries} =1{1 entry} other{{count} entries}}'**
  String entryCount(int count);

  /// No description provided for @noOutputYet.
  ///
  /// In en, this message translates to:
  /// **'No output recorded yet. Add your work as you finish it.'**
  String get noOutputYet;

  /// No description provided for @piecesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece} other{{count} pieces}}'**
  String piecesCount(int count);

  /// No description provided for @styleLabel.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get styleLabel;

  /// No description provided for @operationLabel.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get operationLabel;

  /// No description provided for @piecesLabel.
  ///
  /// In en, this message translates to:
  /// **'Finished pieces'**
  String get piecesLabel;

  /// No description provided for @piecesHint.
  ///
  /// In en, this message translates to:
  /// **'Enter quantity'**
  String get piecesHint;

  /// No description provided for @piecesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number above 0.'**
  String get piecesInvalid;

  /// No description provided for @chooseStyle.
  ///
  /// In en, this message translates to:
  /// **'Choose a style'**
  String get chooseStyle;

  /// No description provided for @chooseOperation.
  ///
  /// In en, this message translates to:
  /// **'Choose an operation'**
  String get chooseOperation;

  /// No description provided for @chooseStyleFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a style first'**
  String get chooseStyleFirst;

  /// No description provided for @saveOutput.
  ///
  /// In en, this message translates to:
  /// **'Save output'**
  String get saveOutput;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntry;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryBody.
  ///
  /// In en, this message translates to:
  /// **'{operation} · {pieces} will be removed from today.'**
  String deleteEntryBody(String operation, String pieces);

  /// No description provided for @pickerNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search.'**
  String get pickerNoMatch;

  /// No description provided for @pickerNoOperations.
  ///
  /// In en, this message translates to:
  /// **'This style has no operations yet. Ask Dina to add them.'**
  String get pickerNoOperations;

  /// No description provided for @timeOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Time out for today?'**
  String get timeOutTitle;

  /// No description provided for @timeOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your entries are saved to your record. You can\'t change them after this, and you can\'t time in again today.'**
  String get timeOutBody;

  /// No description provided for @keepWorking.
  ///
  /// In en, this message translates to:
  /// **'Keep working'**
  String get keepWorking;

  /// No description provided for @zeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Time out with no output?'**
  String get zeroTitle;

  /// No description provided for @zeroBody.
  ///
  /// In en, this message translates to:
  /// **'You recorded no pieces today. Tell Dina why.'**
  String get zeroBody;

  /// No description provided for @zeroReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get zeroReasonLabel;

  /// No description provided for @zeroReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Example: no cut pieces were ready'**
  String get zeroReasonHint;

  /// No description provided for @zeroReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason before timing out.'**
  String get zeroReasonRequired;

  /// No description provided for @submitFailed.
  ///
  /// In en, this message translates to:
  /// **'Not saved. Check your internet, then tap Time out again. Your entries are kept.'**
  String get submitFailed;

  /// No description provided for @daySubmitted.
  ///
  /// In en, this message translates to:
  /// **'Day recorded'**
  String get daySubmitted;

  /// No description provided for @todayPaidNote.
  ///
  /// In en, this message translates to:
  /// **'Today\'s output is paid. You can see it in History.'**
  String get todayPaidNote;

  /// No description provided for @dayPaidHint.
  ///
  /// In en, this message translates to:
  /// **'You can time in again tomorrow.'**
  String get dayPaidHint;

  /// No description provided for @daySubmittedHint.
  ///
  /// In en, this message translates to:
  /// **'You can time in again tomorrow. This day is in Your Output.'**
  String get daySubmittedHint;

  /// No description provided for @sampleDataNote.
  ///
  /// In en, this message translates to:
  /// **'Sample data for testing the design: nothing is saved yet, and the rates are not final.'**
  String get sampleDataNote;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week · {range}'**
  String thisWeek(String range);

  /// No description provided for @estimatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get estimatedLabel;

  /// No description provided for @colPieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get colPieces;

  /// No description provided for @colRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get colRate;

  /// No description provided for @colAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get colAmount;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @ratePending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get ratePending;

  /// No description provided for @ratePendingNote.
  ///
  /// In en, this message translates to:
  /// **'Some operations have no rate yet, so they are not in the total.'**
  String get ratePendingNote;

  /// No description provided for @correctedFrom.
  ///
  /// In en, this message translates to:
  /// **'Changed {was} to {now}'**
  String correctedFrom(String was, String now);

  /// No description provided for @zeroDayNote.
  ///
  /// In en, this message translates to:
  /// **'No pieces recorded. Reason: {reason}'**
  String zeroDayNote(String reason);

  /// No description provided for @noDaysYet.
  ///
  /// In en, this message translates to:
  /// **'No days recorded yet. Time in on Record Input to start.'**
  String get noDaysYet;

  /// No description provided for @dayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String dayCount(int count);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @noDaysForFilter.
  ///
  /// In en, this message translates to:
  /// **'No days in this status'**
  String get noDaysForFilter;

  /// No description provided for @openDayDetails.
  ///
  /// In en, this message translates to:
  /// **'Open the details for {date}'**
  String openDayDetails(String date);

  /// No description provided for @closeLabel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeLabel;

  /// No description provided for @submitShort.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitShort;

  /// No description provided for @statusRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get statusRecorded;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @paidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidLabel;

  /// No description provided for @unpaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Not yet paid'**
  String get unpaidLabel;

  /// No description provided for @requestPayment.
  ///
  /// In en, this message translates to:
  /// **'Request payment'**
  String get requestPayment;

  /// No description provided for @requestTitle.
  ///
  /// In en, this message translates to:
  /// **'Request payment?'**
  String get requestTitle;

  /// No description provided for @requestBody.
  ///
  /// In en, this message translates to:
  /// **'Send these days to Dina for review. You can\'t cancel the request after sending.'**
  String get requestBody;

  /// No description provided for @nothingToRequest.
  ///
  /// In en, this message translates to:
  /// **'Nothing to request yet. Record output and time out first.'**
  String get nothingToRequest;

  /// No description provided for @todayNotIncluded.
  ///
  /// In en, this message translates to:
  /// **'Today is not included until you time out.'**
  String get todayNotIncluded;

  /// No description provided for @waitForPayment.
  ///
  /// In en, this message translates to:
  /// **'You can request again after Dina pays this one.'**
  String get waitForPayment;

  /// No description provided for @requestFailed.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Check your internet and try again.'**
  String get requestFailed;

  /// No description provided for @paidHistory.
  ///
  /// In en, this message translates to:
  /// **'Paid history'**
  String get paidHistory;

  /// No description provided for @noPaymentsYet.
  ///
  /// In en, this message translates to:
  /// **'No payments yet.'**
  String get noPaymentsYet;

  /// No description provided for @paidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String paidOn(String date);

  /// No description provided for @requestTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get requestTotal;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @daysIncluded.
  ///
  /// In en, this message translates to:
  /// **'Days included'**
  String get daysIncluded;

  /// No description provided for @sampleTools.
  ///
  /// In en, this message translates to:
  /// **'Test tools – sample only, removed when the app is connected:'**
  String get sampleTools;

  /// No description provided for @sampleDinaCorrects.
  ///
  /// In en, this message translates to:
  /// **'Dina corrects a number'**
  String get sampleDinaCorrects;

  /// No description provided for @sampleDinaPays.
  ///
  /// In en, this message translates to:
  /// **'Dina pays'**
  String get sampleDinaPays;

  /// No description provided for @seeAllPaid.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String seeAllPaid(int count);

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @historySubtitle.
  ///
  /// In en, this message translates to:
  /// **'What Dina paid you in the last {days} days, newest first.'**
  String historySubtitle(int days);

  /// No description provided for @navRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequests;

  /// No description provided for @navEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get navEmployees;

  /// No description provided for @adminHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What needs your attention today.'**
  String get adminHomeSubtitle;

  /// No description provided for @requestsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Payment requests waiting'**
  String get requestsWaiting;

  /// No description provided for @pricedSoFar.
  ///
  /// In en, this message translates to:
  /// **'{amount} priced so far'**
  String pricedSoFar(String amount);

  /// No description provided for @todayRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get todayRecording;

  /// No description provided for @todayTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Timed out'**
  String get todayTimedOut;

  /// No description provided for @todayNotIn.
  ///
  /// In en, this message translates to:
  /// **'Not timed in'**
  String get todayNotIn;

  /// No description provided for @warningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get warningsTitle;

  /// No description provided for @ratePendingWarning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 request has a line without a price. It can\'t be paid until the Super Admin sets the price.} other{{count} requests have lines without a price. They can\'t be paid until the Super Admin sets the prices.}}'**
  String ratePendingWarning(int count);

  /// No description provided for @zeroDaysWarning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}} with no output (reason given) in waiting requests.'**
  String zeroDaysWarning(int count);

  /// No description provided for @noWarnings.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs attention.'**
  String get noWarnings;

  /// No description provided for @requestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment requests'**
  String get requestsTitle;

  /// No description provided for @requestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review output before paying. Oldest requests first.'**
  String get requestsSubtitle;

  /// No description provided for @filterAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting'**
  String get filterAwaiting;

  /// No description provided for @searchEmployee.
  ///
  /// In en, this message translates to:
  /// **'Search employee'**
  String get searchEmployee;

  /// No description provided for @noRequestsWaiting.
  ///
  /// In en, this message translates to:
  /// **'No requests waiting.'**
  String get noRequestsWaiting;

  /// No description provided for @ratePendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} without price'**
  String ratePendingCount(int count);

  /// No description provided for @adjustedBy.
  ///
  /// In en, this message translates to:
  /// **'Adjusted by {name}'**
  String adjustedBy(String name);

  /// No description provided for @reviewerLabel.
  ///
  /// In en, this message translates to:
  /// **'Reviewing'**
  String get reviewerLabel;

  /// No description provided for @nobodyYet.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet'**
  String get nobodyYet;

  /// No description provided for @requestTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Request total'**
  String get requestTotalLabel;

  /// No description provided for @paidLine.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} · {date}'**
  String paidLine(String amount, String date);

  /// No description provided for @adjustedNote.
  ///
  /// In en, this message translates to:
  /// **'Adjusted {date} · was {amount}'**
  String adjustedNote(String date, String amount);

  /// No description provided for @ratePendingBlock.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line has} other{{count} lines have}} no price. Ask the Super Admin to set it before payment.'**
  String ratePendingBlock(int count);

  /// No description provided for @otherReviewing.
  ///
  /// In en, this message translates to:
  /// **'{name} is reviewing this request. You can look, but you can\'t change or pay it.'**
  String otherReviewing(String name);

  /// No description provided for @daysInRequest.
  ///
  /// In en, this message translates to:
  /// **'Days in this request'**
  String get daysInRequest;

  /// No description provided for @markAsPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get markAsPaid;

  /// No description provided for @pricedForDay.
  ///
  /// In en, this message translates to:
  /// **'Priced output for this day'**
  String get pricedForDay;

  /// No description provided for @lineCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line} other{{count} lines}}'**
  String lineCount(int count);

  /// No description provided for @operationsRecorded.
  ///
  /// In en, this message translates to:
  /// **'Operations recorded'**
  String get operationsRecorded;

  /// No description provided for @lineActions.
  ///
  /// In en, this message translates to:
  /// **'Actions for {operation}'**
  String lineActions(String operation);

  /// No description provided for @deleteLine.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteLine;

  /// No description provided for @addMissingLine.
  ///
  /// In en, this message translates to:
  /// **'Add missing'**
  String get addMissingLine;

  /// No description provided for @lineFormNote.
  ///
  /// In en, this message translates to:
  /// **'The employee will see this change and get a notification.'**
  String get lineFormNote;

  /// No description provided for @deleteLineTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this line?'**
  String get deleteLineTitle;

  /// No description provided for @deleteLineBody.
  ///
  /// In en, this message translates to:
  /// **'{line} will be removed. The employee will see this change.'**
  String deleteLineBody(String line);

  /// No description provided for @addedInReview.
  ///
  /// In en, this message translates to:
  /// **'Added in review'**
  String get addedInReview;

  /// No description provided for @changedFromLine.
  ///
  /// In en, this message translates to:
  /// **'Changed from {what}'**
  String changedFromLine(String what);

  /// No description provided for @removedLine.
  ///
  /// In en, this message translates to:
  /// **'Removed: {what}'**
  String removedLine(String what);

  /// No description provided for @noRateForPaid.
  ///
  /// In en, this message translates to:
  /// **'This line has no price. Ask the Super Admin to set it before changing a paid request.'**
  String get noRateForPaid;

  /// No description provided for @notYourRequest.
  ///
  /// In en, this message translates to:
  /// **'Another admin is reviewing this request.'**
  String get notYourRequest;

  /// No description provided for @markPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark request as paid?'**
  String get markPaidTitle;

  /// No description provided for @markPaidBody.
  ///
  /// In en, this message translates to:
  /// **'Full payment of {amount} to {name}. Today\'s date is saved as the paid date. This can\'t be undone.'**
  String markPaidBody(String amount, String name);

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. GCash reference'**
  String get noteHint;

  /// No description provided for @paidSuccess.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} to {name}.'**
  String paidSuccess(String amount, String name);

  /// No description provided for @payFailed.
  ///
  /// In en, this message translates to:
  /// **'Not saved. Check your internet and try again. Nothing was paid twice.'**
  String get payFailed;

  /// No description provided for @employeesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find an employee and check their records.'**
  String get employeesSubtitle;

  /// No description provided for @searchName.
  ///
  /// In en, this message translates to:
  /// **'Search name'**
  String get searchName;

  /// No description provided for @allJobRoles.
  ///
  /// In en, this message translates to:
  /// **'All job roles'**
  String get allJobRoles;

  /// No description provided for @noEmployeesMatch.
  ///
  /// In en, this message translates to:
  /// **'No employees match these filters.'**
  String get noEmployeesMatch;

  /// No description provided for @requestWaitingBadge.
  ///
  /// In en, this message translates to:
  /// **'Request waiting'**
  String get requestWaitingBadge;

  /// No description provided for @profileReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read only · managed by the Super Admin'**
  String get profileReadOnly;

  /// No description provided for @unrequestedDays.
  ///
  /// In en, this message translates to:
  /// **'Days not yet requested'**
  String get unrequestedDays;

  /// No description provided for @noUnrequestedDays.
  ///
  /// In en, this message translates to:
  /// **'No days waiting to be requested.'**
  String get noUnrequestedDays;

  /// No description provided for @noOpenRequest.
  ///
  /// In en, this message translates to:
  /// **'No request waiting.'**
  String get noOpenRequest;

  /// No description provided for @openRequestTitleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Request waiting for payment'**
  String get openRequestTitleAdmin;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @changedBadge.
  ///
  /// In en, this message translates to:
  /// **'Changed in review'**
  String get changedBadge;

  /// No description provided for @todayAll.
  ///
  /// In en, this message translates to:
  /// **'Today · all workers'**
  String get todayAll;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @errAlreadyTimedOut.
  ///
  /// In en, this message translates to:
  /// **'You already timed out today.'**
  String get errAlreadyTimedOut;

  /// No description provided for @errDayClosed.
  ///
  /// In en, this message translates to:
  /// **'This day is already saved and can\'t be changed.'**
  String get errDayClosed;

  /// No description provided for @errOperationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This operation is not in your job role\'s list.'**
  String get errOperationNotAllowed;

  /// No description provided for @errRatePending.
  ///
  /// In en, this message translates to:
  /// **'Some lines have no price yet. Ask the Super Admin to set it first.'**
  String get errRatePending;

  /// No description provided for @errAlreadyPaid.
  ///
  /// In en, this message translates to:
  /// **'This request is already paid.'**
  String get errAlreadyPaid;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your data. Check your internet and try again.'**
  String get loadFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @notSavedTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Not saved. Check your internet and try again.'**
  String get notSavedTryAgain;

  /// No description provided for @noticesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes by the admin'**
  String get noticesTitle;

  /// No description provided for @noticesNone.
  ///
  /// In en, this message translates to:
  /// **'No changes yet.'**
  String get noticesNone;

  /// No description provided for @noticesButton.
  ///
  /// In en, this message translates to:
  /// **'Changes by the admin ({count} new)'**
  String noticesButton(int count);

  /// No description provided for @offlineBar.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineBar;

  /// No description provided for @savedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved offline'**
  String get savedOffline;

  /// No description provided for @autoTimeOutBadge.
  ///
  /// In en, this message translates to:
  /// **'Auto time out'**
  String get autoTimeOutBadge;

  /// No description provided for @autoTimeOutReasonText.
  ///
  /// In en, this message translates to:
  /// **'Forgot to time out (auto time out at 12:00 AM)'**
  String get autoTimeOutReasonText;

  /// No description provided for @timeInOpensAt5.
  ///
  /// In en, this message translates to:
  /// **'Time in opens at 5:00 AM'**
  String get timeInOpensAt5;

  /// No description provided for @navAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get navAnalytics;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @anWorkValue.
  ///
  /// In en, this message translates to:
  /// **'Value of work'**
  String get anWorkValue;

  /// No description provided for @anWorkDays.
  ///
  /// In en, this message translates to:
  /// **'Work days'**
  String get anWorkDays;

  /// No description provided for @anUnpaidNow.
  ///
  /// In en, this message translates to:
  /// **'Not paid yet (now)'**
  String get anUnpaidNow;

  /// No description provided for @anWorkersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 employee} other{{count} employees}}'**
  String anWorkersCount(int count);

  /// No description provided for @anPaidPeriod.
  ///
  /// In en, this message translates to:
  /// **'Paid in this period: {amount}'**
  String anPaidPeriod(Object amount);

  /// No description provided for @anMore.
  ///
  /// In en, this message translates to:
  /// **'{percent}% more than before'**
  String anMore(Object percent);

  /// No description provided for @anLess.
  ///
  /// In en, this message translates to:
  /// **'{percent}% less than before'**
  String anLess(Object percent);

  /// No description provided for @anSame.
  ///
  /// In en, this message translates to:
  /// **'Same as before'**
  String get anSame;

  /// No description provided for @anNoCompare.
  ///
  /// In en, this message translates to:
  /// **'Nothing to compare with yet'**
  String get anNoCompare;

  /// No description provided for @anComparedWith.
  ///
  /// In en, this message translates to:
  /// **'\"Before\" is {from} to {to}.'**
  String anComparedWith(Object from, Object to);

  /// No description provided for @anUnpricedNote.
  ///
  /// In en, this message translates to:
  /// **'Lines without a price are not in the value: {count}.'**
  String anUnpricedNote(Object count);

  /// No description provided for @anHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get anHappened;

  /// No description provided for @anMeasure.
  ///
  /// In en, this message translates to:
  /// **'Show in the chart'**
  String get anMeasure;

  /// No description provided for @anPerDay.
  ///
  /// In en, this message translates to:
  /// **'Output per day'**
  String get anPerDay;

  /// No description provided for @anPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Output per week'**
  String get anPerWeek;

  /// No description provided for @anNoWork.
  ///
  /// In en, this message translates to:
  /// **'No output recorded in this period.'**
  String get anNoWork;

  /// No description provided for @anNextWeek.
  ///
  /// In en, this message translates to:
  /// **'What may come next week'**
  String get anNextWeek;

  /// No description provided for @anAbout.
  ///
  /// In en, this message translates to:
  /// **'About {value}'**
  String anAbout(Object value);

  /// No description provided for @anAboutPieces.
  ///
  /// In en, this message translates to:
  /// **'About {count} pieces'**
  String anAboutPieces(Object count);

  /// No description provided for @anForecastHow.
  ///
  /// In en, this message translates to:
  /// **'Average of the last {count} full weeks. An estimate, not a promise.'**
  String anForecastHow(Object count);

  /// No description provided for @anNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet. A prediction needs at least 2 full weeks (Monday to Sunday); there are {count} now.'**
  String anNotEnough(Object count);

  /// No description provided for @anDo.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get anDo;

  /// No description provided for @anNothingToDo.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs action right now.'**
  String get anNothingToDo;

  /// No description provided for @anDoLowOutput.
  ///
  /// In en, this message translates to:
  /// **'Ask what slowed {name} down: {percent}% below their usual per day.'**
  String anDoLowOutput(Object name, Object percent);

  /// No description provided for @anDoLowOutputZero.
  ///
  /// In en, this message translates to:
  /// **'Ask what slowed {name} down: {percent}% below their usual per day. Days without output: {zeroDays}.'**
  String anDoLowOutputZero(Object name, Object percent, Object zeroDays);

  /// No description provided for @anDoOperationBehind.
  ///
  /// In en, this message translates to:
  /// **'Put more work on {style} · {operation}: only {pieces} pieces, while the other operations of this style are around {middle}.'**
  String anDoOperationBehind(
    Object style,
    Object operation,
    Object pieces,
    Object middle,
  );

  /// No description provided for @anDoForgotTimeOut.
  ///
  /// In en, this message translates to:
  /// **'Remind {name} to time out. Times forgotten: {count}.'**
  String anDoForgotTimeOut(Object name, Object count);

  /// No description provided for @anWhy.
  ///
  /// In en, this message translates to:
  /// **'Why it changed'**
  String get anWhy;

  /// No description provided for @anChangeTotal.
  ///
  /// In en, this message translates to:
  /// **'Change in the value of work'**
  String get anChangeTotal;

  /// No description provided for @anFromDays.
  ///
  /// In en, this message translates to:
  /// **'Because of the number of work days'**
  String get anFromDays;

  /// No description provided for @anFromPerDay.
  ///
  /// In en, this message translates to:
  /// **'Because of the output per work day'**
  String get anFromPerDay;

  /// No description provided for @anBeforeNow.
  ///
  /// In en, this message translates to:
  /// **'({before} before, {now} now)'**
  String anBeforeNow(Object before, Object now);

  /// No description provided for @anEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees against their own usual'**
  String get anEmployees;

  /// No description provided for @anLowRule.
  ///
  /// In en, this message translates to:
  /// **'Low = 20% or more below the employee\'s own average per day in the 4 weeks before. A day still being recorded is not counted.'**
  String get anLowRule;

  /// No description provided for @anPerDayShort.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get anPerDayShort;

  /// No description provided for @anUsual.
  ///
  /// In en, this message translates to:
  /// **'Usual per day'**
  String get anUsual;

  /// No description provided for @anLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get anLow;

  /// No description provided for @anNoUsual.
  ///
  /// In en, this message translates to:
  /// **'No usual yet'**
  String get anNoUsual;

  /// No description provided for @anBehind.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get anBehind;

  /// No description provided for @repContents.
  ///
  /// In en, this message translates to:
  /// **'The file has the summary, employees, operations, payments, every output line and every work day of the period.'**
  String get repContents;

  /// No description provided for @repMaking.
  ///
  /// In en, this message translates to:
  /// **'Making the file…'**
  String get repMaking;

  /// No description provided for @repFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be made. Try again.'**
  String get repFailed;

  /// No description provided for @repReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Production and payment report'**
  String get repReportTitle;

  /// No description provided for @repArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'3-week archive'**
  String get repArchiveTitle;

  /// No description provided for @repSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to} · Records as of {made}'**
  String repSubtitle(Object from, Object to, Object made);

  /// No description provided for @repPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages}'**
  String repPage(Object page, Object pages);

  /// No description provided for @repNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this period'**
  String get repNothing;

  /// No description provided for @repSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get repSummary;

  /// No description provided for @repItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get repItem;

  /// No description provided for @repValue.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get repValue;

  /// No description provided for @repEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get repEmployees;

  /// No description provided for @repOperations.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get repOperations;

  /// No description provided for @repPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get repPayments;

  /// No description provided for @repLines.
  ///
  /// In en, this message translates to:
  /// **'Output lines'**
  String get repLines;

  /// No description provided for @repDays.
  ///
  /// In en, this message translates to:
  /// **'Work days (detail)'**
  String get repDays;

  /// No description provided for @repUnpriced.
  ///
  /// In en, this message translates to:
  /// **'Lines without a price'**
  String get repUnpriced;

  /// No description provided for @repPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get repPaidOn;

  /// No description provided for @repMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get repMethod;

  /// No description provided for @repRequestedOn.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get repRequestedOn;

  /// No description provided for @repPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get repPaidBy;

  /// No description provided for @repAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Adjusted by {name}, was PHP {amount}'**
  String repAdjusted(Object name, Object amount);

  /// No description provided for @repTimeIn.
  ///
  /// In en, this message translates to:
  /// **'Time in'**
  String get repTimeIn;

  /// No description provided for @repTimeOut.
  ///
  /// In en, this message translates to:
  /// **'Time out'**
  String get repTimeOut;

  /// No description provided for @repArchives.
  ///
  /// In en, this message translates to:
  /// **'Automatic 3-week archives'**
  String get repArchives;

  /// No description provided for @repArchivesHelp.
  ///
  /// In en, this message translates to:
  /// **'Saved by itself after every 3 full weeks and never changed afterwards. Your records stay in the system.'**
  String get repArchivesHelp;

  /// No description provided for @repNoArchives.
  ///
  /// In en, this message translates to:
  /// **'No archive yet.'**
  String get repNoArchives;

  /// No description provided for @colEmployee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get colEmployee;

  /// No description provided for @colJobRole.
  ///
  /// In en, this message translates to:
  /// **'Job role'**
  String get colJobRole;

  /// No description provided for @colWorkerType.
  ///
  /// In en, this message translates to:
  /// **'Worker type'**
  String get colWorkerType;

  /// No description provided for @colDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get colDays;

  /// No description provided for @colStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get colStyle;

  /// No description provided for @colOperation.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get colOperation;

  /// No description provided for @colStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get colStatus;

  /// No description provided for @colDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get colDate;

  /// No description provided for @colNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get colNotes;

  /// No description provided for @colPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get colPaid;

  /// No description provided for @filterPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get filterPeriod;

  /// No description provided for @periodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week (Mon–Sun)'**
  String get periodThisWeek;

  /// No description provided for @periodLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week (Mon–Sun)'**
  String get periodLastWeek;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How production is going and what to do next.'**
  String get analyticsSubtitle;

  /// No description provided for @reportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share period records as PDF or Excel.'**
  String get reportsSubtitle;

  /// No description provided for @anDoPriceMissing.
  ///
  /// In en, this message translates to:
  /// **'Ask the Super Admin to set the price of {style} · {operation}. Lines that can\'t be paid: {count}.'**
  String anDoPriceMissing(Object style, Object operation, Object count);

  /// No description provided for @anDoRequestWaiting.
  ///
  /// In en, this message translates to:
  /// **'Review the payment request of {name}. Days waiting: {days}.'**
  String anDoRequestWaiting(Object name, Object days);

  /// No description provided for @anSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String anSeeAll(Object count);

  /// No description provided for @anShowFewer.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get anShowFewer;

  /// No description provided for @repShareIt.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get repShareIt;

  /// No description provided for @repShareExcel.
  ///
  /// In en, this message translates to:
  /// **'Share Excel'**
  String get repShareExcel;

  /// No description provided for @repSharePdfOf.
  ///
  /// In en, this message translates to:
  /// **'PDF of {from} to {to}'**
  String repSharePdfOf(Object from, Object to);

  /// No description provided for @repShareExcelOf.
  ///
  /// In en, this message translates to:
  /// **'Excel of {from} to {to}'**
  String repShareExcelOf(Object from, Object to);

  /// No description provided for @anOpenRequests.
  ///
  /// In en, this message translates to:
  /// **'Open Requests'**
  String get anOpenRequests;

  /// No description provided for @navInputTab.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get navInputTab;

  /// No description provided for @navOutputTab.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get navOutputTab;

  /// No description provided for @backToOutput.
  ///
  /// In en, this message translates to:
  /// **'Back to output'**
  String get backToOutput;

  /// No description provided for @emptyOutputTitle.
  ///
  /// In en, this message translates to:
  /// **'No output recorded yet'**
  String get emptyOutputTitle;

  /// No description provided for @emptyRecording.
  ///
  /// In en, this message translates to:
  /// **'Add your work as you finish it.'**
  String get emptyRecording;

  /// No description provided for @emptyDaySaved.
  ///
  /// In en, this message translates to:
  /// **'This day was saved with no pieces.'**
  String get emptyDaySaved;

  /// No description provided for @daySavedAt.
  ///
  /// In en, this message translates to:
  /// **'Day saved at {time}'**
  String daySavedAt(Object time);

  /// No description provided for @saidTimedIn.
  ///
  /// In en, this message translates to:
  /// **'Timed in. You can now add output.'**
  String get saidTimedIn;

  /// No description provided for @saidOutputSaved.
  ///
  /// In en, this message translates to:
  /// **'Output saved.'**
  String get saidOutputSaved;

  /// No description provided for @saidOutputUpdated.
  ///
  /// In en, this message translates to:
  /// **'Output updated.'**
  String get saidOutputUpdated;

  /// No description provided for @pickerNoStyles.
  ///
  /// In en, this message translates to:
  /// **'No styles yet. Ask Dina to add them.'**
  String get pickerNoStyles;

  /// No description provided for @statusAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting'**
  String get statusAwaiting;

  /// No description provided for @workDays.
  ///
  /// In en, this message translates to:
  /// **'Work days'**
  String get workDays;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get allStatuses;

  /// No description provided for @availableToRequest.
  ///
  /// In en, this message translates to:
  /// **'{amount} available to request'**
  String availableToRequest(Object amount);

  /// No description provided for @availableWithEarlier.
  ///
  /// In en, this message translates to:
  /// **'{amount} available to request, including earlier weeks'**
  String availableWithEarlier(Object amount);

  /// No description provided for @availableAfterPayment.
  ///
  /// In en, this message translates to:
  /// **'{amount} can be requested after Dina pays your open request.'**
  String availableAfterPayment(Object amount);

  /// No description provided for @requestWaiting.
  ///
  /// In en, this message translates to:
  /// **'{amount} requested. Waiting for Dina to pay.'**
  String requestWaiting(Object amount);

  /// No description provided for @requestWaitingNoAmount.
  ///
  /// In en, this message translates to:
  /// **'Payment requested. Waiting for Dina.'**
  String get requestWaitingNoAmount;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingLabel;

  /// No description provided for @showFewer.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get showFewer;

  /// No description provided for @legalTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms and Privacy'**
  String get legalTitle;

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get legalTerms;

  /// No description provided for @legalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get legalPrivacy;

  /// No description provided for @legalUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String legalUpdated(Object date);

  /// No description provided for @legalSignup.
  ///
  /// In en, this message translates to:
  /// **'By sending this request, you agree to the'**
  String get legalSignup;

  /// No description provided for @legalFirstUse.
  ///
  /// In en, this message translates to:
  /// **'By using the app, you agree to the'**
  String get legalFirstUse;

  /// No description provided for @loggingIn.
  ///
  /// In en, this message translates to:
  /// **'Logging in…'**
  String get loggingIn;

  /// No description provided for @loggingOut.
  ///
  /// In en, this message translates to:
  /// **'Logging out…'**
  String get loggingOut;

  /// No description provided for @leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get leaveTitle;

  /// No description provided for @leaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes on this page will be lost.'**
  String get leaveBody;

  /// No description provided for @leaveDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get leaveDiscard;

  /// No description provided for @nothingAvailable.
  ///
  /// In en, this message translates to:
  /// **'No work days available to request.'**
  String get nothingAvailable;

  /// No description provided for @noOutputToRequest.
  ///
  /// In en, this message translates to:
  /// **'No output to request yet.'**
  String get noOutputToRequest;

  /// No description provided for @paymentSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment request sent'**
  String get paymentSentTitle;

  /// No description provided for @paymentSentBody.
  ///
  /// In en, this message translates to:
  /// **'Dina will review your request.'**
  String get paymentSentBody;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @outputUpdated.
  ///
  /// In en, this message translates to:
  /// **'Output updated'**
  String get outputUpdated;

  /// No description provided for @outputLineAdded.
  ///
  /// In en, this message translates to:
  /// **'Output line added'**
  String get outputLineAdded;

  /// No description provided for @outputLineRemoved.
  ///
  /// In en, this message translates to:
  /// **'Output line removed'**
  String get outputLineRemoved;

  /// No description provided for @workday.
  ///
  /// In en, this message translates to:
  /// **'Workday'**
  String get workday;

  /// No description provided for @changedBy.
  ///
  /// In en, this message translates to:
  /// **'Changed by'**
  String get changedBy;

  /// No description provided for @updatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated at'**
  String get updatedAt;

  /// No description provided for @seeWorkday.
  ///
  /// In en, this message translates to:
  /// **'See this workday'**
  String get seeWorkday;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @contactPreferences.
  ///
  /// In en, this message translates to:
  /// **'Contact & preferences'**
  String get contactPreferences;

  /// No description provided for @contactDetails.
  ///
  /// In en, this message translates to:
  /// **'Contact details'**
  String get contactDetails;

  /// No description provided for @workLocation.
  ///
  /// In en, this message translates to:
  /// **'Work location'**
  String get workLocation;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get chooseLanguage;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get savePassword;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @unselectAll.
  ///
  /// In en, this message translates to:
  /// **'Unselect all'**
  String get unselectAll;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @deleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteLabel;

  /// No description provided for @deleteNoticesTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete this notification?} other{Delete {count} notifications?}}'**
  String deleteNoticesTitle(int count);

  /// No description provided for @deleteNoticesBody.
  ///
  /// In en, this message translates to:
  /// **'This only clears your list. Your output stays the same.'**
  String get deleteNoticesBody;

  /// No description provided for @noticesDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 notification deleted.} other{{count} notifications deleted.}}'**
  String noticesDeleted(int count);

  /// No description provided for @noticesNotDeleted.
  ///
  /// In en, this message translates to:
  /// **'Not deleted. Check your internet and try again.'**
  String get noticesNotDeleted;

  /// No description provided for @noRecentPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments in the last {days} days.'**
  String noRecentPayments(int days);

  /// No description provided for @requestsPaidSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Completed payments of the last {days} days, newest first.'**
  String requestsPaidSubtitle(int days);

  /// No description provided for @reviewedBy.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by'**
  String get reviewedBy;

  /// No description provided for @pricedSoFarLabel.
  ///
  /// In en, this message translates to:
  /// **'Priced so far'**
  String get pricedSoFarLabel;

  /// No description provided for @paidForDay.
  ///
  /// In en, this message translates to:
  /// **'Paid output for this day'**
  String get paidForDay;

  /// No description provided for @addMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Add missing output'**
  String get addMissingTitle;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @employeeProfile.
  ///
  /// In en, this message translates to:
  /// **'Employee profile'**
  String get employeeProfile;

  /// No description provided for @estimatedOutput.
  ///
  /// In en, this message translates to:
  /// **'Estimated output'**
  String get estimatedOutput;

  /// No description provided for @noOperations.
  ///
  /// In en, this message translates to:
  /// **'No operations recorded.'**
  String get noOperations;

  /// No description provided for @anNoPrevious.
  ///
  /// In en, this message translates to:
  /// **'No previous period data'**
  String get anNoPrevious;

  /// No description provided for @anNoOutput.
  ///
  /// In en, this message translates to:
  /// **'No output recorded'**
  String get anNoOutput;

  /// No description provided for @anStyles.
  ///
  /// In en, this message translates to:
  /// **'Styles'**
  String get anStyles;

  /// No description provided for @anStyleNoOutput.
  ///
  /// In en, this message translates to:
  /// **'No output in this period'**
  String get anStyleNoOutput;

  /// No description provided for @anOperationCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 operation} other{{count} operations}}'**
  String anOperationCount(int count);

  /// No description provided for @anNoOperations.
  ///
  /// In en, this message translates to:
  /// **'No operations recorded in this period.'**
  String get anNoOperations;

  /// No description provided for @anIdle.
  ///
  /// In en, this message translates to:
  /// **'Operations without output'**
  String get anIdle;

  /// No description provided for @repNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Next archive'**
  String get repNextTitle;

  /// No description provided for @repNextDates.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to} · Will be saved on {on}'**
  String repNextDates(Object from, Object to, Object on);

  /// No description provided for @paidHistoryNote.
  ///
  /// In en, this message translates to:
  /// **'Payments of the last {days} days.'**
  String paidHistoryNote(int days);

  /// No description provided for @viewImage.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewImage;

  /// No description provided for @viewImageOf.
  ///
  /// In en, this message translates to:
  /// **'View image of {name}'**
  String viewImageOf(String name);

  /// No description provided for @imageOf.
  ///
  /// In en, this message translates to:
  /// **'Image of {name}'**
  String imageOf(String name);

  /// No description provided for @imageLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the image'**
  String get imageLoading;

  /// No description provided for @noImageYet.
  ///
  /// In en, this message translates to:
  /// **'No image yet.'**
  String get noImageYet;

  /// No description provided for @imageNoInternet.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to see this image the first time. After that it opens without internet.'**
  String get imageNoInternet;

  /// No description provided for @imageFailed.
  ///
  /// In en, this message translates to:
  /// **'The image could not be opened.'**
  String get imageFailed;

  /// No description provided for @zoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom, drag to move.'**
  String get zoomHint;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update {version}'**
  String updateDownloading(String version);

  /// No description provided for @updateReady.
  ///
  /// In en, this message translates to:
  /// **'Update {version} is ready.'**
  String updateReady(String version);

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @updateCancel.
  ///
  /// In en, this message translates to:
  /// **'Stop the download'**
  String get updateCancel;

  /// No description provided for @updateStopped.
  ///
  /// In en, this message translates to:
  /// **'The download stopped.'**
  String get updateStopped;

  /// No description provided for @updateStoppedOffline.
  ///
  /// In en, this message translates to:
  /// **'The download stopped. Check your internet.'**
  String get updateStoppedOffline;

  /// No description provided for @updateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing. The app closes by itself.'**
  String get updateInstalling;

  /// No description provided for @updateAllow.
  ///
  /// In en, this message translates to:
  /// **'One time only: allow this app to install its updates.'**
  String get updateAllow;

  /// No description provided for @updateAllowButton.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get updateAllowButton;

  /// No description provided for @updateNoSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space on this phone.'**
  String get updateNoSpace;

  /// No description provided for @updateNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'The update was not installed. Try again.'**
  String get updateNotInstalled;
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
      <String>['en', 'fil'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fil':
      return AppLocalizationsFil();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
