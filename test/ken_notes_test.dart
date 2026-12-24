// Ken's Module 2 test notes (Google Doc Tab 3, 2026-12-20): M2-04 fix and
// the changes he asked for in M2-11, 18, 19, 20, 21, 25, 27 and 31.
import 'package:d_garments_app/core/connection/connection.dart';
import 'package:d_garments_app/features/output/data/output_models.dart';
import 'package:d_garments_app/features/output/data/output_repository.dart';
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'output_test.dart' show addEntry, pumpShell, tapText;

void main() {
  test('M2-04: Add output offers only the current job role operations', () {
    // Was a Sewer (an old Pocket line), now Trimmer/Folder (Trim only).
    final snap = employeeSnapshotFromJson({
      'today': '2026-12-19',
      'catalog': [
        {
          'style': 'Polo Straight',
          'operation_id': 'op-trim',
          'operation': 'Trim',
          'rate': 0.83,
        },
      ],
      'days': [
        {
          'id': 'd1',
          'work_date': '2026-12-18',
          'status': 'recorded',
          'lines': [
            {
              'id': 'l1',
              'style': 'Polo Straight',
              'operation': 'Pocket',
              'pieces': 10,
              'rate': 1,
            },
          ],
        },
      ],
    });
    expect(snap.pickable.operationsFor('Polo Straight'), ['Trim']);
    // The old line keeps its price for totals.
    expect(snap.catalog.rateFor('Polo Straight', 'Pocket'), 1);
  });

  test('M3-17: styles and operations are listed A–Z (no manual order)', () {
    const catalog = OutputCatalog({
      'polo Straight': {'Trim': 1, 'attach Sleeve': 1, 'Button Hole': 1},
      'Blouse': {'Hem': 1},
      'Polo Jack': {},
    });
    expect(catalog.styleNames, ['Blouse', 'Polo Jack', 'polo Straight']);
    expect(catalog.operationsFor('polo Straight'), [
      'attach Sleeve',
      'Button Hole',
      'Trim',
    ]);
  });

  testWidgets('M2-11: the same style + operation is one line (pieces added)', (
    t,
  ) async {
    final c = await pumpShell(t);
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    await addEntry(t, operation: 'Button Hole', pieces: '30');
    await addEntry(t, operation: 'Button Hole', pieces: '24');
    var entries = c.read(outputControllerProvider).today.entries;
    expect(entries, hasLength(1));
    expect(entries.single.pieces, 54);
    expect(find.text('1 entry'), findsOneWidget);

    // A different style stays its own line.
    await addEntry(t, style: 'Polo Jack', operation: 'Hemming', pieces: '5');
    await addEntry(t, operation: 'Hemming', pieces: '7');
    entries = c.read(outputControllerProvider).today.entries;
    expect(entries, hasLength(3));

    // Editing a line into one that exists folds them together.
    final ctrl = c.read(outputControllerProvider.notifier);
    final polo = entries.firstWhere(
      (e) => e.style == 'Polo Straight' && e.operation == 'Hemming',
    );
    await ctrl.saveEntry(
      id: polo.id,
      style: 'Polo Straight',
      operation: 'Button Hole',
      pieces: 7,
    );
    await t.pumpAndSettle();
    entries = c.read(outputControllerProvider).today.entries;
    expect(entries, hasLength(2));
    expect(entries.firstWhere((e) => e.operation == 'Button Hole').pieces, 61);
  });

  testWidgets(
    'M2-18/19: notifications open as a page; a notice opens its day',
    (t) async {
      final c = await pumpShell(t);
      final repo = c.read(outputRepositoryProvider) as SampleOutputRepository;
      await t.tap(find.text('Output'));
      await t.pumpAndSettle();
      await t.tap(find.text('Request payment'));
      await t.pumpAndSettle();
      await tapText(t, 'Send request');
      repo.sampleDinaCorrects();
      repo.pushChange();
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();

      await t.tap(find.byTooltip('Changes by the admin (1 new)'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      // Slides in from the right.
      final title = find.text('Notifications');
      final moving = t.getTopLeft(title).dx;
      await t.pumpAndSettle();
      expect(moving, greaterThan(t.getTopLeft(title).dx + 20));
      expect(find.byTooltip('Close'), findsOneWidget);
      final notice = find.text('Output updated');
      expect(notice, findsOneWidget);
      expect(find.byKey(const ValueKey('new-dot')), findsOneWidget);
      // Tapping it shows the work day, who and when; one more tap shows the
      // day with Dina's change.
      await t.tap(notice);
      await t.pumpAndSettle();
      expect(find.text('Workday'), findsOneWidget);
      expect(find.text('Thu, Dec 17'), findsOneWidget);
      expect(find.text('Dina Pitarde'), findsOneWidget);
      await tapText(t, 'See this workday');
      expect(find.text('Changed 30 to 28'), findsOneWidget);
      await tapText(t, 'Go back');
      expect(find.text('Changed by'), findsOneWidget);
      await t.tap(find.byTooltip('Close').last);
      await t.pumpAndSettle();
      // X closes the page (the phone's back button works too).
      await t.tap(find.byTooltip('Close'));
      await t.pumpAndSettle();
      expect(find.text('Notifications'), findsNothing);
      expect(find.byTooltip('Changes by the admin'), findsOneWidget); // read
    },
  );

  testWidgets('M2-20: paid the same day = Record Input is clear', (t) async {
    final c = await pumpShell(t);
    final repo = c.read(outputRepositoryProvider) as SampleOutputRepository;
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    await addEntry(t, operation: 'Pocket', pieces: '12');
    await tapText(t, 'Time out');
    await tapText(t, 'Time out');
    await c.read(outputControllerProvider.notifier).requestPayment();
    repo.sampleDinaPays(method: PayMethod.cash);
    repo.pushChange();
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(c.read(outputControllerProvider).today.status, DayStatus.paid);
    expect(
      find.text("Today's output is paid. You can see it in History."),
      findsOneWidget,
    );
    expect(find.text('No entries'), findsOneWidget);
    expect(find.text('Pocket'), findsNothing);
    expect(find.text('You can time in again tomorrow.'), findsOneWidget);
  });

  testWidgets('M2-21: History pulls down anywhere, also sideways', (t) async {
    await pumpShell(t, size: const Size(800, 400));
    await t.tap(find.text('History'));
    await t.pumpAndSettle();
    // The left pane (title) is blank space for the list.
    await t.dragFrom(const Offset(40, 200), const Offset(0, 250));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    await t.pumpAndSettle();
  });

  testWidgets('M2-27/31: toasts and offline float at the top; nothing moves', (
    t,
  ) async {
    final c = await pumpShell(t);
    await t.tap(find.text('Output'));
    await t.pumpAndSettle();
    final button = find.text('Request payment');
    final before = t.getCenter(button);
    final barBefore = t.getTopLeft(find.byType(NavigationBar));

    c.read(onlineProvider.notifier).set(false);
    c.read(toastProvider.notifier).show((l10n) => l10n.requestFailed);
    await t.pump(const Duration(milliseconds: 300));
    final pill = find.text("You're offline");
    final toast = find.text('Not sent. Check your internet and try again.');
    expect(pill, findsOneWidget);
    expect(toast, findsOneWidget);
    // Under the app bar, at the top of the screen.
    expect(t.getTopLeft(pill).dy, lessThan(120));
    expect(t.getTopLeft(toast).dy, greaterThan(t.getTopLeft(pill).dy));
    // Nothing on the screen moved.
    expect(t.getCenter(button), before);
    expect(t.getTopLeft(find.byType(NavigationBar)), barBefore);
    // The toast goes away by itself; the pill stays while offline.
    await t.pumpAndSettle(const Duration(seconds: 4));
    expect(toast, findsNothing);
    expect(pill, findsOneWidget);
  });
}
