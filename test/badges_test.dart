// Ken's M4-10 note (2026-12-21): a red count (circle with a number) on
// every tab; opening the tab clears it.
import 'package:d_garments_app/features/home/badges.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'admin_test.dart' as a;
import 'output_test.dart' as o;

void main() {
  testWidgets('Employee: red counts on the tabs; opening a tab clears it', (
    t,
  ) async {
    final repo = SampleBadgeRepository()
      ..counts.addAll({'record': 0, 'output': 2, 'history': 1, 'profile': 3});
    await o.pumpShell(t, badgeRepo: repo);
    // Record Input is open (seen); the others show their counts.
    expect(repo.seen, contains('record'));
    Finder count(String n) =>
        find.descendant(of: find.byType(NavigationBar), matching: find.text(n));
    expect(count('2'), findsOneWidget);
    expect(count('1'), findsOneWidget);
    expect(count('3'), findsOneWidget);
    final badge = t.widget<Badge>(
      find.ancestor(of: count('2'), matching: find.byType(Badge)).first,
    );
    expect(badge.isLabelVisible, isTrue);

    await t.tap(find.text('History'));
    await t.pumpAndSettle();
    expect(repo.seen, contains('history'));
    expect(count('1'), findsNothing); // seen: gone
    expect(count('2'), findsOneWidget); // Your Output not opened yet
  });

  testWidgets('Dina: red counts on her tabs too', (t) async {
    final c = await a.pumpAdmin(t);
    final repo = c.read(badgeRepositoryProvider) as SampleBadgeRepository;
    repo.counts.addAll({'requests': 4, 'employees': 1});
    await c.read(badgesProvider.notifier).refresh();
    await t.pumpAndSettle();
    final bar = find.byType(NavigationBar);
    expect(find.descendant(of: bar, matching: find.text('4')), findsOneWidget);
    await t.tap(find.descendant(of: bar, matching: find.text('Requests')));
    await t.pumpAndSettle();
    expect(find.descendant(of: bar, matching: find.text('4')), findsNothing);
    expect(repo.seen, contains('requests'));
  });
}
