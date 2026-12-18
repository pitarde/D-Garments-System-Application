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

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue to Dina\'s Garments.'**
  String get welcomeSubtitle;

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
  /// **'Ask for an account'**
  String get signupTitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your details go to the Super Admin for review.'**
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
  /// **'Inside (workshop)'**
  String get workerInside;

  /// No description provided for @workerOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside (at home)'**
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
  /// **'Enter a valid mobile number.'**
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
  /// **'The Super Admin will review your details. You will get an email at your Gmail when your account is ready.'**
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
  /// **'Your account is ready. Sign in with the Gmail you used.'**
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
  /// **'You will need to sign in again (password or Google) to use this account.'**
  String get logoutConfirmBody;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your contact and payment details up to date.'**
  String get profileSubtitle;

  /// No description provided for @profileReadOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Name, role and work details can only be changed by the Super Admin.'**
  String get profileReadOnlyNote;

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
  /// **'Your profile was saved.'**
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

  /// No description provided for @welcomeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBackTitle;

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
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered Gmail'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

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
  /// **'Also use this to make your first password.'**
  String get resetSubtitle;

  /// No description provided for @resetEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered Gmail. If it has an account, we will email you a code.'**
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
  /// **'You signed in with a temporary password from the Super Admin. Make your own password to continue. The temporary one then stops working.'**
  String get mustChangeBody;

  /// No description provided for @changePasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Your new password replaces the old one, including any password the Super Admin made for you.'**
  String get changePasswordBody;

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
  /// **'Old password'**
  String get oldPasswordLabel;

  /// No description provided for @temporaryPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Temporary password (from the email)'**
  String get temporaryPasswordLabel;

  /// No description provided for @wrongOldPassword.
  ///
  /// In en, this message translates to:
  /// **'The old password is wrong. Nothing was changed.'**
  String get wrongOldPassword;

  /// No description provided for @samePassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password that is different from the old one.'**
  String get samePassword;

  /// No description provided for @forgotOldPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your old password?'**
  String get forgotOldPassword;

  /// No description provided for @oldPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Type your old password.'**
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
