import 'package:d_garments_app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Login screen validates the 6-digit PIN', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DGarmentsApp()));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsWidgets);

    await tester.enterText(find.byType(TextFormField).at(0), 'juan');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text('The PIN must be exactly 6 digits.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.text('The PIN must be exactly 6 digits.'), findsNothing);
  });

  testWidgets('Language switches to Filipino', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DGarmentsApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filipino'));
    await tester.pumpAndSettle();

    expect(find.text('Mag-sign in'), findsWidgets);
  });
}
