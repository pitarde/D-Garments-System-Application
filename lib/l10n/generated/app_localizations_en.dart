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
  String get getStarted => 'Get started';

  @override
  String get back => 'Back';

  @override
  String get backToLogin => 'Back to log in';

  @override
  String get loginSubtitle => 'Enter your registered Gmail and password.';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signUp => 'Sign up';

  @override
  String get checkRequestStatus => 'Check my sign-up request';

  @override
  String get needHelp => 'Need help? Ask Dina.';

  @override
  String get signupTitle => 'Request an account';

  @override
  String get signupSubtitle => 'The Super Admin will review your request.';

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
  String get workerInside => 'Inside';

  @override
  String get workerOutside => 'Outside';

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
  String get mobileInvalid =>
      'Enter 11 digits starting with 09, e.g. 0917 123 4567.';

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
  String get updateCheck => 'Check for updates';

  @override
  String get updateChecking => 'Checking for a new version';

  @override
  String updateNone(String version) {
    return 'You have the newest version ($version).';
  }

  @override
  String get updateNewTitle => 'New version available';

  @override
  String get updateNewVersion => 'New version';

  @override
  String get updateYourVersion => 'Your version';

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String get updateHow =>
      'The app downloads it while you keep working. When it is ready, tap Update: the app closes, installs it, and you open it again.';

  @override
  String get updateDownload => 'Download';

  @override
  String get updateLater => 'Later';

  @override
  String get updateFailed =>
      'Could not check for a new version now. Try again later.';

  @override
  String get errNotAccepted => 'This could not be saved. Tell Dina about it.';

  @override
  String get tooManySignups =>
      'Too many sign-up requests right now. Try again in an hour.';

  @override
  String get deactivatedBadge => 'Deactivated';

  @override
  String get deactivatedNote =>
      'This account is deactivated. You can still pay what is waiting.';

  @override
  String lineNotSaved(String line) {
    return 'Not saved: $line. Tell Dina so she can add it.';
  }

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
      'The Super Admin will review your details. We will email you when your account is ready. Check your Spam folder too.';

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
      'Your account is ready. Sign in with Google using this Gmail, then make your own password.';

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
  String get logoutConfirmBody => 'You\'ll return to the login screen.';

  @override
  String get profileTitle => 'My profile';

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
  String get profileSaved => 'Changes saved.';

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
  String get or => 'or';

  @override
  String get noAccountYet => 'Don\'t have an account?';

  @override
  String get emailLabel => 'Email address';

  @override
  String get passwordLabel => 'Password';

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
  String get resetSubtitle => 'You can also set your first password here.';

  @override
  String get resetEmailBody =>
      'Enter your registered Gmail address. If it\'s linked to an account, we\'ll email you a code.';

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
      'You can use it with your Gmail the next time you log in.';

  @override
  String get saveMyPassword => 'Save my password';

  @override
  String get passwordChangedDone => 'Your password was changed.';

  @override
  String get oldPasswordLabel => 'Current password';

  @override
  String get wrongOldPassword =>
      'The current password is wrong. Nothing was changed.';

  @override
  String get samePassword =>
      'Choose a new password that is different from the old one.';

  @override
  String get forgotOldPassword => 'Forgot your current password?';

  @override
  String get oldPasswordRequired => 'Type your current password.';

  @override
  String get logoutOfflineTitle => 'No internet – you are still signed in';

  @override
  String get logoutOfflineBody =>
      'Logging out needs internet, so nothing on this phone is lost. Connect to Wi-Fi or mobile data, then tap Log out again.';

  @override
  String get navRecordInput => 'Record Input';

  @override
  String get navYourOutput => 'Your Output';

  @override
  String get recordSubtitle =>
      'Time in, record your finished work, then time out to save your day.';

  @override
  String todayDate(String date) {
    return 'Today · $date';
  }

  @override
  String get notTimedIn => 'Not timed in yet';

  @override
  String get notTimedInHelp => 'Time in when you start work.';

  @override
  String get recordingToday => 'Recording today';

  @override
  String get statusNotStarted => 'Not started';

  @override
  String get statusRecording => 'Recording';

  @override
  String get statusAwaitingDina => 'Awaiting Dina';

  @override
  String timedInAt(String time) {
    return 'Time in · $time';
  }

  @override
  String timeInOut(String start, String end) {
    return 'Time in $start · Time out $end';
  }

  @override
  String get timeIn => 'Time in';

  @override
  String get timeOutSubmit => 'Time out';

  @override
  String get addOutput => 'Add output';

  @override
  String get editOutput => 'Edit output';

  @override
  String get editEntry => 'Edit';

  @override
  String get todaysOutput => 'Today\'s output';

  @override
  String entryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No entries',
    );
    return '$_temp0';
  }

  @override
  String get noOutputYet =>
      'No output recorded yet. Add your work as you finish it.';

  @override
  String piecesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return '$_temp0';
  }

  @override
  String get styleLabel => 'Style';

  @override
  String get operationLabel => 'Operation';

  @override
  String get piecesLabel => 'Finished pieces';

  @override
  String get piecesHint => 'Enter quantity';

  @override
  String get piecesInvalid => 'Enter a whole number above 0.';

  @override
  String get chooseStyle => 'Choose a style';

  @override
  String get chooseOperation => 'Choose an operation';

  @override
  String get chooseStyleFirst => 'Choose a style first';

  @override
  String get saveOutput => 'Save output';

  @override
  String get deleteEntry => 'Delete entry';

  @override
  String get deleteEntryTitle => 'Delete this entry?';

  @override
  String deleteEntryBody(String operation, String pieces) {
    return '$operation · $pieces will be removed from today.';
  }

  @override
  String get pickerNoMatch => 'Nothing matches your search.';

  @override
  String get pickerNoOperations =>
      'This style has no operations yet. Ask Dina to add them.';

  @override
  String get timeOutTitle => 'Time out for today?';

  @override
  String get timeOutBody =>
      'Your entries are saved to your record. You can\'t change them after this, and you can\'t time in again today.';

  @override
  String get keepWorking => 'Keep working';

  @override
  String get zeroTitle => 'Time out with no output?';

  @override
  String get zeroBody => 'You recorded no pieces today. Tell Dina why.';

  @override
  String get zeroReasonLabel => 'Reason';

  @override
  String get zeroReasonHint => 'Example: no cut pieces were ready';

  @override
  String get zeroReasonRequired => 'Enter a reason before timing out.';

  @override
  String get submitFailed =>
      'Not saved. Check your internet, then tap Time out again. Your entries are kept.';

  @override
  String get daySubmitted => 'Day recorded';

  @override
  String get todayPaidNote =>
      'Today\'s output is paid. You can see it in History.';

  @override
  String get dayPaidHint => 'You can time in again tomorrow.';

  @override
  String get daySubmittedHint =>
      'You can time in again tomorrow. This day is in Your Output.';

  @override
  String get sampleDataNote =>
      'Sample data for testing the design: nothing is saved yet, and the rates are not final.';

  @override
  String thisWeek(String range) {
    return 'This week · $range';
  }

  @override
  String get estimatedLabel => 'Estimated';

  @override
  String get colPieces => 'Pieces';

  @override
  String get colRate => 'Rate';

  @override
  String get colAmount => 'Amount';

  @override
  String get totalLabel => 'Total';

  @override
  String get ratePending => 'Pending';

  @override
  String get ratePendingNote =>
      'Some operations have no rate yet, so they are not in the total.';

  @override
  String correctedFrom(String was, String now) {
    return 'Changed $was to $now';
  }

  @override
  String zeroDayNote(String reason) {
    return 'No pieces recorded. Reason: $reason';
  }

  @override
  String get noDaysYet =>
      'No days recorded yet. Time in on Record Input to start.';

  @override
  String dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get filterAll => 'All';

  @override
  String get noDaysForFilter => 'No days in this status';

  @override
  String openDayDetails(String date) {
    return 'Open the details for $date';
  }

  @override
  String get closeLabel => 'Close';

  @override
  String get submitShort => 'Submit';

  @override
  String get statusRecorded => 'Recorded';

  @override
  String get statusPaid => 'Paid';

  @override
  String get paidLabel => 'Paid';

  @override
  String get unpaidLabel => 'Not yet paid';

  @override
  String get requestPayment => 'Request payment';

  @override
  String get requestTitle => 'Request payment?';

  @override
  String get requestBody =>
      'Send these days to Dina for review. You can\'t cancel the request after sending.';

  @override
  String get nothingToRequest =>
      'Nothing to request yet. Record output and time out first.';

  @override
  String get todayNotIncluded => 'Today is not included until you time out.';

  @override
  String get waitForPayment =>
      'You can request again after Dina pays this one.';

  @override
  String get requestFailed => 'Not sent. Check your internet and try again.';

  @override
  String get paidHistory => 'Paid history';

  @override
  String get noPaymentsYet => 'No payments yet.';

  @override
  String paidOn(String date) {
    return 'Paid $date';
  }

  @override
  String get requestTotal => 'Total';

  @override
  String get noteLabel => 'Note';

  @override
  String get daysIncluded => 'Days included';

  @override
  String get sampleTools =>
      'Test tools – sample only, removed when the app is connected:';

  @override
  String get sampleDinaCorrects => 'Dina corrects a number';

  @override
  String get sampleDinaPays => 'Dina pays';

  @override
  String seeAllPaid(int count) {
    return 'See all ($count)';
  }

  @override
  String get navHistory => 'History';

  @override
  String historySubtitle(int days) {
    return 'What Dina paid you in the last $days days, newest first.';
  }

  @override
  String get navRequests => 'Requests';

  @override
  String get navEmployees => 'Employees';

  @override
  String get adminHomeSubtitle => 'What needs your attention today.';

  @override
  String get requestsWaiting => 'Payment requests waiting';

  @override
  String pricedSoFar(String amount) {
    return '$amount priced so far';
  }

  @override
  String get todayRecording => 'Recording';

  @override
  String get todayTimedOut => 'Timed out';

  @override
  String get todayNotIn => 'Not timed in';

  @override
  String get warningsTitle => 'Warnings';

  @override
  String ratePendingWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count requests have lines without a price. They can\'t be paid until the Super Admin sets the prices.',
      one: '1 request has a line without a price. It can\'t be paid until the Super Admin sets the price.',
    );
    return '$_temp0';
  }

  @override
  String zeroDaysWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0 with no output (reason given) in waiting requests.';
  }

  @override
  String get noWarnings => 'Nothing needs attention.';

  @override
  String get requestsTitle => 'Payment requests';

  @override
  String get requestsSubtitle =>
      'Review output before paying. Oldest requests first.';

  @override
  String get filterAwaiting => 'Awaiting';

  @override
  String get searchEmployee => 'Search employee';

  @override
  String get noRequestsWaiting => 'No requests waiting.';

  @override
  String ratePendingCount(int count) {
    return '$count without price';
  }

  @override
  String adjustedBy(String name) {
    return 'Adjusted by $name';
  }

  @override
  String get reviewerLabel => 'Reviewing';

  @override
  String get nobodyYet => 'Nobody yet';

  @override
  String get requestTotalLabel => 'Request total';

  @override
  String paidLine(String amount, String date) {
    return 'Paid $amount · $date';
  }

  @override
  String adjustedNote(String date, String amount) {
    return 'Adjusted $date · was $amount';
  }

  @override
  String ratePendingBlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines have',
      one: '1 line has',
    );
    return '$_temp0 no price. Ask the Super Admin to set it before payment.';
  }

  @override
  String otherReviewing(String name) {
    return '$name is reviewing this request. You can look, but you can\'t change or pay it.';
  }

  @override
  String get daysInRequest => 'Days in this request';

  @override
  String get markAsPaid => 'Mark as paid';

  @override
  String get pricedForDay => 'Priced output for this day';

  @override
  String lineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String get operationsRecorded => 'Operations recorded';

  @override
  String lineActions(String operation) {
    return 'Actions for $operation';
  }

  @override
  String get deleteLine => 'Delete';

  @override
  String get addMissingLine => 'Add missing';

  @override
  String get lineFormNote =>
      'The employee will see this change and get a notification.';

  @override
  String get deleteLineTitle => 'Delete this line?';

  @override
  String deleteLineBody(String line) {
    return '$line will be removed. The employee will see this change.';
  }

  @override
  String get addedInReview => 'Added in review';

  @override
  String changedFromLine(String what) {
    return 'Changed from $what';
  }

  @override
  String removedLine(String what) {
    return 'Removed: $what';
  }

  @override
  String get noRateForPaid =>
      'This line has no price. Ask the Super Admin to set it before changing a paid request.';

  @override
  String get notYourRequest => 'Another admin is reviewing this request.';

  @override
  String get markPaidTitle => 'Mark request as paid?';

  @override
  String markPaidBody(String amount, String name) {
    return 'Full payment of $amount to $name. Today\'s date is saved as the paid date. This can\'t be undone.';
  }

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get noteHint => 'e.g. GCash reference';

  @override
  String paidSuccess(String amount, String name) {
    return 'Paid $amount to $name.';
  }

  @override
  String get payFailed =>
      'Not saved. Check your internet and try again. Nothing was paid twice.';

  @override
  String get employeesSubtitle => 'Find an employee and check their records.';

  @override
  String get searchName => 'Search name';

  @override
  String get allJobRoles => 'All job roles';

  @override
  String get noEmployeesMatch => 'No employees match these filters.';

  @override
  String get requestWaitingBadge => 'Request waiting';

  @override
  String get profileReadOnly => 'Read only · managed by the Super Admin';

  @override
  String get unrequestedDays => 'Days not yet requested';

  @override
  String get noUnrequestedDays => 'No days waiting to be requested.';

  @override
  String get noOpenRequest => 'No request waiting.';

  @override
  String get openRequestTitleAdmin => 'Request waiting for payment';

  @override
  String get notSet => 'Not set';

  @override
  String get changedBadge => 'Changed in review';

  @override
  String get todayAll => 'Today · all workers';

  @override
  String get todayLabel => 'Today';

  @override
  String get errAlreadyTimedOut => 'You already timed out today.';

  @override
  String get errDayClosed => 'This day is already saved and can\'t be changed.';

  @override
  String get errOperationNotAllowed =>
      'This operation is not in your job role\'s list.';

  @override
  String get errRatePending =>
      'Some lines have no price yet. Ask the Super Admin to set it first.';

  @override
  String get errAlreadyPaid => 'This request is already paid.';

  @override
  String get loadFailed =>
      'Could not load your data. Check your internet and try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get notSavedTryAgain =>
      'Not saved. Check your internet and try again.';

  @override
  String get noticesTitle => 'Changes by the admin';

  @override
  String get noticesNone => 'No changes yet.';

  @override
  String noticesButton(int count) {
    return 'Changes by the admin ($count new)';
  }

  @override
  String get offlineBar => 'You\'re offline';

  @override
  String get savedOffline => 'Saved offline';

  @override
  String get autoTimeOutBadge => 'Auto time out';

  @override
  String get autoTimeOutReasonText =>
      'Forgot to time out (auto time out at 12:00 AM)';

  @override
  String get timeInOpensAt5 => 'Time in opens at 5:00 AM';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navReports => 'Reports';

  @override
  String get anWorkValue => 'Value of work';

  @override
  String get anWorkDays => 'Work days';

  @override
  String get anUnpaidNow => 'Not paid yet (now)';

  @override
  String anWorkersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count employees',
      one: '1 employee',
    );
    return '$_temp0';
  }

  @override
  String anPaidPeriod(Object amount) {
    return 'Paid in this period: $amount';
  }

  @override
  String anMore(Object percent) {
    return '$percent% more than before';
  }

  @override
  String anLess(Object percent) {
    return '$percent% less than before';
  }

  @override
  String get anSame => 'Same as before';

  @override
  String get anNoCompare => 'Nothing to compare with yet';

  @override
  String anComparedWith(Object from, Object to) {
    return '\"Before\" is $from to $to.';
  }

  @override
  String anUnpricedNote(Object count) {
    return 'Lines without a price are not in the value: $count.';
  }

  @override
  String get anHappened => 'What happened';

  @override
  String get anMeasure => 'Show in the chart';

  @override
  String get anPerDay => 'Output per day';

  @override
  String get anPerWeek => 'Output per week';

  @override
  String get anNoWork => 'No output recorded in this period.';

  @override
  String get anNextWeek => 'What may come next week';

  @override
  String anAbout(Object value) {
    return 'About $value';
  }

  @override
  String anAboutPieces(Object count) {
    return 'About $count pieces';
  }

  @override
  String anForecastHow(Object count) {
    return 'Average of the last $count full weeks. An estimate, not a promise.';
  }

  @override
  String anNotEnough(Object count) {
    return 'Not enough data yet. A prediction needs at least 2 full weeks (Monday to Sunday); there are $count now.';
  }

  @override
  String get anDo => 'What to do';

  @override
  String get anNothingToDo => 'Nothing needs action right now.';

  @override
  String anDoLowOutput(Object name, Object percent) {
    return 'Ask what slowed $name down: $percent% below their usual per day.';
  }

  @override
  String anDoLowOutputZero(Object name, Object percent, Object zeroDays) {
    return 'Ask what slowed $name down: $percent% below their usual per day. Days without output: $zeroDays.';
  }

  @override
  String anDoOperationBehind(
    Object style,
    Object operation,
    Object pieces,
    Object middle,
  ) {
    return 'Put more work on $style · $operation: only $pieces pieces, while the other operations of this style are around $middle.';
  }

  @override
  String anDoForgotTimeOut(Object name, Object count) {
    return 'Remind $name to time out. Times forgotten: $count.';
  }

  @override
  String get anWhy => 'Why it changed';

  @override
  String get anChangeTotal => 'Change in the value of work';

  @override
  String get anFromDays => 'Because of the number of work days';

  @override
  String get anFromPerDay => 'Because of the output per work day';

  @override
  String anBeforeNow(Object before, Object now) {
    return '($before before, $now now)';
  }

  @override
  String get anEmployees => 'Employees against their own usual';

  @override
  String get anLowRule =>
      'Low = 20% or more below the employee\'s own average per day in the 4 weeks before. A day still being recorded is not counted.';

  @override
  String get anPerDayShort => 'Per day';

  @override
  String get anUsual => 'Usual per day';

  @override
  String get anLow => 'Low';

  @override
  String get anNoUsual => 'No usual yet';

  @override
  String get anBehind => 'Behind';

  @override
  String get repContents =>
      'The file has the summary, employees, operations, payments, every output line and every work day of the period.';

  @override
  String get repMaking => 'Making the file…';

  @override
  String get repFailed => 'The file could not be made. Try again.';

  @override
  String get repReportTitle => 'Production and payment report';

  @override
  String get repArchiveTitle => '3-week archive';

  @override
  String repSubtitle(Object from, Object to, Object made) {
    return '$from to $to · Records as of $made';
  }

  @override
  String repPage(Object page, Object pages) {
    return 'Page $page of $pages';
  }

  @override
  String get repNothing => 'Nothing in this period';

  @override
  String get repSummary => 'Summary';

  @override
  String get repItem => 'Item';

  @override
  String get repValue => 'Total';

  @override
  String get repEmployees => 'Employees';

  @override
  String get repOperations => 'Operations';

  @override
  String get repPayments => 'Payments';

  @override
  String get repLines => 'Output lines';

  @override
  String get repDays => 'Work days (detail)';

  @override
  String get repUnpriced => 'Lines without a price';

  @override
  String get repPaidOn => 'Paid on';

  @override
  String get repMethod => 'Method';

  @override
  String get repRequestedOn => 'Requested';

  @override
  String get repPaidBy => 'Paid by';

  @override
  String repAdjusted(Object name, Object amount) {
    return 'Adjusted by $name, was PHP $amount';
  }

  @override
  String get repTimeIn => 'Time in';

  @override
  String get repTimeOut => 'Time out';

  @override
  String get repArchives => 'Automatic 3-week archives';

  @override
  String get repArchivesHelp =>
      'Saved by itself after every 3 full weeks and never changed afterwards. Your records stay in the system.';

  @override
  String get repNoArchives => 'No archive yet.';

  @override
  String get colEmployee => 'Employee';

  @override
  String get colJobRole => 'Job role';

  @override
  String get colWorkerType => 'Worker type';

  @override
  String get colDays => 'Days';

  @override
  String get colStyle => 'Style';

  @override
  String get colOperation => 'Operation';

  @override
  String get colStatus => 'Status';

  @override
  String get colDate => 'Date';

  @override
  String get colNotes => 'Notes';

  @override
  String get colPaid => 'Paid';

  @override
  String get filterPeriod => 'Period';

  @override
  String get periodThisWeek => 'This week (Mon–Sun)';

  @override
  String get periodLastWeek => 'Last week (Mon–Sun)';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get analyticsSubtitle =>
      'How production is going and what to do next.';

  @override
  String get reportsSubtitle => 'Share period records as PDF or Excel.';

  @override
  String anDoPriceMissing(Object style, Object operation, Object count) {
    return 'Ask the Super Admin to set the price of $style · $operation. Lines that can\'t be paid: $count.';
  }

  @override
  String anDoRequestWaiting(Object name, Object days) {
    return 'Review the payment request of $name. Days waiting: $days.';
  }

  @override
  String anSeeAll(Object count) {
    return 'See all ($count)';
  }

  @override
  String get anShowFewer => 'Show fewer';

  @override
  String get repShareIt => 'Share PDF';

  @override
  String get repShareExcel => 'Share Excel';

  @override
  String repSharePdfOf(Object from, Object to) {
    return 'PDF of $from to $to';
  }

  @override
  String repShareExcelOf(Object from, Object to) {
    return 'Excel of $from to $to';
  }

  @override
  String get anOpenRequests => 'Open Requests';

  @override
  String get navInputTab => 'Input';

  @override
  String get navOutputTab => 'Output';

  @override
  String get backToOutput => 'Back to output';

  @override
  String get emptyOutputTitle => 'No output recorded yet';

  @override
  String get emptyRecording => 'Add your work as you finish it.';

  @override
  String get emptyDaySaved => 'This day was saved with no pieces.';

  @override
  String daySavedAt(Object time) {
    return 'Day saved at $time';
  }

  @override
  String get saidTimedIn => 'Timed in. You can now add output.';

  @override
  String get saidOutputSaved => 'Output saved.';

  @override
  String get saidOutputUpdated => 'Output updated.';

  @override
  String get pickerNoStyles => 'No styles yet. Ask Dina to add them.';

  @override
  String get statusAwaiting => 'Awaiting';

  @override
  String get workDays => 'Work days';

  @override
  String get sortBy => 'Sort by';

  @override
  String get allStatuses => 'All statuses';

  @override
  String availableToRequest(Object amount) {
    return '$amount available to request';
  }

  @override
  String availableWithEarlier(Object amount) {
    return '$amount available to request, including earlier weeks';
  }

  @override
  String availableAfterPayment(Object amount) {
    return '$amount can be requested after Dina pays your open request.';
  }

  @override
  String requestWaiting(Object amount) {
    return '$amount requested. Waiting for Dina to pay.';
  }

  @override
  String get requestWaitingNoAmount => 'Payment requested. Waiting for Dina.';

  @override
  String get loadingLabel => 'Loading';

  @override
  String get showFewer => 'Show fewer';

  @override
  String get legalTitle => 'Terms and Privacy';

  @override
  String get legalTerms => 'Terms';

  @override
  String get legalPrivacy => 'Privacy';

  @override
  String legalUpdated(Object date) {
    return 'Updated $date';
  }

  @override
  String get legalSignup => 'By sending this request, you agree to the';

  @override
  String get legalFirstUse => 'By using the app, you agree to the';

  @override
  String get loggingIn => 'Logging in…';

  @override
  String get loggingOut => 'Logging out…';

  @override
  String get leaveTitle => 'Leave without saving?';

  @override
  String get leaveBody => 'Your changes on this page will be lost.';

  @override
  String get leaveDiscard => 'Discard changes';

  @override
  String get nothingAvailable => 'No work days available to request.';

  @override
  String get noOutputToRequest => 'No output to request yet.';

  @override
  String get paymentSentTitle => 'Payment request sent';

  @override
  String get paymentSentBody => 'Dina will review your request.';

  @override
  String get notifications => 'Notifications';

  @override
  String get outputUpdated => 'Output updated';

  @override
  String get outputLineAdded => 'Output line added';

  @override
  String get outputLineRemoved => 'Output line removed';

  @override
  String get workday => 'Workday';

  @override
  String get changedBy => 'Changed by';

  @override
  String get updatedAt => 'Updated at';

  @override
  String get seeWorkday => 'See this workday';

  @override
  String get goBack => 'Go back';

  @override
  String get newLabel => 'New';

  @override
  String get contactPreferences => 'Contact & preferences';

  @override
  String get contactDetails => 'Contact details';

  @override
  String get workLocation => 'Work location';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get savePassword => 'Save password';

  @override
  String get selectAll => 'Select all';

  @override
  String get unselectAll => 'Unselect all';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get deleteLabel => 'Delete';

  @override
  String deleteNoticesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count notifications?',
      one: 'Delete this notification?',
    );
    return '$_temp0';
  }

  @override
  String get deleteNoticesBody =>
      'This only clears your list. Your output stays the same.';

  @override
  String noticesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notifications deleted.',
      one: '1 notification deleted.',
    );
    return '$_temp0';
  }

  @override
  String get noticesNotDeleted =>
      'Not deleted. Check your internet and try again.';

  @override
  String noRecentPayments(int days) {
    return 'No payments in the last $days days.';
  }

  @override
  String requestsPaidSubtitle(int days) {
    return 'Completed payments of the last $days days, newest first.';
  }

  @override
  String get reviewedBy => 'Reviewed by';

  @override
  String get pricedSoFarLabel => 'Priced so far';

  @override
  String get paidForDay => 'Paid output for this day';

  @override
  String get addMissingTitle => 'Add missing output';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get employeeProfile => 'Employee profile';

  @override
  String get estimatedOutput => 'Estimated output';

  @override
  String get noOperations => 'No operations recorded.';

  @override
  String get anNoPrevious => 'No previous period data';

  @override
  String get anNoOutput => 'No output recorded';

  @override
  String get anStyles => 'Styles';

  @override
  String get anStyleNoOutput => 'No output in this period';

  @override
  String anOperationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count operations',
      one: '1 operation',
    );
    return '$_temp0';
  }

  @override
  String get anNoOperations => 'No operations recorded in this period.';

  @override
  String get anIdle => 'Operations without output';

  @override
  String get repNextTitle => 'Next archive';

  @override
  String repNextDates(Object from, Object to, Object on) {
    return '$from – $to · Will be saved on $on';
  }

  @override
  String paidHistoryNote(int days) {
    return 'Payments of the last $days days.';
  }

  @override
  String get viewImage => 'View';

  @override
  String viewImageOf(String name) {
    return 'View image of $name';
  }

  @override
  String imageOf(String name) {
    return 'Image of $name';
  }

  @override
  String get imageLoading => 'Loading the image';

  @override
  String get noImageYet => 'No image yet.';

  @override
  String get imageNoInternet =>
      'Connect to the internet to see this image the first time. After that it opens without internet.';

  @override
  String get imageFailed => 'The image could not be opened.';

  @override
  String get zoomHint => 'Pinch to zoom, drag to move.';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String updateDownloading(String version) {
    return 'Downloading update $version';
  }

  @override
  String updateReady(String version) {
    return 'Update $version is ready.';
  }

  @override
  String get updateNow => 'Update';

  @override
  String get updateCancel => 'Stop the download';

  @override
  String get updateStopped => 'The download stopped.';

  @override
  String get updateStoppedOffline =>
      'The download stopped. Check your internet.';

  @override
  String get updateInstalling => 'Installing. The app closes by itself.';

  @override
  String get updateAllow =>
      'One time only: allow this app to install its updates.';

  @override
  String get updateAllowButton => 'Allow';

  @override
  String get updateNoSpace => 'Not enough free space on this phone.';

  @override
  String get updateNotInstalled => 'The update was not installed. Try again.';
}
