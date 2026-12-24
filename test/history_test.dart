// The redesigned History and Notifications (GPT's drafts, 2026-12-23).
import 'package:d_garments_app/features/output/data/output_models.dart';
import 'package:d_garments_app/features/output/data/output_repository.dart';
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'output_test.dart' show pumpShell;

void main() {
  test('A paid day keeps the price it was paid with after a price change', () {
    Map<String, dynamic> day(String id, String date, String status, num rate) =>
        {
          'id': id,
          'work_date': date,
          'status': status,
          'lines': [
            {
              'id': 'l$id',
              'style': 'Polo Straight',
              'operation': 'Pocket',
              'pieces': 10,
              'rate': rate,
            },
          ],
        };
    final snap = employeeSnapshotFromJson({
      'today': '2026-12-23',
      'catalog': [
        {
          'style': 'Polo Straight',
          'operation_id': 'op',
          'operation': 'Pocket',
          'rate': 3,
        },
      ],
      'days': [
        day('b', '2026-12-22', 'recorded', 2),
        day('a', '2026-12-01', 'paid', 1),
      ],
    });
    double total(int i) =>
        Earnings.of(snap.days[i].entries, snap.catalog).total;
    expect(total(0), 20);
    expect(total(1), 10);
    // A line added today uses today's price.
    expect(snap.catalog.rateFor('Polo Straight', 'Pocket'), 3);
    // Changing the operation drops the old line's price.
    final e = snap.days[1].entries.single;
    expect(snap.catalog.rateOf(e.copyWith(pieces: 5)), 1);
    expect(snap.catalog.rateOf(e.copyWith(operation: 'Trim')), isNull);
  });

  testWidgets('Payment and day are one pop-up; the content slides', (t) async {
    await pumpShell(t, size: const Size(392, 810));
    await t.tap(find.text('History'));
    await t.pumpAndSettle();
    await t.tap(find.text('Paid Wed, Dec 16'));
    await t.pumpAndSettle();
    final box = t.getCenter(find.byType(Dialog));
    await t.tap(find.text('Mon, Dec 14'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    final from = t.getTopLeft(find.text('Go back')).dx;
    expect(find.byType(Dialog), findsOneWidget);
    expect(t.getCenter(find.byType(Dialog)), box);
    await t.pumpAndSettle();
    expect(from, greaterThan(t.getTopLeft(find.text('Go back')).dx));

    await t.tap(find.text('Go back'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    final back = t.getTopLeft(find.text('Days included')).dx;
    await t.pumpAndSettle();
    expect(back, lessThan(t.getTopLeft(find.text('Days included')).dx));
  });

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    for (final locale in const [Locale('en'), Locale('fil')]) {
      testWidgets('History and Notifications fit ${size.width.toInt()}x'
          '${size.height.toInt()} ${locale.languageCode}', (t) async {
        final c = await pumpShell(t, size: size, locale: locale);
        final repo = c.read(outputRepositoryProvider) as SampleOutputRepository;
        await c.read(outputControllerProvider.notifier).requestPayment();
        repo.sampleDinaCorrects();
        await c.read(outputControllerProvider.notifier).sync();
        await t.tap(find.byIcon(Icons.schedule).last);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        await t.ensureVisible(find.byIcon(Icons.chevron_right).first);
        await t.pumpAndSettle();
        await t.tap(find.byIcon(Icons.chevron_right).first);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final inside = find.descendant(
          of: find.byType(Dialog),
          matching: find.byIcon(Icons.chevron_right),
        );
        await t.ensureVisible(inside.last);
        await t.pumpAndSettle();
        await t.tap(inside.last);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(find.byIcon(Icons.chevron_left), findsOneWidget);
        await t.tap(find.byIcon(Icons.close));
        await t.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);

        // The bell is on History too; the X comes back to History.
        await t.tap(find.byIcon(Icons.notifications_active));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        await t.ensureVisible(find.byIcon(Icons.chevron_right).first);
        await t.pumpAndSettle();
        await t.tap(find.byIcon(Icons.chevron_right).first);
        await t.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        expect(t.takeException(), isNull);
        await t.tap(find.byIcon(Icons.close).last);
        await t.pumpAndSettle();
        await t.tap(find.byIcon(Icons.close));
        await t.pumpAndSettle();
        expect(find.byIcon(Icons.watch_later), findsOneWidget);
      });
    }
  }

  test('A payment leaves History on the 11th day', () {
    PaymentRequest paid(String id, DateTime at) =>
        PaymentRequest(id: id, requestedAt: at, dates: const [], paidAt: at);
    List<String> shownOn(DateTime today) => [
      for (final r in OutputState(
        today: WorkDay(date: today, status: DayStatus.notStarted),
        history: const [],
        requests: [
          paid('dec1', DateTime(2026, 12, 1, 23, 50)),
          paid('dec5', DateTime(2026, 12, 5, 8)),
          PaymentRequest(
            id: 'open',
            requestedAt: DateTime(2026, 12, 5),
            dates: const [],
          ),
        ],
      ).recentlyPaid)
        r.id,
    ];
    expect(shownOn(DateTime(2026, 12, 5)), ['dec5', 'dec1']);
    expect(shownOn(DateTime(2026, 12, 10)), ['dec5', 'dec1']);
    expect(shownOn(DateTime(2026, 12, 11)), ['dec5']);
    expect(shownOn(DateTime(2026, 12, 15)), isEmpty);
  });

  group('Deleting notifications', () {
    final boxes = find.byIcon(Icons.check_box_outline_blank);
    final ticked = find.byIcon(Icons.check_box);

    /// The Notifications page with 3 notifications.
    Future<ProviderContainer> openNotices(
      WidgetTester t, {
      Size size = const Size(392, 810),
      Locale locale = const Locale('en'),
    }) async {
      final c = await pumpShell(t, size: size, locale: locale);
      final repo = c.read(outputRepositoryProvider) as SampleOutputRepository;
      await c.read(outputControllerProvider.notifier).requestPayment();
      for (var i = 0; i < 3; i++) {
        repo.addSampleNotice(NoticeKind.values[i]);
      }
      await c.read(outputControllerProvider.notifier).sync();
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.notifications_active));
      await t.pumpAndSettle();
      return c;
    }

    testWidgets('Long press selects; Cancel and Back stop it', (t) async {
      final c = await openNotices(t);
      expect(find.text("Dina's Garments"), findsNothing); // plain top bar
      expect(boxes, findsNothing);
      await t.longPress(find.text('Output line added'));
      await t.pumpAndSettle();
      expect(find.text('1 selected'), findsOneWidget);
      expect(boxes, findsNWidgets(2));
      // Tapping ticks; it does not open the notification.
      await t.tap(find.text('Output updated'));
      await t.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);
      expect(boxes, findsNothing);

      await t.longPress(find.text('Output updated'));
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget); // still here
      expect(c.read(outputControllerProvider).notices, hasLength(3));
    });

    testWidgets('Delete one, then all; it asks first', (t) async {
      final c = await openNotices(t);
      await t.longPress(find.text('Output line added'));
      await t.pumpAndSettle();
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(find.text('Delete this notification?'), findsOneWidget);
      await t.tap(find.text('Cancel').last);
      await t.pumpAndSettle();
      expect(c.read(outputControllerProvider).notices, hasLength(3));

      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Delete'));
      await t.pumpAndSettle();
      expect(find.text('Output line added'), findsNothing);
      expect(c.read(outputControllerProvider).notices, hasLength(2));
      expect(find.text('Notifications'), findsOneWidget);

      await t.longPress(find.text('Output updated'));
      await t.pumpAndSettle();
      await t.tap(find.text('Select all'));
      await t.pumpAndSettle();
      expect(ticked, findsNWidgets(2));
      await t.tap(find.text('Unselect all'));
      await t.pumpAndSettle();
      expect(find.text('0 selected'), findsOneWidget);
      await t.tap(find.text('Delete')); // off: nothing is ticked
      await t.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      await t.tap(find.text('Select all'));
      await t.pumpAndSettle();
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(find.text('Delete 2 notifications?'), findsOneWidget);
      await t.tap(find.widgetWithText(FilledButton, 'Delete'));
      await t.pumpAndSettle();
      expect(find.text('No changes yet.'), findsOneWidget);
    });

    testWidgets('Without internet nothing is deleted', (t) async {
      final c = await openNotices(t);
      (c.read(outputRepositoryProvider) as SampleOutputRepository).offline =
          true;
      await t.longPress(find.text('Output updated'));
      await t.pumpAndSettle();
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Delete'));
      await t.pumpAndSettle();
      expect(find.textContaining('Not deleted.'), findsOneWidget);
      expect(find.text('1 selected'), findsOneWidget); // can try again
      expect(c.read(outputControllerProvider).notices, hasLength(3));
    });

    for (final size in const [Size(360, 640), Size(640, 360)]) {
      testWidgets(
        'Selecting fits ${size.width.toInt()}x${size.height.toInt()} fil',
        (t) async {
          await openNotices(t, size: size, locale: const Locale('fil'));
          await t.ensureVisible(find.text('Binago ang output'));
          await t.pumpAndSettle();
          await t.longPress(find.text('Binago ang output'));
          await t.pumpAndSettle();
          expect(find.text('1 ang napili'), findsOneWidget);
          expect(t.takeException(), isNull);
        },
      );
    }
  });
}
