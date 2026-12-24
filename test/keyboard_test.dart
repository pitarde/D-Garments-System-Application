// Ken, 2026-12-24: no empty strip above the keyboard or around the bottom
// buttons, and the cursor leaves a text box on a tap outside or Back.
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:d_garments_app/features/output/screens/record_input_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'admin_test.dart' as a;
import 'output_test.dart' as o;

void main() {
  final page = find.byType(SingleChildScrollView);
  bool cursor(WidgetTester t) => t
      .widget<EditableText>(find.byType(EditableText).first)
      .focusNode
      .hasFocus;
  Future<void> keyboard(WidgetTester t, double h) async {
    t.view.viewInsets = FakeViewPadding(bottom: h);
    await t.pumpAndSettle();
  }

  for (final tab in ['Employees', 'Requests']) {
    testWidgets('$tab: the list reaches the keyboard; the cursor leaves', (
      t,
    ) async {
      await a.pumpAdmin(t);
      await a.openTab(t, tab);
      await t.tap(find.byType(TextField));
      await keyboard(t, 300);
      expect(t.getRect(page.first).bottom, 800 - 300);
      expect(cursor(t), isTrue);
      // A tap outside.
      await t.tapAt(t.getCenter(find.byType(AppBar)));
      await t.pumpAndSettle();
      expect(cursor(t), isFalse);
      await keyboard(t, 0);

      // Back: Android only closes the keyboard.
      await t.tap(find.byType(TextField));
      await keyboard(t, 300);
      expect(cursor(t), isTrue);
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 650)),
      );
      await keyboard(t, 0);
      expect(cursor(t), isFalse);
      await t.enterText(find.byType(TextField), 'maria');
      await t.pumpAndSettle();
      expect(find.text('Maria Reyes'), findsOneWidget);
    });
  }

  testWidgets('Landscape: the list reaches the keyboard', (t) async {
    await a.pumpAdmin(t, size: const Size(800, 400));
    await a.openTab(t, 'Employees');
    await keyboard(t, 180);
    expect(t.getRect(page.last).bottom, 400 - 180);
  });

  testWidgets('From one text box to another the keyboard stays', (t) async {
    await o.pumpShell(t);
    await a.openTab(t, 'Profile');
    final boxes = find.byType(EditableText);
    await t.ensureVisible(boxes.first);
    await t.pumpAndSettle();
    await t.tap(boxes.first);
    await keyboard(t, 200);
    // A password keyboard may close and open right after moving on.
    t.widget<EditableText>(boxes.at(1)).focusNode.requestFocus();
    await t.pump();
    await keyboard(t, 0);
    expect(t.widget<EditableText>(boxes.at(1)).focusNode.hasFocus, isTrue);
  });

  testWidgets('Add output floats: no strip, and nothing stays hidden', (
    t,
  ) async {
    final c = await o.pumpShell(t, size: const Size(360, 640));
    final ctrl = c.read(outputControllerProvider.notifier);
    await ctrl.timeIn();
    final catalog = c.read(outputControllerProvider).catalog;
    final style = 'Polo Straight';
    for (final op in catalog.operationsFor(style).take(8)) {
      await ctrl.saveEntry(style: style, operation: op, pieces: 12);
    }
    await t.pumpAndSettle();
    expect(find.byType(RecordInputScreen), findsOneWidget);
    final bar = t.getRect(find.byType(NavigationBar));
    // The page itself goes down to the tabs, behind the button.
    expect(t.getRect(page.first).bottom, bar.top);
    final add = find.text('Add output');
    expect(t.getRect(add).bottom, lessThan(bar.top));
    // A touch beside the button moves the page.
    final before = t.getTopLeft(find.byIcon(Icons.edit_outlined).first).dy;
    await t.dragFrom(Offset(40, t.getCenter(add).dy), const Offset(0, -150));
    await t.pumpAndSettle();
    expect(
      t.getTopLeft(find.byIcon(Icons.edit_outlined).first).dy,
      lessThan(before),
    );
    // At the end the last line is above the button.
    await t.drag(page.first, const Offset(0, -3000));
    await t.pumpAndSettle();
    expect(
      t.getRect(find.byIcon(Icons.edit_outlined).last).bottom,
      lessThan(
        t
            .getRect(
              find.ancestor(of: add, matching: find.byType(Material)).first,
            )
            .top,
      ),
    );
  });
}
