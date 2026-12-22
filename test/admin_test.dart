// Admin (Dina) screens – Module 2 UI test version with sample data.
import 'package:d_garments_app/features/home/badges.dart';
import 'package:d_garments_app/core/widgets/toast_host.dart';
import 'package:d_garments_app/core/theme/app_theme.dart';
import 'package:d_garments_app/features/admin/data/admin_repository.dart';
import 'package:d_garments_app/features/output/data/output_repository.dart';
import 'package:d_garments_app/features/admin/admin_controller.dart';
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
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'output_test.dart' as o;

import 'package:material_ui/material_ui.dart';

const dina = Profile(
  id: 'd1',
  fullName: 'Dina Pitarde',
  email: 'dina@gmail.com',
  role: UserRole.admin,
);

/// Saturday 19 Dec 2026, 8:00 AM.
DateTime now = DateTime(2026, 12, 19, 8);

ProviderContainer makeContainer([
  List<Override> more = const [],
  AuthController Function()? auth,
]) => ProviderContainer(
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
    badgeRepositoryProvider.overrideWith((ref) => SampleBadgeRepository()),
    authControllerProvider.overrideWith(auth ?? () => o.SignedInAs(dina)),
    ...more,
  ],
);

Future<ProviderContainer> pumpAdmin(
  WidgetTester t, {
  Size size = const Size(400, 800),
  Locale locale = const Locale('en'),
  List<Override> overrides = const [],
  AuthController Function()? auth,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final container = makeContainer(overrides, auth);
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
        home: HomeShell(key: UniqueKey(), profile: dina),
      ),
    ),
  );
  await t.pumpAndSettle();
  return container;
}

Future<void> tapText(WidgetTester t, String text) async {
  final f = find.text(text).last;
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> openTab(WidgetTester t, String label) async {
  await t.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await t.pumpAndSettle();
}

FilledButton mainButton(WidgetTester t, String label) => t.widget<FilledButton>(
  find.ancestor(of: find.text(label), matching: find.byType(FilledButton)),
);

void main() {
  testWidgets(
    'Dina has Home, Requests, Employees, Analytics and Profile; Home overview',
    (t) async {
      await pumpAdmin(t);
      for (final tab in [
        'Home',
        'Requests',
        'Employees',
        'Analytics',
        'Profile',
      ]) {
        expect(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(tab),
          ),
          findsOneWidget,
        );
      }
      expect(find.text('Hello, Dina Pitarde'), findsOneWidget);
      expect(find.text('Payment requests waiting'), findsOneWidget);
      expect(find.text('3'), findsWidgets); // 3 waiting; 3 recording
      // Maria 210 + 67, Ana 120x0.83 + 120x0.83, Joel QC 50x0.42 (Polo Jack
      // line has no rate) = 277 + 199.20 + 21 = 497.20.
      expect(find.text('₱497.20 priced so far'), findsOneWidget);
      expect(
        find.textContaining('1 request has a line without a price'),
        findsOneWidget,
      );
      expect(find.textContaining('1 day with no output'), findsOneWidget);
      // Inside and outside workers both time in (Ken): Recording 4 (Maria,
      // Joel, Ana, Ben), Timed out 1 (Liza), Not timed in 2 (Mark, Rhea).
      expect(find.text('Today · all workers'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);

      await tapText(t, 'Payment requests waiting');
      expect(find.text('Payment requests'), findsOneWidget);
    },
  );

  testWidgets('Requests: Awaiting oldest first, Paid 10 then See all, search', (
    t,
  ) async {
    await pumpAdmin(t);
    await openTab(t, 'Requests');
    expect(find.text('Awaiting (3)'), findsOneWidget);
    expect(find.text('Paid (12)'), findsOneWidget);
    final maria = t.getTopLeft(find.text('Maria Reyes')).dy;
    final ana = t.getTopLeft(find.text('Ana Santos')).dy;
    final joel = t.getTopLeft(find.text('Joel Lim')).dy;
    expect(maria < ana && ana < joel, isTrue); // oldest request first
    expect(find.text('1 without price'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'joel');
    await t.pumpAndSettle();
    expect(find.text('Maria Reyes'), findsNothing);
    expect(find.text('Joel Lim'), findsOneWidget);
    await t.enterText(find.byType(TextField), '');
    await t.pumpAndSettle();

    await tapText(t, 'Paid (12)');
    expect(find.text('See all (12)'), findsOneWidget);
    expect(find.text('Adjusted by Rosa Cruz'), findsOneWidget);
    await tapText(t, 'See all (12)');
    expect(find.text('Paid history'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    // The chosen chip is kept after coming back.
    expect(find.text('See all (12)'), findsOneWidget);
  });

  testWidgets('Review: edit, add, delete lines, then Mark as paid', (t) async {
    final c = await pumpAdmin(t);
    await openTab(t, 'Requests');
    await tapText(t, 'Maria Reyes');
    // Opening claims the request for Dina.
    expect(find.text('Dina Pitarde'), findsOneWidget);
    expect(find.text('₱277.00'), findsOneWidget);
    expect(find.text('0917 123 4567'), findsOneWidget); // GCash number
    expect(mainButton(t, 'Mark as paid').onPressed, isNotNull);

    // Day pop-up: information first; Edit/Delete behind the line menu.
    await tapText(t, 'Fri, Dec 18');
    expect(find.text('Priced output for this day'), findsOneWidget);
    expect(find.text('Edit line'), findsNothing);
    await t.tap(find.byTooltip('Actions for Collar Prep to Body'));
    await t.pumpAndSettle();
    await tapText(t, 'Edit line');
    expect(find.text('Edit output line'), findsOneWidget);
    expect(find.text('Delete entry'), findsNothing); // delete is in the menu
    await t.enterText(find.widgetWithText(TextField, 'Finished pieces'), '28');
    await tapText(t, 'Save output');
    expect(find.text('Changed 30 to 28'), findsOneWidget);
    expect(find.text('₱198.00'), findsWidgets); // 28x6 + 60x0.5

    // Add a forgotten line.
    await tapText(t, 'Add missing line');
    expect(find.bySemanticsLabel(RegExp('^Boss')), findsNothing);
    await t.tap(find.bySemanticsLabel(RegExp('^Style: ')));
    await t.pumpAndSettle();
    await tapText(t, 'Polo Straight');
    await t.tap(find.bySemanticsLabel(RegExp('^Operation: ')));
    await t.pumpAndSettle();
    // A Sewer's job role: no Trimmer/Folder operations.
    await t.enterText(find.widgetWithText(TextField, 'Search'), 'qc');
    await t.pumpAndSettle();
    expect(find.text('QC'), findsNothing);
    await t.enterText(find.widgetWithText(TextField, 'Search'), 'hem');
    await t.pumpAndSettle();
    await tapText(t, 'Hemming');
    await t.enterText(find.widgetWithText(TextField, 'Finished pieces'), '10');
    await tapText(t, 'Save output');
    expect(find.text('Added in review'), findsOneWidget);

    // Delete a line: asks first (Cancel left, Delete right, red).
    await t.tap(find.byTooltip('Actions for Join Shoulder'));
    await t.pumpAndSettle();
    await tapText(t, 'Delete line');
    expect(find.text('Delete this line?'), findsOneWidget);
    expect(
      t.getCenter(find.text('Cancel')).dx,
      lessThan(t.getCenter(find.text('Delete line').last).dx),
    );
    await tapText(t, 'Delete line');
    expect(find.text('Removed: Join Shoulder · 60 pieces'), findsOneWidget);
    await tapText(t, 'Close');

    // 28x6 + 10x1.5 = 183 for Fri; Thu 67 -> 250.
    expect(find.text('₱250.00'), findsOneWidget);
    await tapText(t, 'Mark as paid');
    expect(find.text('Mark request as paid?'), findsOneWidget);
    expect(find.textContaining('₱250.00 to Maria Reyes'), findsOneWidget);
    expect(find.textContaining('GCash number: 0917 123 4567'), findsOneWidget);
    await t.enterText(
      find.widgetWithText(TextField, 'Note (optional)'),
      'ref 9',
    );
    await tapText(t, 'Mark as paid');
    final r = c.read(adminControllerProvider).request('r-maria');
    expect(r.isPaid, isTrue);
    expect(r.method, PayMethod.gcash);
    expect(r.note, 'ref 9');
    expect(r.paidAmount, 250);
    expect(r.days.every((d) => d.status == DayStatus.paid), isTrue);
    expect(find.text('Paid ₱250.00 to Maria Reyes.'), findsOneWidget);
    expect(find.text('Mark as paid'), findsNothing); // no pay button now
  });

  testWidgets('Another admin reviewing: look only, no pay, no edits', (
    t,
  ) async {
    await pumpAdmin(t);
    await openTab(t, 'Requests');
    await tapText(t, 'Ana Santos');
    expect(find.textContaining('Rosa Cruz is reviewing'), findsOneWidget);
    expect(mainButton(t, 'Mark as paid').onPressed, isNull);
    await tapText(t, 'Thu, Dec 17');
    expect(
      find.text('No pieces recorded. Reason: No cut pieces were ready today.'),
      findsWidgets,
    );
    expect(find.text('Add missing line'), findsNothing);
    expect(find.byTooltip(RegExp('^Actions for')), findsNothing);
  });

  testWidgets(
    'A line without a price blocks payment; outside workers time in too',
    (t) async {
      await pumpAdmin(t);
      await openTab(t, 'Requests');
      await tapText(t, 'Joel Lim');
      expect(
        find.text(
          '1 line has no price. Ask the Super Admin to set it before payment.',
        ),
        findsOneWidget,
      );
      expect(mainButton(t, 'Mark as paid').onPressed, isNull);
      expect(find.textContaining('Time in 8:00'), findsWidgets);
    },
  );

  testWidgets('Offline: Dina keeps seeing the data; paying waits (toast)', (
    t,
  ) async {
    final c = await pumpAdmin(t);
    final repo = c.read(adminRepositoryProvider) as SampleAdminRepository;
    await openTab(t, 'Requests');
    await tapText(t, 'Maria Reyes');
    repo.offline = true;
    await tapText(t, 'Mark as paid');
    await tapText(t, 'Mark as paid');
    expect(
      find.text('Not saved. Check your internet and try again.'),
      findsOneWidget,
    );
    expect(find.text('Maria Reyes'), findsOneWidget); // still shown
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.text("You're offline"), findsOneWidget); // above the nav bar
    expect(find.text('Maria Reyes'), findsOneWidget);
    expect(c.read(adminControllerProvider).request('r-maria').isPaid, isFalse);
    // Back online: a change elsewhere arrives in real time.
    repo.offline = false;
    repo.pushChange();
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.text("You're offline"), findsNothing);
  });

  test('Paid output can be adjusted; a missing price blocks it', () async {
    final c = makeContainer();
    addTearDown(c.dispose);
    final ctrl = c.read(adminControllerProvider.notifier);
    await ctrl.refresh();
    final before = c.read(adminControllerProvider).request('p2');
    final line = before.days.first.entries.first;
    expect(
      await ctrl.saveLine(
        requestId: 'p2',
        dayIndex: 0,
        entryId: line.id,
        style: line.style,
        operation: line.operation,
        pieces: line.pieces + 10,
        me: 'Dina Pitarde',
      ),
      AdminChange.ok,
    );
    final after = c.read(adminControllerProvider).request('p2');
    expect(after.adjustedBy, 'Dina Pitarde');
    expect(after.previousAmount, before.paidAmount);
    expect(after.paidAmount, before.paidAmount! + 10); // Attach Sleeve 1.00
    expect(after.paidAt, before.paidAt); // original paid date kept
    // Polo Jack has no rates: the paid record can't be recalculated.
    expect(
      await ctrl.saveLine(
        requestId: 'p2',
        dayIndex: 0,
        entryId: line.id,
        style: 'Polo Jack',
        operation: 'Hemming',
        pieces: 5,
        me: 'Dina Pitarde',
      ),
      AdminChange.noRateForPaid,
    );
    expect(
      c.read(adminControllerProvider).request('p2').paidAmount,
      after.paidAmount,
    );
  });

  test('Mark as paid: a failure pays nothing, a retry pays once', () async {
    final c = makeContainer();
    addTearDown(c.dispose);
    final ctrl = c.read(adminControllerProvider.notifier);
    await ctrl.refresh();
    (c.read(adminRepositoryProvider) as SampleAdminRepository).failNextPay =
        true;
    await ctrl.claim('r-maria', 'Dina Pitarde');
    expect(
      await ctrl.markPaid(
        requestId: 'r-maria',
        method: PayMethod.cash,
        me: 'Dina Pitarde',
      ),
      isFalse,
    );
    expect(c.read(adminControllerProvider).payFailed, isTrue);
    expect(c.read(adminControllerProvider).request('r-maria').isPaid, isFalse);
    expect(
      await ctrl.markPaid(
        requestId: 'r-maria',
        method: PayMethod.cash,
        me: 'Dina Pitarde',
      ),
      isTrue,
    );
    expect(
      await ctrl.markPaid(
        requestId: 'r-maria',
        method: PayMethod.cash,
        me: 'Dina Pitarde',
      ),
      isFalse, // already paid
    );
    // Another admin can't pay a request Dina is reviewing.
    await ctrl.claim('r-joel', 'Dina Pitarde');
    expect(
      ctrl.canEdit(
        c.read(adminControllerProvider).request('r-joel'),
        'Rosa Cruz',
      ),
      isFalse,
    );
  });

  testWidgets('M2-25: Dina sees the address; her profile has no payment', (
    t,
  ) async {
    await pumpAdmin(t);
    await openTab(t, 'Employees');
    await tapText(t, 'Maria Reyes');
    expect(find.text('Address'), findsOneWidget);
    expect(find.text('12 Mabini St., Taytay, Rizal'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await openTab(t, 'Profile');
    expect(find.text('Payment method'), findsNothing);
    expect(find.text('GCash'), findsNothing);
    expect(find.text('Mobile number'), findsOneWidget);
  });

  testWidgets('Employees: filters, today status, detail pages', (t) async {
    await pumpAdmin(t);
    await openTab(t, 'Employees');
    expect(find.text('Maria Reyes'), findsOneWidget);
    expect(find.text('Request waiting'), findsNWidgets(3));
    await tapText(t, 'Outside (at home)');
    expect(find.text('Maria Reyes'), findsNothing);
    expect(find.text('Joel Lim'), findsOneWidget);
    expect(find.text('Rhea Lopez'), findsOneWidget);
    expect(find.text('Recording'), findsOneWidget); // Joel
    expect(find.text('Not timed in'), findsOneWidget); // Rhea
    await tapText(t, 'All');

    await tapText(t, 'Liza Cruz');
    expect(find.textContaining('read only'), findsOneWidget);
    expect(find.text('Days not yet requested'), findsOneWidget);
    expect(find.text('Sat, Dec 19'), findsOneWidget);
    expect(find.text('No request waiting.'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();

    await tapText(t, 'Joel Lim');
    expect(find.text('Request waiting for payment'), findsOneWidget);
    await tapText(t, 'Sent Sat, Dec 19');
    expect(find.text('Joel Lim'), findsOneWidget); // review page
  });

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    testWidgets(
      'Admin screens fit ${size.width.toInt()}x${size.height.toInt()} in EN and FIL',
      (t) async {
        for (final locale in const [Locale('en'), Locale('fil')]) {
          await pumpAdmin(t, size: size, locale: locale);
          expect(t.takeException(), isNull);
          for (final icon in [
            Icons.request_page_outlined,
            Icons.groups_outlined,
          ]) {
            await t.tap(find.byIcon(icon));
            await t.pumpAndSettle();
            expect(t.takeException(), isNull);
          }
          // Review page, day pop-up and Mark as paid pop-up.
          await t.tap(find.byIcon(Icons.request_page_outlined));
          await t.pumpAndSettle();
          await t.ensureVisible(find.byIcon(Icons.chevron_right).first);
          await t.pumpAndSettle();
          await t.tap(find.byIcon(Icons.chevron_right).first);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          final day = find.byIcon(Icons.chevron_right).first;
          await t.ensureVisible(day);
          await t.pumpAndSettle();
          await t.tap(day);
          await t.pumpAndSettle();
          expect(find.byType(Dialog), findsOneWidget);
          expect(t.takeException(), isNull);
          await t.tap(find.byIcon(Icons.close));
          await t.pumpAndSettle();
          final pay = find.byType(FilledButton).last;
          await t.tap(pay);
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
          // pageBack() looks for the English "Back" tooltip; tap the button.
          await t.tap(find.byType(BackButton));
          await t.pumpAndSettle();
        }
      },
    );
  }
}
