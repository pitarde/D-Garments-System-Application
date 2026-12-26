// The redesigned Record Input (GPT's draft, 2026-12-22).
import 'dart:math' as math;

import 'package:d_garments_app/core/theme/app_theme.dart';
import 'package:d_garments_app/core/widgets/blinking_dot.dart';
import 'package:d_garments_app/features/output/data/output_models.dart';
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:d_garments_app/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'admin_test.dart' as a;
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

  for (final locale in ['en', 'fil']) {
    for (final size in const [Size(360, 640), Size(424, 900), Size(640, 360)]) {
      testWidgets(
        'Time in turns into Time out in the same place ($locale, $size)',
        (t) async {
          final l = lookupAppLocalizations(Locale(locale));
          final c = await pumpShell(t, size: size, locale: Locale(locale));
          expect(find.text(l.addOutput), findsNothing); // after Time in
          final before = t.getRect(button(l.timeIn));
          expect(before.bottom, lessThan(size.height)); // no scrolling needed
          await t.tap(button(l.timeIn));
          for (var i = 0; i < 12; i++) {
            await t.pump(const Duration(milliseconds: 40));
            if (find.text(l.timeOutSubmit).evaluate().isEmpty) continue;
            expect(t.getRect(button(l.timeOutSubmit)), before);
          }
          await t.pumpAndSettle();
          expect(t.getRect(button(l.timeOutSubmit)), before);
          expect(find.text(l.timeIn), findsNothing);
          // Add output is where it always was: at the bottom right.
          final add = t.getRect(button(l.addOutput));
          expect(add.top, greaterThan(size.height / 2));
          expect(
            c.read(outputControllerProvider).today.status,
            DayStatus.recording,
          );
        },
      );
    }
  }

  testWidgets('A double tap on Time in does not open Time out', (t) async {
    await pumpShell(t);
    final at = t.getCenter(button('Time in'));
    await t.tapAt(at);
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    await t.tapAt(at);
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Recording today'), findsOneWidget);
    // Once it stands still it works.
    await t.tapAt(at);
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('Recording has a blinking dot; still with Remove animations', (
    t,
  ) async {
    double dot() => t
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(BlinkingDot),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;
    await pumpShell(t);
    expect(find.byType(BlinkingDot), findsNothing); // not timed in yet
    await t.tap(find.text('Time in'));
    await t.pumpAndSettle();
    final badge = find.text('Recording');
    expect(
      t.getCenter(find.byType(BlinkingDot)).dx,
      lessThan(t.getTopLeft(badge).dx),
    );
    final seen = <double>[];
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 50));
      seen.add(dot());
    }
    expect(seen.reduce(math.min), lessThan(.2));
    expect(seen.reduce(math.max), 1);

    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 100));
      expect(dot(), 1);
    }
  });

  testWidgets('The dot blinks at every Recording, all together', (t) async {
    List<double> dots() => [
      for (final e
          in find
              .descendant(
                of: find.byType(BlinkingDot),
                matching: find.byType(FadeTransition),
              )
              .evaluate())
        (e.widget as FadeTransition).opacity.value,
    ];
    // Employee: the day in Your Output and its details.
    final c = await pumpShell(t);
    await c.read(outputControllerProvider.notifier).timeIn();
    await t.pumpAndSettle();
    await t.tap(find.text('Output'));
    await t.pumpAndSettle();
    expect(dots(), hasLength(1));
    await tapText(t, 'Sat, Dec 19');
    expect(dots(), hasLength(2)); // the list behind it too

    // Dina: Home (4 are recording), the Employees list, one employee.
    await t.pumpWidget(const SizedBox());
    await a.pumpAdmin(t);
    expect(dots(), hasLength(1));
    await a.openTab(t, 'Employees');
    expect(dots(), hasLength(4));
    var blinked = false;
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 50));
      expect(dots().toSet(), hasLength(1)); // the same moment
      blinked = blinked || dots().first < .2;
    }
    expect(blinked, isTrue);
    await a.tapText(t, 'Maria Reyes');
    expect(dots(), isNotEmpty);
    await t.tap(find.byTooltip('Back'));
    await t.pumpAndSettle();
    await a.openTab(t, 'Requests');
    expect(dots(), isEmpty); // nobody records there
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
    await t.ensureVisible(find.byTooltip('Edit Pocket'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Edit Pocket'));
    await t.pumpAndSettle();
    await t.enterText(pieces, '20');
    await t.pumpAndSettle();
    await t.tap(find.text('Save output'));
    await t.tap(find.text('Save output'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.text('Record Input'), findsOneWidget);
    expect(c.read(outputControllerProvider).today.entries.single.pieces, 20);

    await addEntry(t, operation: 'Side Close', pieces: '5');
    await t.tap(find.byTooltip('Edit Side Close'));
    await t.pumpAndSettle();
    await t.enterText(pieces, '6');
    await t.pumpAndSettle();
    await t.tap(find.text('Save output'));
    var seen = false;
    for (var i = 0; i < 60 && !seen; i++) {
      await t.pump(const Duration(milliseconds: 20));
      if (find.text('6').evaluate().isEmpty) continue;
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
