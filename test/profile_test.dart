// The redesigned Profile (GPT's draft, 2026-12-23).
import 'package:d_garments_app/features/auth/data/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_test.dart' show FakeAuth, openProfile, pumpApp, tapOn;

void main() {
  bool saveOn(WidgetTester t) => t
      .widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text('Save changes'),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ),
      )
      .enabled;
  final address = find.byKey(const ValueKey('profile-address'));

  testWidgets('Save changes is on only while something differs', (t) async {
    final auth = FakeAuth()..userId = 'u1';
    await pumpApp(t, auth: auth);
    await openProfile(t);
    expect(saveOn(t), isFalse);
    expect(find.text('MR'), findsOneWidget); // initials
    expect(find.textContaining('Super Admin'), findsNothing);

    final before = t.widget<TextFormField>(address).controller!.text;
    await t.ensureVisible(address);
    await t.enterText(address, 'Blk 5 Lot 2, Taytay');
    await t.pump();
    expect(saveOn(t), isTrue);
    // The address limit always shows; more than 100 letters don't fit.
    expect(find.text('19/100'), findsOneWidget);
    await t.enterText(address, 'A' * 150);
    await t.pump();
    expect(find.text('100/100'), findsOneWidget);
    await t.enterText(address, before);
    await t.pump();
    expect(saveOn(t), isFalse);

    final mobile = find.byKey(const ValueKey('profile-mobile'));
    await t.enterText(mobile, '09171234567999');
    await t.pump();
    expect(find.text('0917 123 4567'), findsOneWidget);
    await t.enterText(mobile, '0917123');
    await t.pump();
    await t.tap(find.text('Save changes'));
    await t.pumpAndSettle();
    expect(find.textContaining('Enter 11 digits'), findsOneWidget);
    await t.enterText(mobile, '');
    await t.pump();
    expect(find.text('Inside'), findsOneWidget); // work location, short

    // Both payment icons stay, whichever is chosen.
    await tapOn(t, find.text('GCash'));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.payments_outlined), findsOneWidget);
    expect(find.byIcon(Icons.phone_android), findsOneWidget);
    expect(saveOn(t), isTrue);
    await tapOn(t, find.text('Cash'));
    await t.pumpAndSettle();
    expect(saveOn(t), isFalse);
  });

  testWidgets('Language changes the app only after Save changes', (t) async {
    final auth = FakeAuth()..userId = 'u1';
    await pumpApp(t, auth: auth);
    await openProfile(t);
    await tapOn(t, find.text('Language'));
    await t.pumpAndSettle();
    expect(find.text('Choose language'), findsOneWidget);
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(saveOn(t), isFalse);

    await tapOn(t, find.text('Language'));
    await t.pumpAndSettle();
    await t.tap(find.text('Filipino'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Filipino'), findsOneWidget); // on the row
    expect(find.text('My profile'), findsOneWidget); // still English
    expect(auth.savedProfile, isNull);
    await t.tap(find.text('Save changes'));
    await t.pumpAndSettle();
    expect(auth.savedProfile?['language'], 'fil');
  });

  testWidgets('A failed save keeps what was typed', (t) async {
    final auth = FakeAuth()..userId = 'u1';
    await pumpApp(t, auth: auth);
    await openProfile(t);
    await t.ensureVisible(address);
    await t.enterText(address, 'New address 12');
    await t.pump();
    auth.failSave = true;
    await t.tap(find.text('Save changes'));
    await t.pumpAndSettle();
    expect(t.widget<TextFormField>(address).controller!.text, 'New address 12');
    expect(saveOn(t), isTrue);
    auth.failSave = false;
    await t.tap(find.text('Save changes'));
    await t.pumpAndSettle();
    expect(auth.savedProfile?['address'], 'New address 12');
    expect(find.text('Changes saved.'), findsOneWidget);
  });

  testWidgets("Dina's Profile page: saves, and closes on Log out", (t) async {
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
    await t.ensureVisible(address);
    await t.enterText(address, 'Taytay, Rizal');
    await t.pump();
    await t.tap(find.text('Save changes'));
    await t.pumpAndSettle();
    expect(auth.savedProfile?['address'], 'Taytay, Rizal');
    expect(saveOn(t), isFalse); // the page follows the saved profile
    await tapOn(t, find.text('Log out'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Log out'));
    await t.pumpAndSettle();
    // Nothing of Dina's page stays over the login screens.
    expect(find.text('My profile'), findsNothing);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('Log out: Cancel and X stay signed in', (t) async {
    final auth = FakeAuth()..userId = 'u1';
    await pumpApp(t, auth: auth);
    await openProfile(t);
    for (final close in [find.text('Cancel'), find.byTooltip('Close')]) {
      await tapOn(t, find.text('Log out'));
      await t.pumpAndSettle();
      expect(find.text("You'll return to the login screen."), findsOneWidget);
      await t.tap(close);
      await t.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    }
    expect(auth.signOuts, 0);
    expect(auth.savedProfile, isNull);
  });

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    testWidgets(
      'Profile fits ${size.width.toInt()}x${size.height.toInt()}; the '
      'password pop-up works with the keyboard open',
      (t) async {
        final auth = FakeAuth()..userId = 'u1';
        await pumpApp(t, auth: auth, size: size);
        await openProfile(t);
        await tapOn(t, find.text('GCash'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        await tapOn(t, find.text('Change password'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final keyboard = size.height > 500 ? 280.0 : 180.0;
        final confirm = find.byKey(const ValueKey('confirm-password'));
        await t.ensureVisible(confirm);
        await t.tap(confirm);
        t.view.viewInsets = FakeViewPadding(bottom: keyboard);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(t.getRect(confirm).bottom, lessThan(size.height - keyboard));
        t.view.viewInsets = FakeViewPadding.zero;
        await t.pumpAndSettle();
        await t.ensureVisible(find.text('Cancel'));
        await t.tap(find.text('Cancel'));
        await t.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(auth.newPassword, isNull);
      },
    );
  }
}
