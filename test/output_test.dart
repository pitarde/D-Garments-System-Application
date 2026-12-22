// Module 2 – Record Input and Your Output (UI test version with sample data).
import 'package:d_garments_app/features/home/badges.dart';
import 'package:d_garments_app/core/widgets/toast_host.dart';
import 'package:d_garments_app/core/theme/app_theme.dart';
import 'package:d_garments_app/features/admin/data/admin_repository.dart';
import 'package:d_garments_app/features/output/data/output_repository.dart';
import 'package:d_garments_app/features/auth/auth_controller.dart';
import 'package:d_garments_app/features/auth/data/models.dart';
import 'package:d_garments_app/features/home/home_shell.dart';
import 'package:d_garments_app/features/output/data/output_models.dart';
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:d_garments_app/l10n/generated/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const maria = Profile(
  id: 'u1',
  fullName: 'Maria Reyes',
  email: 'maria@gmail.com',
  role: UserRole.employee,
  workerType: WorkerType.inside,
  jobRoleName: 'Sewer',
);

/// Saturday 19 Dec 2026, 8:00 AM (payroll week Mon 14 – Sun 20).
DateTime now = DateTime(2026, 12, 19, 8);

/// Already signed in as [profile] (no sign-in screens in these tests).
class SignedInAs extends AuthController {
  SignedInAs(this.profile);
  final Profile profile;
  @override
  AuthState build() => SignedIn(profile);
}

Future<ProviderContainer> pumpShell(
  WidgetTester t, {
  Profile profile = maria,
  Size size = const Size(360, 640),
  Locale locale = const Locale('en'),
  SampleBadgeRepository? badgeRepo,
}) async {
  final badges = badgeRepo ?? SampleBadgeRepository();
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      clockProvider.overrideWithValue(() => now),
      submitDelayProvider.overrideWithValue(Duration.zero),
      outputRepositoryProvider.overrideWith(
        (ref) => SampleOutputRepository(clock: ref.read(clockProvider)),
      ),
      adminRepositoryProvider.overrideWith(
        (ref) => SampleAdminRepository(clock: ref.read(clockProvider)),
      ),
      badgeRepositoryProvider.overrideWith((ref) => badges),
      authControllerProvider.overrideWith(() => SignedInAs(profile)),
    ],
  );
  addTearDown(container.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => ToastHost(child: child!),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: HomeShell(key: UniqueKey(), profile: profile),
      ),
    ),
  );
  await t.pumpAndSettle();
  return container;
}

/// Taps a button by its text, scrolling it into view first.
Future<void> tapText(WidgetTester t, String text) async {
  final f = find.text(text).last;
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

/// Picks [value] in the picker field whose label is [label].
Future<void> pick(WidgetTester t, String label, String value) async {
  await t.tap(find.bySemanticsLabel(RegExp('^$label: ')));
  await t.pumpAndSettle();
  await t.tap(find.text(value).last);
  await t.pumpAndSettle();
}

/// Adds one entry through the form (style and operation via the
/// pickers; null keeps what the form remembered).
Future<void> addEntry(
  WidgetTester t, {
  String? style = 'Polo Straight',
  required String operation,
  required String pieces,
}) async {
  await t.tap(find.byTooltip('Add output'));
  await t.pumpAndSettle();
  if (style != null) {
    await t.tap(find.bySemanticsLabel(RegExp('^Style: ')));
    await t.pumpAndSettle();
    await t.tap(find.text(style).last);
    await t.pumpAndSettle();
  }
  await t.tap(find.bySemanticsLabel(RegExp('^Operation: ')));
  await t.pumpAndSettle();
  await t.enterText(find.widgetWithText(TextField, 'Search'), operation);
  await t.pumpAndSettle();
  await t.tap(find.text(operation).last);
  await t.pumpAndSettle();
  await t.enterText(find.widgetWithText(TextField, 'Finished pieces'), pieces);
  await t.tap(find.text('Save output'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets(
    'Employee sees Record Input, Your Output and Profile; Dina sees Home',
    (t) async {
      await pumpShell(t);
      expect(find.text('Record Input'), findsWidgets);
      expect(find.text('Your Output'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Hello, Maria Reyes'), findsOneWidget);
      expect(find.text('Not timed in yet'), findsOneWidget);

      await pumpShell(
        t,
        profile: const Profile(
          id: 'd',
          fullName: 'Dina',
          email: 'dina@gmail.com',
          role: UserRole.admin,
        ),
      );
      expect(find.text('Home'), findsWidgets);
      expect(find.text('Requests'), findsOneWidget);
      expect(find.text('Employees'), findsOneWidget);
      expect(find.text('Record Input'), findsNothing);
    },
  );

  testWidgets('Time in, add, edit, then time out & submit once', (t) async {
    final c = await pumpShell(t);
    expect(find.byTooltip('Add output'), findsNothing); // time in first
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    expect(find.text('Recording today'), findsOneWidget);
    expect(find.textContaining('Time in · 8:00'), findsOneWidget);

    // Form checks: nothing chosen -> messages, nothing saved.
    await t.tap(find.byTooltip('Add output'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save output'));
    await t.pumpAndSettle();
    expect(find.text('Enter a whole number above 0.'), findsOneWidget);
    await tapText(t, 'Cancel');
    expect(c.read(outputControllerProvider).today.entries, isEmpty);

    await addEntry(t, operation: 'Attach Sleeve', pieces: '48');
    await addEntry(t, style: null, operation: 'Side Close', pieces: '30');
    expect(find.text('2 entries'), findsOneWidget);
    // The second entry remembered Polo Straight; no boss anywhere (Ken).
    expect(find.text('Polo Straight'), findsNWidgets(2));
    expect(find.textContaining('Boss'), findsNothing);

    // Edit the second entry.
    await t.ensureVisible(find.bySemanticsLabel('Edit Side Close'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Edit Side Close'));
    await t.pumpAndSettle();
    expect(find.text('Edit output'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'Finished pieces'), '36');
    await t.tap(find.text('Save output'));
    await t.pumpAndSettle();
    expect(find.text('36 pieces'), findsOneWidget);

    // Time out: summary first; Keep working changes nothing.
    await tapText(t, 'Time out');
    expect(find.text('Time out?'), findsOneWidget);
    expect(find.text('84 pieces'), findsOneWidget);
    await tapText(t, 'Keep working');
    expect(c.read(outputControllerProvider).today.status, DayStatus.recording);

    now = DateTime(2026, 12, 19, 17, 5);
    await tapText(t, 'Time out');
    await tapText(t, 'Submit');
    final day = c.read(outputControllerProvider).today;
    expect(day.status, DayStatus.recorded);
    expect(find.textContaining('Day saved at 5:05'), findsOneWidget);
    expect(find.text('Recorded'), findsOneWidget);
    // Read-only now; no second session today.
    expect(find.byTooltip('Add output'), findsNothing);
    expect(find.text('Time in'), findsNothing);
    expect(find.bySemanticsLabel('Edit Side Close'), findsNothing);
    c.read(outputControllerProvider.notifier).timeIn();
    expect(c.read(outputControllerProvider).today.status, DayStatus.recorded);
    now = DateTime(2026, 12, 19, 8);
  });

  testWidgets(
    'Changing the style clears the operation; a style with no operations says so',
    (t) async {
      await pumpShell(t);
      await t.tap(find.text('Time in'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Add output'));
      await t.pumpAndSettle();
      // Style first, then the operation (Ken: no boss field).
      expect(find.bySemanticsLabel(RegExp('^Boss')), findsNothing);
      expect(find.bySemanticsLabel('Style: Choose a style'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Operation: Choose a style first'),
        findsOneWidget,
      );
      await t.tap(find.bySemanticsLabel(RegExp('^Style: ')));
      await t.pumpAndSettle();
      expect(find.text('Polo Jack'), findsOneWidget); // every style is listed
      await t.tap(find.text('Polo Straight').last);
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel(RegExp('^Operation: ')));
      await t.pumpAndSettle();
      expect(find.text('Operations for Polo Straight'), findsOneWidget);
      // A Sewer cannot pick a Trimmer/Folder operation.
      await t.enterText(find.widgetWithText(TextField, 'Search'), 'qc');
      await t.pumpAndSettle();
      expect(find.text('QC'), findsNothing);
      await t.enterText(find.widgetWithText(TextField, 'Search'), 'button h');
      await t.pumpAndSettle();
      await t.tap(find.text('Button Hole').last);
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Operation: Button Hole'), findsOneWidget);

      await t.tap(find.bySemanticsLabel(RegExp('^Style: ')));
      await t.pumpAndSettle();
      await t.tap(find.text('Garter Pants').last);
      await t.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Operation: Choose an operation'),
        findsOneWidget,
      );
      await t.tap(find.bySemanticsLabel(RegExp('^Operation: ')));
      await t.pumpAndSettle();
      expect(
        find.text('This style has no operations yet. Ask Dina to add them.'),
        findsOneWidget,
      );
      await tapText(t, 'Cancel');
    },
  );

  testWidgets('A style + operation has one price (no boss)', (t) async {
    await pumpShell(t);
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    await addEntry(t, operation: 'Collar Prep to Body', pieces: '10');
    await t.tap(find.text('Your Output'));
    await t.pumpAndSettle();
    expect(find.text('₱60.00'), findsWidgets); // 10 x 6.00
  });

  testWidgets('A day with no output needs a reason, and the reason is sent', (
    t,
  ) async {
    final c = await pumpShell(t);
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    await tapText(t, 'Time out');
    expect(find.text('Time out with no output?'), findsOneWidget);
    await tapText(t, 'Submit'); // empty reason
    expect(find.text('Enter a reason before timing out.'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'No cut pieces were ready');
    await tapText(t, 'Submit');
    final day = c.read(outputControllerProvider).today;
    expect(day.status, DayStatus.recorded);
    expect(day.zeroReason, 'No cut pieces were ready');
    expect(
      find.textContaining('Reason: No cut pieces were ready'),
      findsOneWidget,
    );
  });

  testWidgets('Offline: recording keeps working and syncs when back online', (
    t,
  ) async {
    final c = await pumpShell(t);
    final repo = c.read(outputRepositoryProvider) as SampleOutputRepository;
    repo.offline = true;
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    expect(find.text("You're offline"), findsOneWidget);
    expect(find.text('Recording today'), findsOneWidget);
    await addEntry(t, operation: 'Pocket', pieces: '12');
    expect(find.text('Pocket'), findsOneWidget);
    expect(find.textContaining('saved on this phone'), findsOneWidget);
    await tapText(t, 'Time out');
    await tapText(t, 'Submit');
    var s = c.read(outputControllerProvider);
    expect(s.today.status, DayStatus.recorded);
    expect(s.pendingCount, 3); // time in, the line, time out
    expect(repo.sent, isEmpty);

    // Request payment needs the internet: a toast says so.
    await t.tap(find.text('Your Output'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Request payment'));
    await t.pumpAndSettle();
    await tapText(t, 'Send request');
    expect(
      find.text('Not sent. Check your internet and try again.'),
      findsOneWidget,
    );

    // Back online 30 minutes later: sent in order, once, with the phone's
    // time, and marked as recorded offline.
    repo.offline = false;
    now = now.add(const Duration(minutes: 30));
    await c.read(outputControllerProvider.notifier).sync();
    await t.pumpAndSettle();
    expect(find.text("You're offline"), findsNothing);
    s = c.read(outputControllerProvider);
    expect(s.pendingCount, 0);
    expect(repo.sent.single, endsWith('offline'));
    final today = repo.cached()!.days.first;
    expect(today.status, DayStatus.recorded);
    expect(today.timeIn, DateTime(2026, 12, 19, 8)); // the phone's time
    expect(today.entries.single.pieces, 12);
    now = DateTime(2026, 12, 19, 8);
  });

  /// Opens a day's details pop-up from its card.
  Future<void> openDay(WidgetTester t, String date) async {
    await t.ensureVisible(find.text(date).first);
    await t.pumpAndSettle();
    await t.tap(find.text(date).first);
    await t.pumpAndSettle();
  }

  Future<void> closePopup(WidgetTester t) async {
    await t.tap(find.text('Close'));
    await t.pumpAndSettle();
  }

  testWidgets(
    'Your Output: week total, details pop-up, rate pending, zero day',
    (t) async {
      await pumpShell(t);
      await t.tap(find.text('Your Output'));
      await t.pumpAndSettle();
      expect(find.text('This week · Dec 14 – Dec 20'), findsOneWidget);
      // Days are closed cards; details open in a pop-up.
      expect(find.text('Attach Sleeve'), findsNothing);
      expect(find.byType(Dialog), findsNothing);

      // Fri, Dec 18: 48 x 1.00 + 36 x 1.00; Hemming of Polo Jack has no rate
      // -> Rate pending, left out of the total.
      await openDay(t, 'Fri, Dec 18');
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('Attach Sleeve'), findsOneWidget);
      expect(find.text('₱84.00'), findsWidgets);
      expect(find.text('Rate pending'), findsOneWidget);
      expect(
        find.text(
          'Some operations have no rate yet, so they are not in the total.',
        ),
        findsOneWidget,
      );
      await closePopup(t);
      expect(find.byType(Dialog), findsNothing);

      // Zero-output day shows the reason.
      await openDay(t, 'Wed, Dec 16');
      expect(
        find.text(
          'No pieces recorded. Reason: No cut pieces were ready today.',
        ),
        findsOneWidget,
      );
      await closePopup(t);
    },
  );

  testWidgets('Your Output filters by status and starts on All', (t) async {
    await pumpShell(t);
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    await t.tap(find.text('Your Output'));
    await t.pumpAndSettle();
    // Chips starting on All; paid days are not on this screen.
    // Today recording + 3 recorded sample days.
    expect(find.text('All (4)'), findsOneWidget);
    expect(find.text('Recording (1)'), findsOneWidget);
    expect(find.text('Recorded (3)'), findsOneWidget);
    expect(find.text('Awaiting Dina (0)'), findsOneWidget);
    expect(find.textContaining('Paid'), findsNothing);
    expect(find.textContaining('Corrected'), findsNothing);
    expect(find.text('Sat, Dec 19'), findsOneWidget);
    expect(find.text('Tue, Dec 15'), findsNothing); // paid

    await tapText(t, 'Recorded (3)');
    expect(find.text('Sat, Dec 19'), findsNothing);
    expect(find.text('Thu, Dec 17'), findsOneWidget);

    await tapText(t, 'Awaiting Dina (0)');
    expect(find.text('No days with this status.'), findsOneWidget);

    // Leaving and coming back starts on All again.
    await t.tap(find.text('Profile'));
    await t.pumpAndSettle();
    await t.tap(find.text('Your Output'));
    await t.pumpAndSettle();
    expect(find.text('Sat, Dec 19'), findsOneWidget);
    expect(find.text('Thu, Dec 17'), findsOneWidget);
  });

  testWidgets('History lists only paid: 10 newest, then See all', (t) async {
    await pumpShell(t);
    await t.tap(find.text('History'));
    await t.pumpAndSettle();
    // Not real time: pull down to refresh (no refresh button).
    expect(find.byType(RefreshIndicator), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsNothing);
    await t.fling(find.text('History').last, const Offset(0, 400), 1000);
    await t.pumpAndSettle();
    expect(find.text('Unpaid balance'), findsNothing);
    expect(find.byTooltip('Request payment'), findsNothing);
    expect(find.text('Paid Wed, Dec 16'), findsOneWidget);
    expect(find.text('₱289.60'), findsOneWidget); // 50 + 120x1.08 + 70 + 40
    await tapText(t, 'Paid Sat, Dec 12');
    expect(find.text('GCash ref 0012345'), findsOneWidget);
    await closePopup(t);
    // A paid day shows Dina's change in its details, without "Dina".
    await tapText(t, 'Paid Wed, Dec 16');
    await tapText(t, 'Mon, Dec 14');
    expect(find.text('Changed 72 to 70'), findsOneWidget);
    expect(find.textContaining('Dina changed'), findsNothing);
    await tapText(t, 'Close');
    await tapText(t, 'Close');
    // 13 payments: the 10 newest here, the rest under See all.
    expect(find.text('Paid Thu, Nov 19'), findsNothing);
    await tapText(t, 'See all (13)');
    expect(find.text('Paid history'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Paid Thu, Nov 19'), 300);
    expect(find.text('Paid Thu, Nov 19'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
  });

  testWidgets('Round Request payment on Your Output: ask, send, Dina pays', (
    t,
  ) async {
    final c = await pumpShell(t);
    await t.tap(find.text('Your Output'));
    await t.pumpAndSettle();
    // Not yet paid this week: Fri 84.00 (Polo Jack Hemming: rate pending)
    // + Thu 210.00 (30 x 6.00 + 60 x 0.50) + Wed zero day.
    expect(find.text('₱294.00'), findsOneWidget);
    final round = find.byTooltip('Request payment');
    expect(round, findsOneWidget);
    expect(find.text('Request payment'), findsNothing); // icon only

    await t.tap(round);
    await t.pumpAndSettle();
    expect(find.text('Request payment?'), findsOneWidget);
    expect(find.textContaining('3 days (₱294.00)'), findsOneWidget);
    // Same layout as Add output: Cancel (red) left, Send request right.
    final cancel = t.getCenter(find.text('Cancel'));
    final send = t.getCenter(find.text('Send request'));
    expect(cancel.dx, lessThan(send.dx));
    expect(cancel.dy, closeTo(send.dy, 1));
    await tapText(t, 'Cancel');
    expect(c.read(outputControllerProvider).openRequest, isNull);

    await t.tap(round);
    await t.pumpAndSettle();
    await tapText(t, 'Send request');
    var s = c.read(outputControllerProvider);
    expect(s.openRequest!.dates, hasLength(3));
    expect(s.requestableDays, isEmpty);
    expect(find.text('Awaiting Dina (3)'), findsOneWidget);

    // Pressing again explains why it cannot be sent now.
    await t.tap(round);
    await t.pumpAndSettle();
    expect(
      find.text('You can request again after Dina pays this one.'),
      findsOneWidget,
    );
    await t.pumpAndSettle(const Duration(seconds: 5));

    // Dina (sample stand-in) lowers Thu's Collar Prep to Body 30 -> 28. The
    // day stays Awaiting Dina; the change shows only in its details, and the
    // employee gets a notice (bell with a count).
    final repo = c.read(outputRepositoryProvider) as SampleOutputRepository;
    repo.sampleDinaCorrects();
    // Arrives in REAL TIME: no refresh pressed by the employee.
    repo.pushChange();
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.byTooltip('Changes by the admin (1 new)'), findsOneWidget);
    await t.tap(find.byTooltip('Changes by the admin (1 new)'));
    await t.pumpAndSettle();
    expect(
      find.text('Dina Pitarde changed your output on Thu, Dec 17.'),
      findsOneWidget,
    );
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    expect(find.byTooltip('Changes by the admin'), findsOneWidget); // read
    expect(find.textContaining('Corrected'), findsNothing);
    expect(find.text('₱282.00'), findsOneWidget);
    await openDay(t, 'Thu, Dec 17');
    expect(find.text('Changed 30 to 28'), findsOneWidget);
    await closePopup(t);

    // Dina (sample stand-in) pays in full -> the days leave Your Output.
    repo.sampleDinaPays(method: PayMethod.cash);
    repo.pushChange(); // real time
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    s = c.read(outputControllerProvider);
    expect(s.openRequest, isNull);
    expect(find.text('Thu, Dec 17'), findsNothing);
    expect(find.text('₱0.00'), findsOneWidget);
    await t.tap(round);
    await t.pumpAndSettle();
    expect(
      find.text('Nothing to request yet. Time out a day first.'),
      findsOneWidget,
    );
    await t.pumpAndSettle(const Duration(seconds: 5));
    await t.tap(find.text('History'));
    await t.pumpAndSettle();
    expect(find.text('Paid Sat, Dec 19'), findsOneWidget);
  });

  test('Dina always pays the full total', () async {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        clockProvider.overrideWithValue(() => now),
        submitDelayProvider.overrideWithValue(Duration.zero),
        outputRepositoryProvider.overrideWith(
          (ref) => SampleOutputRepository(clock: ref.read(clockProvider)),
        ),
        adminRepositoryProvider.overrideWith(
          (ref) => SampleAdminRepository(clock: ref.read(clockProvider)),
        ),
      ],
    );
    addTearDown(c.dispose);
    final ctrl = c.read(outputControllerProvider.notifier);
    await ctrl.refresh();
    expect(await ctrl.requestPayment(), isTrue);
    expect(await ctrl.requestPayment(), isFalse); // one open request only
    final open = c.read(outputControllerProvider).openRequest!;
    expect(
      c.read(outputControllerProvider).totalOf(open, sampleCatalog),
      closeTo(294, 0.001),
    );
    (c.read(outputRepositoryProvider) as SampleOutputRepository).sampleDinaPays(
      method: PayMethod.cash,
    );
    await ctrl.refresh();
    final s = c.read(outputControllerProvider);
    expect(s.openRequest, isNull);
    expect(s.balance(sampleCatalog), 0);
    expect(s.requests.first.isPaid, isTrue);
    expect(ctrl.canRequest, isFalse); // nothing left to request
  });

  test('New days after a request go to the next request', () async {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        clockProvider.overrideWithValue(() => now),
        submitDelayProvider.overrideWithValue(Duration.zero),
        outputRepositoryProvider.overrideWith(
          (ref) => SampleOutputRepository(clock: ref.read(clockProvider)),
        ),
        adminRepositoryProvider.overrideWith(
          (ref) => SampleAdminRepository(clock: ref.read(clockProvider)),
        ),
      ],
    );
    addTearDown(c.dispose);
    final ctrl = c.read(outputControllerProvider.notifier);
    await ctrl.refresh();
    await ctrl.requestPayment();
    await ctrl.timeIn();
    await ctrl.saveEntry(
      style: 'Polo Straight',
      operation: 'Pocket',
      pieces: 10,
    );
    await ctrl.timeOut();
    final s = c.read(outputControllerProvider);
    expect(s.today.status, DayStatus.recorded);
    expect(s.requestableDays.single.date, s.today.date);
    expect(s.openRequest!.dates, hasLength(3)); // today not added
    expect(ctrl.canRequest, isFalse); // wait for Dina to pay
  });

  testWidgets('Time out pop-up keeps its size; 20 outputs scroll', (t) async {
    final c = await pumpShell(t, size: const Size(412, 915));
    final ctrl = c.read(outputControllerProvider.notifier);
    await ctrl.timeIn();
    for (var i = 1; i <= 20; i++) {
      // 20 different operations (the same one would be one line, M2-11).
      await ctrl.saveEntry(
        style: 'Polo Straight',
        operation: 'Operation $i',
        pieces: i,
      );
    }
    await t.pumpAndSettle();
    await tapText(t, 'Time out');
    expect(find.text('20 entries'), findsWidgets);
    expect(find.text('Scroll to see all outputs.'), findsOneWidget);
    final list = find.descendant(
      of: find.byType(Dialog),
      matching: find.byType(ListView),
    );
    expect(t.getSize(list).height, lessThanOrEqualTo(540));
    final dialog = t.getSize(
      find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first,
    );
    expect(dialog.height, lessThanOrEqualTo(915 * 0.85));
    expect(t.getSize(list).height, greaterThan(400)); // about 10 rows
    await t.tap(find.text('Keep working'));
    await t.pumpAndSettle();
  });

  testWidgets('Today shows at the top of Your Output', (t) async {
    await pumpShell(t);
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    await addEntry(t, operation: 'Collar Prep to Body', pieces: '10');
    await t.tap(find.text('Your Output'));
    await t.pumpAndSettle();
    expect(find.text('Sat, Dec 19'), findsOneWidget);
    expect(find.text('₱60.00'), findsWidgets); // 10 x 6.00
    await openDay(t, 'Sat, Dec 19');
    expect(
      find.text('Still recording. Time out on Record Input to save this day.'),
      findsOneWidget,
    );
  });

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    testWidgets(
      'Fits ${size.width.toInt()}x${size.height.toInt()} in English and Filipino',
      (t) async {
        for (final locale in const [Locale('en'), Locale('fil')]) {
          final c = await pumpShell(t, size: size, locale: locale);
          expect(t.takeException(), isNull);
          c.read(outputControllerProvider.notifier).timeIn();
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          await t.tap(find.byIcon(Icons.receipt_long_outlined));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          await t.ensureVisible(find.byType(ChoiceChip).at(2));
          await t.pumpAndSettle();
          await t.tap(find.byType(ChoiceChip).at(2));
          await t.pumpAndSettle();
          await t.ensureVisible(find.byIcon(Icons.chevron_right).first);
          await t.pumpAndSettle();
          await t.tap(find.byIcon(Icons.chevron_right).first);
          await t.pumpAndSettle();
          expect(find.byType(Dialog), findsOneWidget);
          expect(t.takeException(), isNull);
          await t.tap(find.byType(OutlinedButton).last);
          await t.pumpAndSettle();
          // The Request payment pop-up fits too.
          await t.tap(find.byIcon(Icons.payments_outlined));
          await t.pumpAndSettle();
          expect(find.byType(Dialog), findsOneWidget);
          expect(t.takeException(), isNull);
          await t.tap(
            find.descendant(
              of: find.byType(Dialog),
              matching: find.byType(OutlinedButton),
            ),
          );
          await t.pumpAndSettle();
          await t.tap(find.byIcon(Icons.history));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
      },
    );
  }

  group('Operations by job role (Ken, 2026-12-19)', () {
    List<String> ops(String? role) =>
        sampleCatalog.forJobRole(role).operationsFor('Polo Straight');

    test('Trimmer/Folder sees only Marking, Trim, Packing and QC', () {
      // A–Z (Ken's M3-17 note).
      expect(ops('Trimmer/Folder'), ['Marking', 'Packing', 'QC', 'Trim']);
    });
    test('Sewer sees the other 10, never the Trimmer/Folder ones', () {
      expect(ops('Sewer'), hasLength(10));
      expect(ops('Sewer'), isNot(contains('Trim')));
      expect(ops('Sewer'), contains('Hemming'));
    });
    test('All Around sees all 14', () {
      expect(ops('All Around'), hasLength(14));
    });
    test('An unknown job role sees nothing to record', () {
      expect(ops(null), isEmpty);
    });
    test('Rates stay the same after filtering', () {
      expect(
        sampleCatalog
            .forJobRole('Trimmer/Folder')
            .rateFor('Polo Straight', 'Trim'),
        0.83,
      );
    });
  });
}
