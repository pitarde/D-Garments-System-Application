// Modules 5 and 6 (2026-12-22): Dina's Analytics, Reports and archives.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:d_garments_app/features/auth/auth_controller.dart';
import 'package:d_garments_app/features/auth/data/models.dart';
import 'package:d_garments_app/features/insights/data/insights_models.dart';
import 'package:d_garments_app/features/insights/data/insights_repository.dart';
import 'package:d_garments_app/features/insights/data/report_files.dart';
import 'package:d_garments_app/features/insights/data/report_tables.dart';
import 'package:d_garments_app/features/insights/widgets/output_chart.dart';
import 'package:d_garments_app/l10n/generated/app_localizations_en.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'admin_test.dart' as a;
import 'output_test.dart' as o;

Map<String, dynamic> analyticsJson({String who = 'Maria Reyes'}) => {
  'now': {
    'pieces': 300,
    'amount': 240,
    'worker_days': 6,
    'workers': 2,
    'unpriced': 1,
  },
  'previous': {
    'from': '2026-12-07',
    'to': '2026-12-13',
    'pieces': 250,
    'amount': 200,
    'worker_days': 4,
    'workers': 2,
  },
  'series': [
    for (var i = 14; i <= 20; i++)
      {'date': '2026-12-$i', 'pieces': 40 + i, 'amount': i == 20 ? 0 : 40},
  ],
  'employees': [
    {
      'name': who,
      'job_role': 'Sewer',
      'days': 4,
      'pieces': 200,
      'amount': 160,
      'unpriced': 0,
      'per_day': 40,
      'usual': 50,
      'change_pct': -20,
      'low': true,
    },
    {
      'name': 'Joel Lim',
      'job_role': 'Trimmer/Folder',
      'days': 2,
      'pieces': 40,
      'amount': 0,
      'unpriced': 1,
      'per_day': null,
      'usual': 38,
      'change_pct': null,
      'low': null,
    },
  ],
  'operations': [
    for (var i = 1; i <= 12; i++)
      {
        'style': 'Polo Straight',
        'operation': 'Operation $i',
        'pieces': 200 - i,
        'amount': 20,
        'workers': 1,
        'unpriced': 0,
        'previous': 150,
        'behind': i == 3,
      },
  ],
  'forecast': {
    'enough': true,
    'weeks': 2,
    'from': '2026-12-21',
    'to': '2026-12-27',
    'pieces': 260,
    'amount': 210,
    'history': <Object>[],
  },
  'suggestions': [
    {
      'code': 'price_missing',
      'style': 'Polo Jack',
      'operation': 'Hemming',
      'count': 1,
    },
    {'code': 'request_waiting', 'name': 'Ana Cruz', 'days': 4},
    {'code': 'low_output', 'name': who, 'percent': 20, 'zero_days': 0},
    {'code': 'a_newer_rule'},
  ],
  'unpaid_now': 90,
  'paid': 62,
};

Map<String, dynamic> reportJson({int copies = 1}) => {
  'from': '2026-12-14',
  'to': '2026-12-20',
  'made_at': '2026-12-20T01:00:00Z',
  'summary': {
    'workers': 2,
    'worker_days': 3,
    'pieces': 140,
    'amount': 70,
    'unpriced': 1,
    'paid': 62,
    'payments': 1,
  },
  'employees': [
    {
      'name': 'Maria Reyes',
      'job_role': 'Sewer',
      'worker_type': 'inside',
      'days': 2,
      'pieces': 40,
      'amount': 70,
      'paid': 62,
    },
  ],
  'operations': [
    {
      'style': 'Polo Jack',
      'operation': 'Hemming & <trim>',
      'pieces': 10,
      'amount': 0,
      'workers': 1,
      'unpriced': 1,
    },
  ],
  'lines': [
    for (var i = 0; i < copies; i++) ...[
      {
        'date': '2026-12-19',
        'employee': 'Maria Reyes',
        'style': 'Polo Straight',
        'operation': 'Pocket',
        'pieces': 30,
        'rate': 1.25,
        'amount': 37.5,
        'status': 'awaiting',
      },
      {
        'date': '2026-12-19',
        'employee': 'Joel Peña',
        'style': 'Polo Jack',
        'operation': 'Hemming',
        'pieces': 10,
        'rate': null,
        'amount': null,
        'status': 'recorded',
      },
    ],
  ],
  'days': [
    {
      'date': '2026-12-18',
      'employee': 'Joel Peña',
      'time_in': '2026-12-18T01:00:00Z',
      'time_out': null,
      'status': 'recorded',
      'auto_timed_out': true,
      'zero_reason': 'No thread',
    },
  ],
  'payments': [
    {
      'employee': 'Maria Reyes',
      'requested_at': '2026-12-15T10:00:00Z',
      'paid_at': '2026-12-16T02:00:00Z',
      'amount': 62,
      'method': 'gcash',
      'note': 'ref 12',
      'reviewer': 'Dina',
      'previous_amount': 60,
      'adjusted_by': 'Dina',
    },
  ],
};

class FakeInsights implements InsightsRepository {
  FakeInsights({this.who = 'Maria Reyes'});
  final String who;
  final calls = <String>[];
  Object? fail;

  /// When set, archive() waits for it (a slow connection).
  Completer<void>? slow;

  @override
  Future<Analytics> analytics(DayRange r) async {
    calls.add('analytics ${isoDay(r.from)} ${isoDay(r.to)}');
    if (fail != null) throw fail!;
    return Analytics.fromJson(analyticsJson(who: who));
  }

  @override
  Future<ReportData> report(DayRange r) async {
    calls.add('report ${isoDay(r.from)} ${isoDay(r.to)}');
    return ReportData.fromJson(reportJson());
  }

  @override
  Future<ArchiveList> archives() async => ArchiveList.fromJson({
    'next_from': '2026-12-14',
    'next_to': '2027-01-03',
    'archives': [
      {
        'id': 'ar1',
        'from': '2026-11-23',
        'to': '2026-12-13',
        'summary': {'pieces': 900, 'amount': 810.5},
      },
    ],
  });

  @override
  Future<ReportData> archive(String id) async {
    calls.add('archive $id');
    await slow?.future;
    return ReportData.fromJson(
      reportJson()..addAll({'from': '2026-11-23', 'to': '2026-12-13'}),
    );
  }
}

class SwitchAuth extends AuthController {
  @override
  AuthState build() => const SignedIn(a.dina);
  void become(Profile p) => state = SignedIn(p);
}

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeInsights repo;
  late List<(String, bool, ReportFile)> shared;
  setUp(() {
    repo = FakeInsights();
    shared = [];
  });
  List<Override> overrides() => [
    insightsRepositoryProvider.overrideWithValue(repo),
    reportSharerProvider.overrideWithValue((file, name, {required pdf}) async {
      shared.add((name, pdf, file));
    }),
  ];

  test('Periods: Monday to Sunday weeks, months and the last 30 days', () {
    final now = DateTime(2026, 12, 20, 9); // a Sunday
    String s(InsightPeriod p) {
      final r = rangeOf(p, now);
      return '${isoDay(r.from)} ${isoDay(r.to)}';
    }

    expect(s(InsightPeriod.thisWeek), '2026-12-14 2026-12-20');
    expect(s(InsightPeriod.lastWeek), '2026-12-07 2026-12-13');
    expect(s(InsightPeriod.thisMonth), '2026-12-01 2026-12-20');
    expect(s(InsightPeriod.last30), '2026-11-21 2026-12-20');
  });

  test('Why it changed adds up; long periods show weeks; round axis', () {
    final d = Analytics.fromJson(analyticsJson()).drivers!;
    expect((d.total, d.days, d.perDay), (40.0, 100.0, -60.0));
    final long = Analytics.fromJson(
      analyticsJson()
        ..['series'] = [
          for (var i = 0; i < 42; i++)
            {
              'date': isoDay(DateTime(2026, 11, 2 + i)),
              'pieces': 1,
              'amount': 2,
            },
        ],
    );
    expect(long.weekly, isTrue);
    expect(long.bars.length, 6);
    expect(long.bars.first.amount, 14);
    expect(
      [niceMax(0), niceMax(40), niceMax(240), niceMax(100)],
      [1, 50, 250, 100],
    );
  });

  testWidgets('Dina sees what happened, what to do, next week and why', (
    t,
  ) async {
    await a.pumpAdmin(t, overrides: overrides());
    await a.openTab(t, 'Analytics');
    expect(repo.calls, contains('analytics 2026-12-14 2026-12-20'));
    expect(find.text('₱240.00'), findsOneWidget);
    expect(find.text('20% more than before'), findsNWidgets(2));
    // Her own wording; a rule this version doesn't know is left out.
    expect(
      find.textContaining('Ask the Super Admin to set the price of Polo Jack'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Ask what slowed Maria Reyes down: 20% below their usual per day.',
      ),
      findsOneWidget,
    );
    expect(find.text('About ₱210.00'), findsOneWidget);
    expect(find.text('+₱100.00'), findsOneWidget);
    expect(find.text('−₱60.00'), findsOneWidget);
    expect(find.text('Low'), findsOneWidget);
    // Never a peso amount for work without a price.
    expect(find.textContaining('40 pieces · Rate pending'), findsOneWidget);
    // 10 operations, then See all.
    expect(find.textContaining('Operation 12'), findsNothing);
    await a.tapText(t, 'See all (12)');
    expect(find.textContaining('Operation 12'), findsOneWidget);
    // Tapping a bar shows its value.
    await t.ensureVisible(find.byType(OutputChart));
    await t.pumpAndSettle();
    await t.tapAt(t.getCenter(find.byType(OutputChart)));
    await t.pump();
    expect(find.textContaining('Dec 16: ₱40.00'), findsOneWidget);
    // The waiting request opens the Requests tab.
    await a.tapText(t, 'Open Requests');
    expect(
      t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
  });

  testWidgets('A failure shows a plain message and Try again', (t) async {
    repo.fail = const AppException(AppError.noInternet);
    await a.pumpAdmin(t, overrides: overrides());
    await a.openTab(t, 'Analytics');
    expect(find.text('Try again'), findsOneWidget);
    repo.fail = null;
    await a.tapText(t, 'Try again');
    expect(find.text('₱240.00'), findsOneWidget);
  });

  testWidgets('Reports: share a period and a 3-week archive', (t) async {
    await a.pumpAdmin(t, overrides: overrides());
    await a.openTab(t, 'Analytics');
    await a.tapText(t, 'Reports');
    expect(
      find.textContaining(
        'Next archive: Mon, Dec 14 to Sun, Jan 3, saved on Mon, Jan 4',
      ),
      findsOneWidget,
    );
    await a.tapText(t, 'Share PDF');
    await a.tapText(t, 'Share Excel');
    await a.tapText(t, 'Excel');
    expect(shared.map((x) => (x.$1, x.$2)), [
      ('Dinas-Garments-Report-2026-12-14-to-2026-12-20', true),
      ('Dinas-Garments-Report-2026-12-14-to-2026-12-20', false),
      ('Dinas-Garments-Archive-2026-11-23-to-2026-12-13', false),
    ]);
    expect(repo.calls.last, 'archive ar1');
  });

  testWidgets(
    'M4-09 security: another account never gets the first one\'s numbers or file',
    (t) async {
      final repos = {
        'd1': FakeInsights(who: 'Secret One')..slow = Completer<void>(),
        'd2': FakeInsights(who: 'Second Person'),
      };
      final c = await a.pumpAdmin(
        t,
        auth: SwitchAuth.new,
        overrides: [
          insightsRepositoryProvider.overrideWith(
            (ref) => repos[ref.watch(signedInUserIdProvider)]!,
          ),
          reportSharerProvider.overrideWithValue((
            file,
            name, {
            required pdf,
          }) async {
            shared.add((name, pdf, file));
          }),
        ],
      );
      await a.openTab(t, 'Analytics');
      expect(find.text('Secret One'), findsOneWidget);
      await a.tapText(t, 'Reports');
      await t.ensureVisible(find.text('Excel'));
      await t.tap(find.text('Excel')); // the archive is still loading…
      await t.pump();
      (c.read(authControllerProvider.notifier) as SwitchAuth).become(
        const Profile(
          id: 'd2',
          fullName: 'Second Admin',
          email: 'x@example.com',
          role: UserRole.admin,
        ),
      );
      await t.pump();
      expect(find.textContaining('Secret One'), findsNothing);
      repos['d1']!.slow!.complete(); // …and arrives after the switch
      await t.pumpAndSettle();
      expect(shared, isEmpty);
      expect(find.text('Share PDF'), findsNothing); // the page is closed
      expect(find.text('Second Person'), findsOneWidget);
      expect(find.textContaining('Secret One'), findsNothing);
    },
  );

  testWidgets('Employees have no Analytics tab', (t) async {
    await o.pumpShell(t);
    expect(find.text('Analytics'), findsNothing);
  });

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    testWidgets(
      'Analytics and Reports fit ${size.width.toInt()}x${size.height.toInt()} in EN and FIL',
      (t) async {
        for (final locale in const [Locale('en'), Locale('fil')]) {
          await a.pumpAdmin(
            t,
            size: size,
            locale: locale,
            overrides: overrides(),
          );
          await t.tap(find.byIcon(Icons.bar_chart_outlined));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          await t.tap(find.byIcon(Icons.summarize_outlined));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          expect(find.byType(FilledButton).hitTestable(), findsOneWidget);
          await t.tap(find.byType(BackButton));
          await t.pumpAndSettle();
        }
      },
    );
  }

  test('The PDF and Excel files hold the report', () async {
    final file = reportFile(
      AppLocalizationsEn(),
      'en',
      ReportData.fromJson(reportJson(copies: 300)),
      archive: false,
    );
    final pdf = await buildPdf(file);
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
    final xlsx = buildExcel(file);
    final zip = ZipDecoder().decodeBytes(xlsx);
    String part(String name) => utf8.decode(zip.findFile(name)!.readBytes()!);
    expect(part('xl/worksheets/sheet5.xml'), contains('<v>37.5</v>'));
    expect(part('xl/worksheets/sheet5.xml'), contains('Rate pending'));
    expect(
      part('xl/worksheets/sheet3.xml'),
      contains('Hemming &amp; &lt;trim&gt;'),
    );
    expect(pdfText('₱5 – ok'), 'PHP 5 - ok');
    final out = Platform.environment['REPORT_OUT'];
    if (out != null) {
      File('$out/app.pdf').writeAsBytesSync(pdf);
      File('$out/app.xlsx').writeAsBytesSync(xlsx);
    }
  });
}
