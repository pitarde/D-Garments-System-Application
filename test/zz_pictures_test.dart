import 'dart:io';
import 'dart:ui' as ui;
import 'package:d_garments_app/features/insights/data/insights_repository.dart';
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'admin_test.dart' as a;
import 'insights_test.dart' as i;
import 'output_test.dart' as o;

void main() {
  final out = Platform.environment['PICS']!;
  setUpAll(() async {
    await initializeDateFormatting();
    const f = 'C:/Users/pitar/develop/flutter/bin/cache/artifacts/material_fonts';
    ByteData d(String n) => ByteData.sublistView(File('$f/$n').readAsBytesSync());
    final l = FontLoader('Roboto');
    for (final n in ['Regular', 'Medium', 'Bold', 'Black']) {
      l.addFont(Future.value(d('Roboto-$n.ttf')));
    }
    await l.load();
    await (FontLoader('MaterialIcons')..addFont(Future.value(d('MaterialIcons-Regular.otf')))).load();
  });
  Future<void> shot(WidgetTester t, String name) async {
    await t.pumpAndSettle();
    final layer = t.binding.renderViews.first.debugLayer! as OffsetLayer;
    await t.runAsync(() async {
      final img = await layer.toImage(Offset.zero & t.view.physicalSize);
      final d = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$out/$name.png').writeAsBytesSync(d!.buffer.asUint8List());
    });
  }
  for (final (n, size, loc) in [
    ('p', const Size(392, 810), const Locale('en')),
    ('s', const Size(360, 640), const Locale('fil')),
    ('l', const Size(640, 360), const Locale('en')),
  ]) {
    testWidgets('admin $n', (t) async {
      await a.pumpAdmin(t, size: size, locale: loc, overrides: [
        insightsRepositoryProvider.overrideWithValue(i.FakeInsights()),
      ]);
      await t.tap(find.byIcon(Icons.request_page_outlined));
      await t.pumpAndSettle();
      await t.ensureVisible(find.byIcon(Icons.chevron_right).first);
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.chevron_right).first);
      await shot(t, 'k${n}1');
      await t.tap(find.byIcon(Icons.arrow_back));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.bar_chart_outlined));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.summarize_outlined));
      await shot(t, 'k${n}2');
    });
    testWidgets('employee $n', (t) async {
      final c = await o.pumpShell(t, size: size, locale: loc);
      final ctrl = c.read(outputControllerProvider.notifier);
      await ctrl.timeIn();
      final cat = c.read(outputControllerProvider).catalog;
      final st = 'Polo Straight';
      for (final op in cat.operationsFor(st).take(8)) {
        await ctrl.saveEntry(style: st, operation: op, pieces: 12);
      }
      await shot(t, 'k${n}3');
      await t.drag(find.byType(SingleChildScrollView).last, const Offset(0, -3000));
      await shot(t, 'k${n}4');
      await t.tap(find.byIcon(Icons.receipt_long_outlined));
      await shot(t, 'k${n}5');
      await t.tap(find.byIcon(Icons.person_outline).last);
      await shot(t, 'k${n}6');
    });
  }
}
