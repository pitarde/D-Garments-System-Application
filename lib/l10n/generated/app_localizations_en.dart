// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Dina\'s Garments';

  @override
  String get appFullName => 'Dina\'s Garments Piece-Rate System';

  @override
  String get tagline => 'Piece-rate work, made clear.';

  @override
  String get languageLabel => 'Language';

  @override
  String get english => 'English';

  @override
  String get filipino => 'Filipino';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Try again';

  @override
  String get refresh => 'Refresh';

  @override
  String get backToStart => 'Back to start';

  @override
  String get welcomeTitle => 'Welcome!';

  @override
  String get welcomeSubtitle => 'Sign in to continue to Dina\'s Garments.';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signUp => 'Sign up';

  @override
  String get checkRequestStatus => 'Check my sign-up request';

  @override
  String get needHelp => 'Need help? Ask Dina.';

  @override
  String get signupTitle => 'Ask for an account';

  @override
  String get signupSubtitle => 'Your details go to the Super Admin for review.';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHint => 'e.g. Maria Reyes';

  @override
  String get gmailLabel => 'Gmail address';

  @override
  String get gmailHint => 'name@gmail.com';

  @override
  String get mobileLabel => 'Mobile number';

  @override
  String get mobileHint => 'e.g. 0917 123 4567';

  @override
  String get addressLabel => 'Address';

  @override
  String get workerTypeLabel => 'Where do you work?';

  @override
  String get workerInside => 'Inside (workshop)';

  @override
  String get workerOutside => 'Outside (at home)';

  @override
  String get jobRoleLabel => 'Job role';

  @override
  String get chooseOption => 'Choose…';

  @override
  String get submitRequest => 'Send request';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get fieldRequired => 'Please fill this in.';

  @override
  String get nameInvalid => 'Enter your full name (at least 2 letters).';

  @override
  String get gmailInvalid => 'Enter a Gmail address, e.g. name@gmail.com.';

  @override
  String get mobileInvalid => 'Enter a valid mobile number.';

  @override
  String get addressInvalid => 'Enter your address (at least 3 characters).';

  @override
  String get jobRolesLoadFailed =>
      'Could not load the job roles. Check your internet and try again.';

  @override
  String get errorNoInternet =>
      'No internet connection. Check your connection and try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorAlreadyRegistered =>
      'This Gmail already has an account. Sign in with its password or with Google.';

  @override
  String get errorRequestPending =>
      'A request for this Gmail is already waiting for review.';

  @override
  String get errorRequestDeclined =>
      'A declined request for this Gmail must be deleted by the Super Admin before you can apply again.';

  @override
  String get requestSentTitle => 'Request sent';

  @override
  String get requestSentBody =>
      'The Super Admin will review your details. You will get an email at your Gmail when your account is ready.';

  @override
  String get requestStatusTitle => 'Sign-up request';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusDeclined => 'Declined';

  @override
  String get requestPendingBody =>
      'Your request is waiting for review. Check again later.';

  @override
  String get requestApprovedBody =>
      'Your account is ready. Sign in with the Gmail you used.';

  @override
  String get requestDeclinedBody =>
      'Your request was declined. Read the reason below. You can apply again after the Super Admin deletes this request.';

  @override
  String get declineReasonLabel => 'Reason';

  @override
  String get requestDeletedBody =>
      'This request was deleted. You can send a new sign-up request.';

  @override
  String submittedOn(String date) {
    return 'Sent $date';
  }

  @override
  String get newRequest => 'Send a new request';

  @override
  String get recentAccounts => 'Recent accounts on this phone';

  @override
  String get recentAccountHint =>
      'Tap an account to fill in its Gmail, then enter the password or use Google.';

  @override
  String get removeRecent => 'Remove from this list';

  @override
  String get notRegisteredError =>
      'This account is not registered. Send a sign-up request first, or choose your registered Gmail.';

  @override
  String get inactiveError =>
      'This account is deactivated. Ask the Super Admin for help.';

  @override
  String get autoLoggedOut =>
      'You were logged out because the app was not used for 15 days. Please sign in again.';

  @override
  String get googleNotConfigured =>
      'Google sign-in is not set up yet on this build.';

  @override
  String get signInCanceled => 'Sign-in was canceled.';

  @override
  String homeHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get roleEmployee => 'Employee';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get employeeHomeBody =>
      'Your work, output and earnings will appear here in the next updates.';

  @override
  String get adminHomeBody =>
      'Review, payroll and production tools will appear here in the next updates.';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navProfile => 'Profile';

  @override
  String get logout => 'Log out';

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get logoutConfirmBody =>
      'You will need to sign in again (password or Google) to use this account.';

  @override
  String get profileTitle => 'My profile';

  @override
  String get profileSubtitle =>
      'Keep your contact and payment details up to date.';

  @override
  String get profileReadOnlyNote =>
      'Name, role and work details can only be changed by the Super Admin.';

  @override
  String get nameLabel => 'Name';

  @override
  String get roleLabel => 'Role';

  @override
  String get paymentMethodLabel => 'Payment method';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentGcash => 'GCash';

  @override
  String get gcashLabel => 'GCash number';

  @override
  String get gcashHint => 'e.g. 0917 123 4567';

  @override
  String get gcashRequired => 'Enter your GCash number, or choose Cash.';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get profileSaved => 'Your profile was saved.';

  @override
  String get serverChecking => 'Checking server connection…';

  @override
  String get serverOnline => 'Server connected';

  @override
  String get serverOffline => 'No connection to the server';

  @override
  String get serverNotConfigured => 'Server not set up (env.json missing)';

  @override
  String get ok => 'OK';

  @override
  String get signInProblemTitle => 'Can\'t sign in';

  @override
  String get signedOutTitle => 'You were signed out';

  @override
  String get welcomeBackTitle => 'Welcome back!';

  @override
  String get or => 'or';

  @override
  String get noAccountYet => 'Don\'t have an account?';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'Enter your registered Gmail';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get useSavedLogin => 'Use a saved login';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get login => 'Log in';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get wrongLogin =>
      'Wrong email or password. No password yet? Tap Forgot password to make one, or use Google.';

  @override
  String get tooManyTries =>
      'Too many tries. Wait a few minutes, then try again.';

  @override
  String get codeInvalid =>
      'The code is wrong or has expired. Send a new code.';

  @override
  String get weakPassword => 'This password does not follow the rules below.';

  @override
  String get resetTitle => 'Reset your password';

  @override
  String get resetSubtitle => 'Also use this to make your first password.';

  @override
  String get resetEmailBody =>
      'Enter your registered Gmail. If it has an account, we will email you a code.';

  @override
  String get sendCode => 'Send code';

  @override
  String codeSent(String email) {
    return 'If $email has an account, a code was sent to it. Check the inbox and the Spam folder.';
  }

  @override
  String get codeLabel => 'Code from the email';

  @override
  String get codeRequired => 'Enter the code from the email.';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get confirmPasswordLabel => 'Type the new password again';

  @override
  String get passwordsDontMatch => 'The passwords do not match.';

  @override
  String get ruleLength => 'At least 12 characters';

  @override
  String get ruleCapital => 'At least 1 capital letter';

  @override
  String get ruleSpecial => 'At least 1 special character (e.g. ! @ # ?)';

  @override
  String get savePasswordAndSignIn => 'Save password and sign in';

  @override
  String get sendNewCode => 'Send a new code';

  @override
  String get useDifferentEmail => 'Use a different Gmail';

  @override
  String get codeResent => 'A new code was sent.';

  @override
  String get signIn => 'Sign in';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get mustChangeTitle => 'Make your own password';

  @override
  String get mustChangeBody =>
      'You signed in with a temporary password from the Super Admin. Make your own password to continue. The temporary one then stops working.';

  @override
  String get changePasswordBody =>
      'Your new password replaces the old one, including any password the Super Admin made for you.';

  @override
  String get saveMyPassword => 'Save my password';

  @override
  String get passwordChangedDone => 'Your password was changed.';

  @override
  String get oldPasswordLabel => 'Old password';

  @override
  String get temporaryPasswordLabel => 'Temporary password (from the email)';

  @override
  String get wrongOldPassword =>
      'The old password is wrong. Nothing was changed.';

  @override
  String get samePassword =>
      'Choose a new password that is different from the old one.';

  @override
  String get forgotOldPassword => 'Forgot your old password?';

  @override
  String get oldPasswordRequired => 'Type your old password.';

  @override
  String get logoutOfflineTitle => 'No internet – you are still signed in';

  @override
  String get logoutOfflineBody =>
      'Logging out needs internet, so nothing on this phone is lost. Connect to Wi-Fi or mobile data, then tap Log out again.';
}
