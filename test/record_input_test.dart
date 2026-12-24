// The redesigned Record Input (GPT's draft, 2026-12-22).
import 'package:d_garments_app/core/theme/app_theme.dart';
import 'package:d_garments_app/features/output/data/output_models.dart';
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:d_garments_app/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'output_test.dart' show addEntry, pickRow, pumpShell, tapText;

void main() {
  test('Filipino counts show the real number (12 is not "1 piraso")', () {
    final fil = lookupAppLocalizations(const Locale('fil'));
    for (final n in [1, 2, 3, 5, 11, 12, 20, 21]) {
      expect(fil.piecesCount(n), '$n piraso');
      expect(fil.entryCount(n), '$n entry');
      expect(fil.dayCount(n), '$n araw');
    }
  });

  final pieces = find.byKey(const ValueKey('pieces-field'));
  final list = find.byKey(const ValueKey('pick-list'));
  Finder button(String text) => find.ancestor(
    of: find.text(text).last,
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );
  bool enabled(WidgetTester t, String text) =>
      t.widget<ButtonStyleButton>(button(text).first).enabled;

  testWidgets('Time in shrinks to the right into Add output', (t) async {
    await pumpShell(t);
    final full = t.getRect(button('Time in'));
    expect(full.width, 320);
    await t.tap(find.text('Time in'));
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 40));
    final moving = t.getRect(button('Add output'));
    await t.pumpAndSettle();
    final small = t.getRect(button('Add output'));
    expect(moving.width, lessThan(full.width));
    expect(moving.width, greaterThan(small.width));
    expect(small.width, lessThan(full.width * .7));
    expect(small.right, full.right);
    expect(small.bottom, full.bottom);
  });

  testWidgets('Remove animations: everything is there at once', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpShell(t);
    await t.tap(find.text('Time in'));
    await t.pump();
    await t.pump();
    final first = t.getRect(button('Add output'));
    await t.pumpAndSettle();
    expect(t.getRect(button('Add output')), first);
    await addEntry(t, operation: 'Pocket', pieces: '12');
    expect(find.text('Pocket'), findsOneWidget);
  });

  testWidgets('One pop-up: the lists slide inside it and keep the draft', (
    t,
  ) async {
    final c = await pumpShell(t);
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    await t.tap(find.text('Add output'));
    await t.pumpAndSettle();
    // Operation is off until a style is chosen.
    await t.tap(find.text('Choose a style first'));
    await t.pumpAndSettle();
    expect(list, findsNothing);
    await t.enterText(pieces, '12');
    await t.pumpAndSettle();
    expect(enabled(t, 'Save output'), isFalse);

    await t.tap(find.text('Choose a style'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 30));
    expect(find.byType(Dialog), findsOneWidget);
    expect(pieces, findsNothing);
    await t.pumpAndSettle();
    // The phone's Back leaves the list, not the pop-up.
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(list, findsNothing);
    expect(find.text('12'), findsOneWidget);

    await t.tap(find.text('Choose a style'));
    await t.pumpAndSettle();
    await tapText(t, 'Polo Straight');
    await t.tap(find.text('Choose an operation'));
    await t.pumpAndSettle();
    await t.tap(find.text('Back to output'));
    await t.pumpAndSettle();
    expect(find.text('Polo Straight'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    await t.tap(find.text('Choose an operation'));
    await t.pumpAndSettle();
    await pickRow(t, 'Pocket');
    expect(enabled(t, 'Save output'), isTrue);

    // Tapping outside keeps it open; X closes without saving.
    await t.tapAt(const Offset(4, 4));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(c.read(outputControllerProvider).today.entries, isEmpty);
  });

  testWidgets('Only the saved line fades in; a double tap saves once', (
    t,
  ) async {
    final c = await pumpShell(t);
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    await addEntry(t, operation: 'Pocket', pieces: '12');
    double opacity(String text) => t
        .widget<Opacity>(
          find
              .ancestor(of: find.text(text), matching: find.byType(Opacity))
              .first,
        )
        .opacity;

    // The page scrolls behind Add output.
    await t.ensureVisible(find.bySemanticsLabel('Edit Pocket'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Edit Pocket'));
    await t.pumpAndSettle();
    await t.enterText(pieces, '20');
    await t.pumpAndSettle();
    await t.tap(find.text('Save output'));
    await t.tap(find.text('Save output'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.text('Record Input'), findsOneWidget);
    expect(c.read(outputControllerProvider).today.entries.single.pieces, 20);

    await addEntry(t, operation: 'Side Close', pieces: '5');
    await t.tap(find.bySemanticsLabel('Edit Side Close'));
    await t.pumpAndSettle();
    await t.enterText(pieces, '6');
    await t.pumpAndSettle();
    await t.tap(find.text('Save output'));
    var seen = false;
    for (var i = 0; i < 60 && !seen; i++) {
      await t.pump(const Duration(milliseconds: 20));
      if (find.text('6 pieces').evaluate().isEmpty) continue;
      if (opacity('Side Close') < 1) seen = true;
      expect(opacity('Pocket'), 1);
    }
    expect(seen, isTrue);
    await t.pumpAndSettle();
    expect(opacity('Side Close'), 1);
    expect(find.text('2 entries'), findsOneWidget);
  });

  testWidgets('X and Back on the no-output sheet keep the day open', (t) async {
    final c = await pumpShell(t);
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    await tapText(t, 'Time out');
    expect(enabled(t, 'Submit'), isFalse);
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    await tapText(t, 'Time out');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(c.read(outputControllerProvider).today.status, DayStatus.recording);
  });

  testWidgets('Tabs are Input, Output, History, Profile with no shape', (
    t,
  ) async {
    await pumpShell(t);
    final bar = find.byType(NavigationBar);
    for (final label in ['Input', 'Output', 'History', 'Profile']) {
      expect(
        find.descendant(of: bar, matching: find.text(label)),
        findsOneWidget,
      );
    }
    final theme = NavigationBarTheme.of(t.element(find.text('Input')));
    expect(theme.indicatorColor, Colors.transparent);
    expect(
      theme.overlayColor!.resolve({WidgetState.pressed}),
      Colors.transparent,
    );
    expect(
      theme.labelTextStyle!.resolve({WidgetState.selected})!.color,
      const Color(0xFFB4E5DB),
    );
    // The same navy bar as Dina's (Ken, 2026-12-23).
    expect(theme.backgroundColor, Brand.navy);
    expect(
      theme.iconTheme!.resolve({WidgetState.selected})!.color,
      Colors.white,
    );
  });

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    for (final locale in const [Locale('en'), Locale('fil')]) {
      testWidgets('Pop-ups fit ${size.width.toInt()}x${size.height.toInt()} '
          '${locale.languageCode} with the keyboard open', (t) async {
        final c = await pumpShell(t, size: size, locale: locale);
        final ctrl = c.read(outputControllerProvider.notifier);
        await ctrl.timeIn();
        await t.pumpAndSettle();
        addTearDown(t.view.reset);
        void keyboard(double h) =>
            t.view.viewInsets = FakeViewPadding(bottom: h);
        final open = size.height > 500 ? 280.0 : 180.0;

        await t.tap(find.byIcon(Icons.add));
        await t.pumpAndSettle();
        await t.ensureVisible(pieces);
        await t.tap(pieces);
        keyboard(open);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(t.getRect(pieces).bottom, lessThan(size.height - open));
        keyboard(0);
        await t.pumpAndSettle();
        await t.ensureVisible(find.byIcon(Icons.chevron_right).first);
        await t.pumpAndSettle();
        await t.tap(find.byIcon(Icons.chevron_right).first);
        await t.pumpAndSettle();
        keyboard(open);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        keyboard(0);
        await t.pumpAndSettle();
        await t.ensureVisible(find.byIcon(Icons.close));
        await t.tap(find.byIcon(Icons.close));
        await t.pumpAndSettle();

        // No output: the reason box stays above the keyboard.
        final timeOut = find.byType(FilledButton).last;
        final inCard = find.byType(FilledButton).first;
        Future<void> openSheet() async {
          final b = t.getCenter(timeOut).dy < t.getCenter(inCard).dy
              ? timeOut
              : inCard;
          await t.ensureVisible(b);
          await t.pumpAndSettle();
          await t.tap(b);
          await t.pumpAndSettle();
        }

        await openSheet();
        expect(find.byType(Dialog), findsOneWidget);
        await t.tap(find.byType(TextField));
        keyboard(open);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        keyboard(0);
        await t.pumpAndSettle();
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();

        for (final op in ['Pocket', 'Hemming', 'Side Close']) {
          await ctrl.saveEntry(
            style: 'Polo Straight',
            operation: op,
            pieces: 12,
          );
        }
        await t.pumpAndSettle();
        await openSheet();
        expect(find.byType(Dialog), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  }
}
