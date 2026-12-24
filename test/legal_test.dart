// Terms and Privacy (Ken, 2026-12-24).
import 'package:d_garments_app/features/auth/data/models.dart';
import 'package:d_garments_app/features/legal/legal_page.dart';
import 'package:d_garments_app/features/legal/legal_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_test.dart' show FakeAuth, openProfile, pumpApp, tapOn;

void main() {
  final page = find.byType(LegalPage);

  test('English and Filipino have the same sections and points', () {
    for (final f in [privacySections, termsSections]) {
      final en = f('en'), fil = f('fil');
      expect(
        [for (final s in fil) s.points.length],
        [for (final s in en) s.points.length],
      );
      for (final s in [...en, ...fil]) {
        expect(s.title.trim(), isNotEmpty);
        expect(s.points.every((p) => p.trim().length > 10), isTrue);
      }
    }
  });

  testWidgets('Opens before signing in, from Log in and Sign up', (t) async {
    await pumpApp(t);
    await tapOn(t, find.text('Terms and Privacy'));
    await t.pumpAndSettle();
    expect(page, findsOneWidget);
    expect(find.text('What we keep about you'), findsOneWidget);
    await t.tap(find.text('Terms'));
    await t.pumpAndSettle();
    expect(find.text('What we keep about you'), findsNothing);
    expect(find.text('Your account'), findsOneWidget);
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(page, findsNothing);

    await tapOn(t, find.widgetWithText(TextButton, 'Sign up'));
    await t.pumpAndSettle();
    expect(
      find.text('By sending this request, you agree to the'),
      findsOneWidget,
    );
    await t.enterText(find.byType(TextFormField).first, 'Ana Santos');
    await tapOn(t, find.text('Terms and Privacy'));
    await t.pumpAndSettle();
    expect(page, findsOneWidget);
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(find.text('Ana Santos'), findsOneWidget); // still typed
  });

  testWidgets('Employees and Dina open it from Profile', (t) async {
    await pumpApp(t, auth: FakeAuth()..userId = 'u1');
    await openProfile(t);
    await tapOn(t, find.text('Terms and Privacy'));
    await t.pumpAndSettle();
    expect(page, findsOneWidget);

    await t.pumpWidget(const SizedBox());
    await pumpApp(
      t,
      auth: FakeAuth()
        ..userId = 'd1'
        ..profile = const Profile(
          id: 'd1',
          fullName: 'Dina Pitarde',
          email: 'dina@gmail.com',
          role: UserRole.admin,
        ),
    );
    await t.tap(find.byTooltip('Profile'));
    await t.pumpAndSettle();
    await tapOn(t, find.text('Terms and Privacy'));
    await t.pumpAndSettle();
    expect(page, findsOneWidget);
  });

  for (final size in const [Size(320, 568), Size(360, 640), Size(640, 360)]) {
    testWidgets('Fits ${size.width.toInt()}x${size.height.toInt()} in both '
        'languages, also with large text', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      for (final lang in ['en', 'fil']) {
        await t.pumpWidget(const SizedBox());
        await pumpApp(t, size: size, prefs: {'language': lang});
        if (lang == 'fil') {
          await tapOn(t, find.text('Magsimula'));
          await t.pumpAndSettle();
        }
        await tapOn(
          t,
          find.descendant(
            of: find.byType(LegalNotice),
            matching: find.byType(TextButton),
          ),
        );
        await t.pumpAndSettle();
        expect(page, findsOneWidget);
        expect(t.takeException(), isNull);
      }
    });
  }
}
