// Fixes from the review against Ken's design rules (2026-12-24).
import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:d_garments_app/core/theme/app_theme.dart';
import 'package:d_garments_app/core/widgets/popups.dart';
import 'package:d_garments_app/core/widgets/skeleton.dart';
import 'package:d_garments_app/features/admin/admin_controller.dart';
import 'package:d_garments_app/features/admin/data/admin_models.dart';
import 'package:d_garments_app/features/admin/data/admin_repository.dart';
import 'package:d_garments_app/features/admin/widgets/admin_widgets.dart';
import 'package:d_garments_app/features/auth/auth_controller.dart';
import 'package:d_garments_app/features/auth/data/models.dart';
import 'package:d_garments_app/features/home/badges.dart';
import 'package:d_garments_app/features/home/home_shell.dart';
import 'package:d_garments_app/features/insights/data/insights_repository.dart';
import 'package:d_garments_app/features/output/data/output_models.dart';
import 'package:d_garments_app/features/output/data/output_repository.dart';
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:d_garments_app/features/output/widgets/output_widgets.dart';
import 'package:d_garments_app/l10n/generated/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'admin_test.dart' as a;
import 'insights_test.dart' as i;
import 'output_test.dart' show SignedInAs, addEntry, maria, now, pumpShell;
import 'widget_test.dart' show FakeAuth, openProfile, pumpApp, tapOn;

/// The employee's screens on a phone that has no data yet.
Future<SampleOutputRepository> pumpFresh(
  WidgetTester t, {
  Duration delay = Duration.zero,
  bool offline = false,
}) async {
  t.view.physicalSize = const Size(360, 640);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final repo = SampleOutputRepository(clock: () => now, delay: delay)
    ..offline = offline;
  final c = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      clockProvider.overrideWithValue(() => now),
      outputRepositoryProvider.overrideWith((ref) => repo),
      badgeRepositoryProvider.overrideWith((ref) => SampleBadgeRepository()),
      authControllerProvider.overrideWith(() => SignedInAs(maria)),
    ],
  );
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: AppTheme.light(),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const HomeShell(profile: maria),
      ),
    ),
  );
  addTearDown(c.dispose);
  return repo;
}

/// Answers only after [gate] is open.
class SlowAdminRepository extends SampleAdminRepository {
  SlowAdminRepository(this.gate) : super(clock: () => now);
  final Completer<void> gate;
  @override
  Future<AdminSnapshot> load() async {
    await gate.future;
    return super.load();
  }
}

/// Ben has [count] payments of the last days.
class ManyPaidRepository extends SampleAdminRepository {
  ManyPaidRepository(this.count) : super(clock: () => now);
  final int count;
  @override
  Future<AdminSnapshot> load() async {
    final s = await super.load();
    final one = s.requests.firstWhere((r) => r.id == 'p6');
    return AdminSnapshot(
      today: s.today,
      employees: s.employees,
      catalog: s.catalog,
      requests: [
        for (final r in s.requests)
          if (r.employeeId != 'ben') r,
        for (var i = 0; i < count; i++)
          AdminRequest(
            id: 'many$i',
            employeeId: 'ben',
            requestedAt: one.requestedAt,
            days: one.days,
            paidAt: now.subtract(Duration(hours: i)),
            method: one.method,
            paidAmount: 100.0 + i,
          ),
      ],
    );
  }
}

Future<ProviderContainer> pumpAdminLoading(
  WidgetTester t,
  SampleAdminRepository repo,
) async {
  final c = await a.pumpAdmin(t, settle: false, repo: repo);
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
  return c;
}

void main() {
  testWidgets('A saved line ends above the Add output button', (t) async {
    final c = await pumpShell(t);
    await c.read(outputControllerProvider.notifier).timeIn();
    await t.pumpAndSettle();
    for (final o in ['Pocket', 'Hemming', 'Side Close', 'Attach Sleeve']) {
      await addEntry(t, operation: o, pieces: '12');
      final button = t.getRect(
        find.ancestor(
          of: find.text('Add output'),
          matching: find.byType(FilledButton),
        ),
      );
      final edit = t.getRect(find.byTooltip('Edit $o'));
      expect(edit.bottom, lessThanOrEqualTo(button.top), reason: o);
    }
  });

  testWidgets('First load: shapes, not a zero amount or "no payments"', (
    t,
  ) async {
    await pumpFresh(t, delay: const Duration(seconds: 2));
    await t.pump(const Duration(milliseconds: 500));
    // Record Input: whether the day started is not known yet.
    expect(find.byType(Skeleton), findsNWidgets(2));
    expect(find.text('Not timed in yet'), findsNothing);
    expect(find.text('No entries'), findsNothing);
    await t.tap(find.text('Output'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(Skeleton), findsWidgets);
    expect(find.textContaining('₱'), findsNothing);
    await t.tap(find.text('History'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(Skeleton), findsOneWidget);
    expect(find.textContaining('No payments'), findsNothing);
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(find.byType(Skeleton), findsNothing);
    expect(find.text('Paid Wed, Dec 16'), findsOneWidget);
  });

  testWidgets('A failed first load shows no amount; Try again loads it', (
    t,
  ) async {
    final repo = await pumpFresh(t, offline: true);
    await t.pumpAndSettle();
    await t.tap(find.text('Output'));
    await t.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
    expect(find.textContaining('₱'), findsNothing);
    expect(find.text('Work days'), findsNothing);
    repo.offline = false;
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.text('Try again'), findsNothing);
    expect(find.text('₱294.00'), findsOneWidget);
  });

  testWidgets('Notifications: shapes while loading, not "No changes yet"', (
    t,
  ) async {
    await pumpFresh(t, delay: const Duration(seconds: 2));
    await t.pump();
    await t.tap(find.byIcon(Icons.notifications_none));
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.byType(Skeleton), findsOneWidget);
    expect(find.text('No changes yet.'), findsNothing);
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(find.text('No changes yet.'), findsOneWidget);
  });

  group("Dina's first load", () {
    testWidgets('shows shapes on every tab, no counts or amounts', (t) async {
      final gate = Completer<void>();
      final repo = SlowAdminRepository(gate);
      await pumpAdminLoading(t, repo);
      expect(find.byType(Skeleton), findsNWidgets(3));
      expect(find.textContaining('₱'), findsNothing);
      expect(find.text('0'), findsNothing);
      expect(find.text('Nothing needs attention.'), findsNothing);
      await t.tap(find.text('Requests'));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byType(Skeleton), findsOneWidget);
      expect(find.text('Awaiting'), findsOneWidget); // without a count
      await t.tap(find.text('Employees'));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byType(Skeleton), findsOneWidget);
      expect(find.textContaining('0 '), findsNothing);
      gate.complete();
      await t.pumpAndSettle();
      expect(find.byType(Skeleton), findsNothing);
      expect(find.text('Maria Reyes'), findsOneWidget);
    });

    testWidgets('failed: only the message; Try again loads', (t) async {
      final repo = SlowAdminRepository(Completer<void>()..complete())
        ..offline = true;
      final c = await pumpAdminLoading(t, repo);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.byType(Skeleton), findsNothing);
      expect(find.text('Payment requests waiting'), findsNothing);
      // The quiet retry keeps the message, without flashing shapes.
      final quiet = c.read(adminControllerProvider.notifier).refresh();
      await t.pump();
      expect(find.byType(Skeleton), findsNothing);
      await quiet;
      repo.offline = false;
      await t.tap(find.text('Try again'));
      await t.pumpAndSettle();
      expect(find.text('Try again'), findsNothing);
      expect(find.text('₱497.20 priced so far'), findsOneWidget);
    });
  });

  group('Unsaved Profile changes', () {
    final address = find.byKey(const ValueKey('profile-address'));
    Future<FakeAuth> typeAddress(WidgetTester t) async {
      final auth = FakeAuth()..userId = 'u1';
      await pumpApp(t, auth: auth);
      await openProfile(t);
      await t.ensureVisible(address);
      await t.enterText(address, 'New address 12');
      await t.pump();
      return auth;
    }

    testWidgets('A tab asks first; Cancel keeps them', (t) async {
      final auth = await typeAddress(t);
      await t.tap(find.text('History'));
      await t.pumpAndSettle();
      expect(find.text('Leave without saving?'), findsOneWidget);
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.text('New address 12'), findsOneWidget);
      await t.tap(find.text('History'));
      await t.pumpAndSettle();
      await t.tap(find.text('Discard changes'));
      await t.pumpAndSettle();
      expect(address, findsNothing);
      expect(auth.savedProfile, isNull);
      // Nothing changed any more: no question.
      await openProfile(t);
      expect(find.text('New address 12'), findsNothing);
      await t.tap(find.text('History'));
      await t.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(address, findsNothing);
    });

    testWidgets("The phone's Back asks too, then leaves the app", (t) async {
      final calls = <String>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await typeAddress(t);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Leave without saving?'), findsOneWidget);
      expect(calls, isNot(contains('SystemNavigator.pop')));
      await t.tap(find.text('Discard changes'));
      await t.pumpAndSettle();
      expect(calls, contains('SystemNavigator.pop'));
    });

    testWidgets("Dina's X asks too", (t) async {
      final auth = FakeAuth()
        ..userId = 'd1'
        ..profile = const Profile(
          id: 'd1',
          fullName: 'Dina Pitarde',
          email: 'dina@gmail.com',
          role: UserRole.admin,
        );
      await pumpApp(t, auth: auth);
      await t.tap(find.byTooltip('Profile'));
      await t.pumpAndSettle();
      await t.enterText(address, 'Taytay, Rizal');
      await t.pump();
      await t.tap(find.byTooltip('Close'));
      await t.pumpAndSettle();
      await t.tap(find.text('Discard changes'));
      await t.pumpAndSettle();
      expect(address, findsNothing);
      expect(find.text('Home'), findsWidgets);
    });
  });

  testWidgets('A notification names its work day', (t) async {
    final c = await pumpShell(t);
    (c.read(outputRepositoryProvider) as SampleOutputRepository)
        .addSampleNotice(NoticeKind.edited);
    await c.read(outputControllerProvider.notifier).sync();
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.notifications_active));
    await t.pumpAndSettle();
    expect(find.text('Workday: Thu, Dec 17'), findsOneWidget);
  });

  testWidgets('Page titles have the size of the greeting', (t) async {
    double size(String text) =>
        t.widget<Text>(find.text(text).first).style!.fontSize!;
    await pumpShell(t);
    expect(size('Record Input'), size('Hello, Maria Reyes'));
    await a.pumpAdmin(t);
    expect(size('Hello, Dina Pitarde'), 18);
    await a.openTab(t, 'Requests');
    expect(size('Payment requests'), 18);
  });

  testWidgets('A very long amount never takes the room of the operation', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SizedBox(
            width: 300,
            child: EarningsTable(
              entries: const [
                OutputEntry(
                  id: '1',
                  style: 'Polo',
                  operation: 'Trim',
                  pieces: 99999,
                ),
              ],
              catalog: const OutputCatalog({
                'Polo': {'Trim': 1234.5},
              }),
              menuOf: (_) => const SizedBox(width: 44),
            ),
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    final amount = t.getRect(find.text('₱123,448,765.50').first);
    expect(amount.left, greaterThan(70)); // after the operation
    expect(t.getRect(find.byType(EarningsTable)).width, 300);
  });

  testWidgets('Paid history of an employee: 3, then See all', (t) async {
    for (final count in [3, 8]) {
      await t.pumpWidget(const SizedBox());
      await a.pumpAdmin(t, repo: ManyPaidRepository(count));
      await a.openTab(t, 'Employees');
      await a.tapText(t, 'Ben Torres');
      expect(find.byType(AdminRequestCard), findsNWidgets(3));
      expect(find.text('₱100.00'), findsOneWidget); // the newest
      expect(
        find.text('See all ($count)'),
        count > 3 ? findsOneWidget : findsNothing,
      );
    }
    await a.tapText(t, 'See all (8)');
    expect(find.byType(AdminRequestCard), findsNWidgets(8));
    await a.tapText(t, 'Show fewer');
    expect(find.byType(AdminRequestCard), findsNWidgets(3));
  });

  testWidgets("Dina's day pop-up grows with its list, then the list scrolls", (
    t,
  ) async {
    final c = await a.pumpAdmin(t, size: const Size(392, 850));
    await a.openTab(t, 'Requests');
    await a.tapText(t, 'Maria Reyes');
    await a.tapText(t, 'Fri, Dec 18');
    double height() => t
        .getSize(
          find
              .descendant(
                of: find.byType(Dialog),
                matching: find.byType(Material),
              )
              .first,
        )
        .height;
    final ctrl = c.read(adminControllerProvider.notifier);
    (AdminRequest, int) open() {
      final r = c
          .read(adminControllerProvider)
          .awaiting
          .firstWhere((r) => r.days.any((d) => d.date.day == 18));
      return (r, r.days.indexWhere((d) => d.date.day == 18));
    }

    final two = height();
    // Without lines it is smaller.
    for (final e in [...open().$1.days[open().$2].entries]) {
      await ctrl.deleteLine(
        requestId: open().$1.id,
        dayIndex: open().$2,
        entryId: e.id,
        me: 'Dina Pitarde',
      );
    }
    await t.pumpAndSettle();
    final none = height();
    expect(none, lessThan(two));
    expect(t.takeException(), isNull);

    final heights = <double>[];
    for (var i = 1; i <= 8; i++) {
      await ctrl.saveLine(
        requestId: open().$1.id,
        dayIndex: open().$2,
        style: 'Polo Straight',
        operation: 'Pocket',
        pieces: 10 + i,
        me: 'Dina Pitarde',
      );
      await t.pumpAndSettle();
      heights.add(height());
    }
    expect(heights[0], greaterThan(none));
    expect(heights[1], greaterThanOrEqualTo(heights[0]));
    expect(heights.last, kListPopupMaxHeight);
    expect(heights[5], kListPopupMaxHeight); // the same size from here on

    final total = t.getRect(find.text('Priced output for this day'));
    await t.drag(find.text('Pocket').first, const Offset(0, -300));
    await t.pumpAndSettle();
    expect(t.getRect(find.text('Priced output for this day')), total);
    expect(t.takeException(), isNull);
  });

  testWidgets("An employee's day pop-up grows, then its list scrolls", (
    t,
  ) async {
    final c = await pumpShell(t, size: const Size(392, 850));
    final ctrl = c.read(outputControllerProvider.notifier);
    await ctrl.timeIn();
    await t.pumpAndSettle();
    await t.tap(find.text('Output'));
    await t.pumpAndSettle();
    final heights = <double>[];
    for (var i = 0; i < 20; i++) {
      if (i < 3 || i > 17) {
        await t.ensureVisible(find.text('Sat, Dec 19'));
        await t.tap(find.text('Sat, Dec 19'));
        await t.pumpAndSettle();
        heights.add(
          t
              .getSize(
                find
                    .descendant(
                      of: find.byType(Dialog),
                      matching: find.byType(Material),
                    )
                    .first,
              )
              .height,
        );
        await t.tap(find.byTooltip('Close'));
        await t.pumpAndSettle();
      }
      await ctrl.saveEntry(
        style: 'Polo Straight',
        operation: 'Operation $i',
        pieces: 12,
      );
      await t.pumpAndSettle();
    }
    expect(heights[1], greaterThan(heights[0]));
    expect(heights[2], greaterThan(heights[1]));
    expect(heights[3], kListPopupMaxHeight);
    expect(heights[4], kListPopupMaxHeight);
    expect(t.takeException(), isNull);
  });

  testWidgets('Analytics: the shapes show at once and stay a moment', (
    t,
  ) async {
    await initializeDateFormatting();
    await a.pumpAdmin(
      t,
      size: const Size(400, 1600),
      overrides: [
        insightsRepositoryProvider.overrideWithValue(i.FakeInsights()),
      ],
    );
    Future<void> shapes() async {
      for (var n = 0; n < 6; n++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(find.byType(Skeleton), findsWidgets);
      final o = t.widget<Opacity>(
        find
            .descendant(
              of: find.byType(Skeleton).first,
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(o.opacity, greaterThan(.6)); // clearly visible already
      expect(find.text('What to do'), findsOneWidget);
      expect(find.text('₱240.00'), findsNothing);
      await t.pumpAndSettle();
      expect(find.byType(Skeleton), findsNothing);
      expect(find.text('₱240.00'), findsWidgets);
    }

    await t.tap(find.text('Analytics'));
    await shapes();
    // Another period loads again.
    await t.tap(find.text('Sort by'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Last week'));
    await shapes();
  });

  group('Loading screen of Log in and Log out', () {
    final screen = find.byKey(const ValueKey('session-loading'));

    testWidgets('covers the change of screens both ways', (t) async {
      await pumpApp(t);
      await tapOn(t, find.byTooltip('Sign in with Google'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('Logging in…'), findsOneWidget);
      expect(find.text('Hello, Maria Reyes'), findsNothing); // not yet
      await t.pump(const Duration(milliseconds: 500));
      expect(screen, findsOneWidget); // at least 1 second
      await t.pumpAndSettle();
      expect(screen, findsNothing);
      expect(find.text('Hello, Maria Reyes'), findsOneWidget);

      await openProfile(t);
      await tapOn(t, find.text('Log out'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Log out'));
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Logging out…'), findsOneWidget);
      await t.pumpAndSettle();
      expect(screen, findsNothing);
      expect(find.text('Get started'), findsOneWidget);
    });

    testWidgets('does not show for a wrong password', (t) async {
      await pumpApp(t);
      await t.enterText(find.byType(TextFormField).first, 'maria@gmail.com');
      await t.enterText(find.byType(TextFormField).last, 'wrong');
      await tapOn(t, find.widgetWithText(FilledButton, 'Log in'));
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 50));
        expect(screen, findsNothing);
      }
      expect(find.textContaining('Wrong email or password'), findsOneWidget);
    });

    testWidgets('works with "Remove animations"', (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await pumpApp(t, settle: false);
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      await t.tap(find.text('Get started'));
      await t.pumpAndSettle();
      await tapOn(t, find.byTooltip('Sign in with Google'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 10));
      expect(screen, findsOneWidget);
      await t.pump(const Duration(milliseconds: 300));
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(screen, findsNothing);
      expect(find.text('Hello, Maria Reyes'), findsOneWidget);
    });
  });

  testWidgets('Own password: a failed save shows the box to correct', (
    t,
  ) async {
    final auth = FakeAuth()
      ..userId = 'u1'
      ..mustChange = true;
    await pumpApp(t, auth: auth);
    final boxes = find.byType(TextFormField);
    await t.enterText(boxes.at(0), 'My-Own-Pass123');
    await t.pumpAndSettle();
    final save = find.widgetWithText(FilledButton, 'Save my password');
    await t.tap(save); // the last box is still empty
    await t.pumpAndSettle();
    expect(auth.newPassword, isNull);
    expect(t.getRect(boxes.last).bottom, lessThan(t.getRect(save).top));
  });

  for (final size in const [Size(320, 568), Size(360, 640), Size(640, 360)]) {
    for (final lang in ['en', 'fil']) {
      testWidgets('Request status and own password fit ${size.width.toInt()}x'
          '${size.height.toInt()} $lang, also with large text', (t) async {
        for (final scale in [1.0, 1.4]) {
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          await t.pumpWidget(const SizedBox());
          await pumpApp(
            t,
            size: size,
            auth: FakeAuth()
              ..userId = 'u1'
              ..mustChange = true,
            prefs: {'language': lang},
          );
          expect(t.takeException(), isNull);
          await t.pumpWidget(const SizedBox());
          await pumpApp(
            t,
            size: size,
            prefs: {'signup_request': '{"id":"req1","token":"tok1"}'},
          );
          if (lang == 'fil') {
            await t.tap(find.byTooltip('Language: Filipino'));
            await t.pumpAndSettle();
          }
          final check = find.text(
            lang == 'fil'
                ? 'Tingnan ang aking kahilingan'
                : 'Check my sign-up request',
          );
          await tapOn(t, check);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          expect(find.text('Ana Santos'), findsOneWidget);
        }
      });
    }
  }
}
