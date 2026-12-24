// The redesigned Your Output (GPT's draft, 2026-12-23).
import 'package:d_garments_app/features/output/data/output_models.dart';
import 'package:d_garments_app/features/output/data/output_repository.dart';
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'output_test.dart' show pumpShell, tapText;

void main() {
  Future<ProviderContainer> open(
    WidgetTester t, {
    Size size = const Size(392, 810),
    Locale locale = const Locale('en'),
  }) async {
    final c = await pumpShell(t, size: size, locale: locale);
    await t.tap(find.byIcon(Icons.receipt_long_outlined));
    await t.pumpAndSettle();
    return c;
  }

  testWidgets('Days change only after the pop-up closed; only they fade in', (
    t,
  ) async {
    await open(t);
    await t.tap(find.text('Request payment'));
    await t.pumpAndSettle();
    await t.tap(find.text('Send request'));
    await t.tap(find.text('Send request'), warnIfMissed: false);
    var closing = false, fading = false;
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 20));
      if (find.byType(Dialog).evaluate().isNotEmpty) {
        closing = true;
        expect(find.text('Awaiting'), findsNothing);
      } else if (find.text('Awaiting').evaluate().isNotEmpty) {
        final o = t.widget<Opacity>(
          find
              .ancestor(
                of: find.text('Awaiting').first,
                matching: find.byType(Opacity),
              )
              .first,
        );
        if (o.opacity < 1) fading = true;
      }
    }
    await t.pumpAndSettle();
    expect(closing, isTrue);
    expect(fading, isTrue);
    expect(find.textContaining('Payment request sent'), findsOneWidget);
    expect(find.text('Sort by'), findsOneWidget); // all statuses stays
    expect(find.text('Record Input'), findsNothing);
  });

  testWidgets('A failed request keeps the pop-up; a retry sends it once', (
    t,
  ) async {
    final c = await open(t);
    final repo = c.read(outputRepositoryProvider) as SampleOutputRepository;
    repo.offline = true;
    await t.tap(find.text('Request payment'));
    await t.pumpAndSettle();
    await tapText(t, 'Send request');
    expect(
      find.text('Not sent. Check your internet and try again.'),
      findsOneWidget,
    );
    expect(c.read(outputControllerProvider).requestableDays, hasLength(3));
    repo.offline = false;
    await tapText(t, 'Send request');
    expect(find.byType(Dialog), findsNothing);
    expect(c.read(outputControllerProvider).openRequest!.dates, hasLength(3));
  });

  testWidgets('A new day waits while a request is open, and says so', (
    t,
  ) async {
    final c = await open(t);
    final ctrl = c.read(outputControllerProvider.notifier);
    await ctrl.requestPayment();
    await ctrl.timeIn();
    await ctrl.saveEntry(
      style: 'Polo Straight',
      operation: 'Pocket',
      pieces: 10,
    );
    await ctrl.timeOut();
    await t.pumpAndSettle();
    expect(
      find.text('₱10.00 can be requested after Dina pays your open request.'),
      findsOneWidget,
    );
    await t.tap(find.text('Request payment'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing); // the button is off
  });

  testWidgets('Day details: X or a tap outside closes; no Close button', (
    t,
  ) async {
    await open(t);
    await t.tap(find.text('Thu, Dec 17'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Close'), findsNothing);
    expect(find.textContaining('Estimated until'), findsNothing);
    expect(find.text('₱210.00'), findsWidgets);
    await t.tapAt(const Offset(4, 400));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    for (final locale in const [Locale('en'), Locale('fil')]) {
      testWidgets(
        'A long day fits ${size.width.toInt()}x${size.height.toInt()} '
        '${locale.languageCode} and scrolls',
        (t) async {
          final c = await open(t, size: size, locale: locale);
          final ctrl = c.read(outputControllerProvider.notifier);
          await ctrl.timeIn();
          for (var i = 0; i < 12; i++) {
            await ctrl.saveEntry(
              style: 'Polo Straight',
              operation: 'Operation $i',
              pieces: 12,
            );
          }
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          expect(
            c.read(outputControllerProvider).today.status,
            DayStatus.recording,
          );
          await t.ensureVisible(find.byIcon(Icons.chevron_right).first);
          await t.pumpAndSettle();
          await t.tap(find.byIcon(Icons.chevron_right).first);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          final total = find.descendant(
            of: find.byType(Dialog),
            matching: find.text('144'),
          );
          await t.ensureVisible(total);
          await t.pumpAndSettle();
          expect(t.getRect(total).bottom, lessThan(size.height));
        },
      );
    }
  }
}
