// Ken's time rule (Module 4, 2026-12-21): Time in opens at 5:00 AM; a day
// the employee forgot to time out is closed automatically at 12:00 AM and
// marked "Auto time out".
import 'package:d_garments_app/core/theme/app_theme.dart';
import 'package:d_garments_app/features/output/data/output_models.dart';
import 'package:d_garments_app/features/output/data/output_repository.dart';
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:d_garments_app/features/output/widgets/day_widgets.dart';
import 'package:d_garments_app/features/output/widgets/output_widgets.dart';
import 'package:d_garments_app/l10n/generated/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'output_test.dart' as o;

void main() {
  tearDown(() => o.now = DateTime(2026, 12, 19, 8));

  testWidgets('Before 5:00 AM Time in is closed; from 5:00 AM it works', (
    t,
  ) async {
    o.now = DateTime(2026, 12, 19, 4, 30);
    final c = await o.pumpShell(t, opensHour: 5);
    expect(find.text('Time in opens at 5:00 AM'), findsOneWidget);
    await t.tap(find.text('Time in opens at 5:00 AM'));
    await t.pump();
    expect(c.read(outputControllerProvider).today.status, DayStatus.notStarted);
    // The same text also pops up as a message at the top.
    expect(find.text('Time in opens at 5:00 AM'), findsNWidgets(2));
    await t.pumpAndSettle(const Duration(seconds: 4));

    o.now = DateTime(2026, 12, 19, 5);
    await c.read(outputControllerProvider.notifier).timeIn();
    await t.pumpAndSettle();
    expect(c.read(outputControllerProvider).today.status, DayStatus.recording);
    expect(find.text('Recording today'), findsOneWidget);
  });

  testWidgets('The real rule is on: 4:59 AM is too early (Ken, 2026-12-24)', (
    t,
  ) async {
    expect(timeInOpensHour, 5);
    o.now = DateTime(2026, 12, 19, 4, 59);
    final c = await o.pumpShell(t);
    expect(find.text('Time in opens at 5:00 AM'), findsOneWidget);
    await c.read(outputControllerProvider.notifier).timeIn();
    await t.pumpAndSettle();
    expect(c.read(outputControllerProvider).today.status, DayStatus.notStarted);
  });

  testWidgets('Time in before 5:00 AM in Filipino', (t) async {
    o.now = DateTime(2026, 12, 19, 4);
    await o.pumpShell(t, locale: const Locale('fil'), opensHour: 5);
    expect(find.text('Bukas ang Time in mula 5:00 AM'), findsOneWidget);
  });

  test('Auto time out: read from the server, reason translated', () {
    final snap = employeeSnapshotFromJson({
      'today': '2026-12-19',
      'catalog': [],
      'days': [
        {
          'id': 'd1',
          'work_date': '2026-12-18',
          'status': 'recorded',
          'time_in': '2026-12-18T00:00:00Z',
          'time_out': '2026-12-18T16:00:00Z',
          'auto_timed_out': true,
          'zero_reason': autoTimeOutReason,
          'lines': [],
        },
      ],
    });
    expect(snap.days.single.autoTimedOut, isTrue);
  });

  testWidgets('An auto-timed-out day shows the badge and the reason', (
    t,
  ) async {
    final day = WorkDay(
      id: 'd1',
      date: DateTime(2026, 12, 18),
      status: DayStatus.recorded,
      timeIn: DateTime(2026, 12, 18, 8),
      timeOut: DateTime(2026, 12, 19),
      autoTimedOut: true,
      zeroReason: autoTimeOutReason,
    );
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('fil'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                DayCard(day: day, catalog: const OutputCatalog({})),
                Text(
                  zeroReasonText(AppLocalizations.of(context), day.zeroReason!),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('Kusang time out'), findsOneWidget);
    expect(
      find.text('Nakalimutang mag-time out (kusang time out nang 12:00 AM)'),
      findsOneWidget,
    );
    expect(find.byType(AutoTimeOutBadge), findsOneWidget);
  });
}
