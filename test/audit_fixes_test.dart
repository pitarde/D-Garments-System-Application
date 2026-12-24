// The problems found in the audit of 2026-12-24 (must never come back), and
// the code that talks to the real server, with a pretend server behind it.
import 'dart:convert';

import 'package:d_garments_app/core/connection/connection.dart';
import 'package:d_garments_app/features/admin/admin_controller.dart';
import 'package:d_garments_app/features/admin/data/admin_models.dart';
import 'package:d_garments_app/features/admin/data/admin_repository.dart';
import 'package:d_garments_app/features/auth/auth_controller.dart';
import 'package:d_garments_app/features/auth/data/models.dart';
import 'package:d_garments_app/features/auth/data/repositories.dart';
import 'package:d_garments_app/features/output/data/output_models.dart';
import 'package:d_garments_app/features/output/data/output_repository.dart';
import 'package:d_garments_app/features/output/output_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_test.dart' as a;
import 'output_test.dart' as o;

/// Maria (request waiting) was deactivated. With [listed] the server still
/// sends her, marked as not active; without it only her request comes.
class LeftRepository extends SampleAdminRepository {
  LeftRepository({required this.listed}) : super(clock: () => a.now);
  final bool listed;
  @override
  Future<AdminSnapshot> load() async {
    final s = await super.load();
    final gone = s.requests.firstWhere((r) => !r.isPaid).employeeId;
    return AdminSnapshot(
      today: s.today,
      catalog: s.catalog,
      requests: s.requests,
      employees: [
        for (final e in s.employees)
          if (e.id != gone)
            e
          else if (listed)
            e.copyWith(active: false),
      ],
    );
  }
}

/// Refuses this phone's work like the real server can.
class RefusingRepository extends SampleOutputRepository {
  RefusingRepository(this.code) : super(clock: () => o.now);
  final String code;
  void _answer() {
    if (offline) throw const AppException(AppError.noInternet);
    throw mapError(PostgrestException(message: code, code: 'P0001'));
  }

  @override
  Future<void> timeIn({
    required String id,
    required DateTime at,
    required bool offline,
  }) async => _answer();
  @override
  Future<void> saveLine({
    required String id,
    required String dayId,
    required String style,
    required String operation,
    required String? operationId,
    required int pieces,
    required DateTime at,
  }) async => _answer();
  @override
  Future<void> timeOut(
    String dayId, {
    String? zeroReason,
    required DateTime at,
    required bool offline,
  }) async => _answer();
}

Future<ProviderContainer> offlineDay(RefusingRepository repo) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  repo.offline = true;
  final c = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      clockProvider.overrideWithValue(() => o.now),
      outputRepositoryProvider.overrideWith((ref) => repo),
      authControllerProvider.overrideWith(() => o.SignedInAs(o.maria)),
    ],
  );
  addTearDown(c.dispose);
  final ctrl = c.read(outputControllerProvider.notifier);
  await Future<void>.delayed(const Duration(milliseconds: 20));
  await ctrl.timeIn();
  await ctrl.saveEntry(
    style: 'Polo Straight',
    operation: 'Hemming',
    pieces: 40,
  );
  await ctrl.timeOut();
  expect(c.read(outputControllerProvider).pendingCount, 3);
  repo.offline = false;
  await ctrl.refresh();
  return c;
}

/// A pretend Supabase: [answer] gets the function name and what was sent.
SupabaseClient server(
  Object? Function(String path, Map<String, dynamic> body) answer, {
  int status = 200,
}) => SupabaseClient(
  'http://localhost',
  'key',
  authOptions: const AuthClientOptions(autoRefreshToken: false),
  httpClient: MockClient((r) async {
    final sent = r.body.isEmpty ? null : jsonDecode(r.body);
    final body = sent is Map<String, dynamic> ? sent : <String, dynamic>{};
    return http.Response(
      jsonEncode(answer(r.url.pathSegments.last, body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
      request: r,
    );
  }),
);

Map<String, dynamic> dayJson(String status) => {
  'id': 'd1',
  'work_date': '2026-12-18',
  'session_no': 1,
  'status': status,
  'request_id': 'r1',
  'time_in': '2026-12-18T00:00:00Z',
  'time_out': '2026-12-18T09:00:00Z',
  'saved_offline': true,
  'lines': [
    {
      'id': 'l1',
      'operation_id': 'op-off',
      'operation': 'Old Trim',
      'style': 'Polo Straight',
      'pieces': 12,
      'rate': 2.5,
      'removed': false,
    },
  ],
};

void main() {
  for (final listed in [true, false]) {
    testWidgets(
      'Requests works after an employee was deactivated (listed: $listed)',
      (t) async {
        final c = await a.pumpAdmin(t, repo: LeftRepository(listed: listed));
        await a.openTab(t, 'Requests');
        expect(t.takeException(), isNull);
        expect(find.text('Deactivated'), findsOneWidget);
        // The request can be opened and paid.
        await t.tap(find.text('Deactivated'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final s = c.read(adminControllerProvider);
        final ctrl = c.read(adminControllerProvider.notifier);
        final r = s.awaiting.firstWhere((r) => !s.employee(r.employeeId).active);
        expect(ctrl.canPay(r, 'Dina Pitarde'), r.pendingLines(s.catalog) == 0);
      },
    );
  }

  testWidgets('A deactivated employee: badge and note', (
    t,
  ) async {
    final repo = LeftRepository(listed: true);
    final c = await a.pumpAdmin(t, repo: repo);
    final s = c.read(adminControllerProvider);
    final gone = s.employees.firstWhere((e) => !e.active);
    await a.openTab(t, 'Employees');
    expect(find.text('Deactivated'), findsOneWidget);
    await a.tapText(t, gone.name);
    expect(find.textContaining('You can still pay'), findsOneWidget);
  });

  test('Refused work is told and dropped; the app never gets stuck', () async {
    final c = await offlineDay(RefusingRepository('DAY_NOT_FOUND'));
    expect(c.read(outputControllerProvider).pendingCount, 0);
    expect(c.read(onlineProvider), isTrue);
    expect(c.read(outputControllerProvider).hasData, isTrue);
  });

  test('Deactivated: the work waits on the phone, nothing is dropped', () async {
    final c = await offlineDay(RefusingRepository('NOT_EMPLOYEE'));
    expect(c.read(outputControllerProvider).pendingCount, 3);
    expect(c.read(onlineProvider), isTrue);
  });

  test('Another admin may continue when the reviewer left', () async {
    final c = a.makeContainer();
    addTearDown(c.dispose);
    final ctrl = c.read(adminControllerProvider.notifier);
    AdminRequest r({required bool left}) => AdminRequest(
      id: 'x',
      employeeId: 'e',
      requestedAt: a.now,
      days: const [],
      reviewer: 'Rosa',
      reviewerLeft: left,
    );
    expect(ctrl.canEdit(r(left: false), 'Dina'), isFalse);
    expect(ctrl.canEdit(r(left: true), 'Dina'), isTrue);
  });

  test('Server errors: a rule is final, anything else is tried again', () {
    AppError of(String code, String text) =>
        mapError(PostgrestException(message: text, code: code)).error;
    expect(of('P0001', 'DAY_NOT_FOUND'), AppError.notAccepted);
    expect(of('23505', 'duplicate key'), AppError.notAccepted);
    expect(of('P0001', 'NOT_EMPLOYEE'), AppError.notEmployee);
    expect(of('P0001', 'DAY_CLOSED'), AppError.dayClosed);
    expect(of('57014', 'statement timeout'), AppError.generic);
  });

  group('With a pretend server', () {
    test('Dina: people who left, freed requests and the line price', () async {
      final repo = SupabaseAdminRepository(
        server(
          (path, _) => {
            'today': '2026-12-19',
            'employees': [
              {
                'id': 'e1',
                'name': 'Maria',
                'worker_type': 'outside',
                'job_role': 'Sewer',
                'method': 'gcash',
                'gcash_no': '09170000000',
                'active': false,
                'today': 'timed_out',
                'unrequested_days': <Object>[],
                'catalog': <Object>[],
              },
            ],
            'requests': [
              {
                'id': 'r1',
                'employee_id': 'e1',
                'requested_at': '2026-12-18T10:00:00Z',
                'status': 'awaiting',
                'reviewer': null,
                'reviewer_left': true,
                'days': [dayJson('awaiting')],
              },
            ],
          },
        ),
        'dina',
      );
      final s = await repo.load();
      expect(s.employees.single.active, isFalse);
      expect(s.employees.single.kind, WorkerKind.outside);
      expect(s.requests.single.reviewerLeft, isTrue);
      expect(s.requests.single.total(s.catalog), 30);
      expect(
        s.requests.single.days.single.entries.single.operationId,
        'op-off',
      );
    });

    test('Dina corrects a line whose operation is switched off', () async {
      final sent = <String, Map<String, dynamic>>{};
      final db = server((path, body) {
        sent[path] = body;
        return path != 'admin_snapshot'
            ? null
            : {
                'today': '2026-12-19',
                'employees': <Object>[],
                'requests': [
                  {
                    'id': 'r1',
                    'employee_id': 'e1',
                    'requested_at': '2026-12-18T10:00:00Z',
                    'status': 'awaiting',
                    'days': [dayJson('awaiting')],
                  },
                ],
              };
      });
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          clockProvider.overrideWithValue(() => a.now),
          authControllerProvider.overrideWith(() => o.SignedInAs(a.dina)),
          adminRepositoryProvider.overrideWith(
            (ref) => SupabaseAdminRepository(db, 'dina'),
          ),
        ],
      );
      addTearDown(c.dispose);
      final ctrl = c.read(adminControllerProvider.notifier);
      await ctrl.refresh();
      expect(
        await ctrl.saveLine(
          requestId: 'r1',
          dayIndex: 0,
          entryId: 'l1',
          style: 'Polo Straight',
          operation: 'Old Trim',
          pieces: 10,
          me: 'Dina',
        ),
        AdminChange.ok,
      );
      expect(sent['admin_save_line']!['p_operation'], 'op-off');
      expect(sent['admin_save_line']!['p_pieces'], 10);
    });

    test('Employee: work is sent with the time it was typed', () async {
      SharedPreferences.setMockInitialValues({});
      final sent = <String, Map<String, dynamic>>{};
      final repo = SupabaseOutputRepository(
        server((path, body) {
          sent[path] = body;
          return path == 'employee_snapshot'
              ? {
                  'today': '2026-12-19',
                  'days': [dayJson('paid')],
                  'requests': [
                    {
                      'id': 'r1',
                      'requested_at': '2026-12-18T10:00:00Z',
                      'paid_at': '2026-12-18T12:00:00Z',
                      'method': 'cash',
                      'paid_amount': 30,
                    },
                  ],
                }
              : null;
        }),
        await SharedPreferences.getInstance(),
        'maria',
      );
      final at = DateTime.utc(2026, 12, 19, 1);
      await repo.saveLine(
        id: 'l9',
        dayId: 'd9',
        style: 'S',
        operation: 'O',
        operationId: 'op',
        pieces: 3,
        at: at,
      );
      await repo.deleteLine('l9', at: at);
      expect(sent['save_line']!['p_at'], '2026-12-19T01:00:00.000Z');
      expect(sent['delete_line']!['p_at'], '2026-12-19T01:00:00.000Z');
      final s = await repo.load();
      expect(s.requests.single.dayIds, ['d1']);
      expect(s.days.single.savedOffline, isTrue);
      expect(repo.cached()!.days.single.status, DayStatus.paid);
    });

    test('Sign up: the request, and why it was refused', () async {
      const form = SignupForm(
        fullName: 'Ana Santos',
        email: 'ana@gmail.com',
        mobileNo: '09171234567',
        address: 'Somewhere 1',
        workerType: WorkerType.inside,
        jobRoleId: 'j',
      );
      Future<Object?> submit(Map<String, dynamic> row) async {
        try {
          return await SupabaseSignupRepository(
            server((_, _) => [row]),
          ).submit(form);
        } on AppException catch (e) {
          return e.error;
        }
      }

      final ok = await submit({
        'request_id': 'r',
        'status_token': 't',
        'problem': null,
      });
      expect((ok as SignupRequestRef).token, 't');
      for (final (problem, error) in [
        ('TOO_MANY_REQUESTS', AppError.tooManySignups),
        ('ALREADY_REGISTERED', AppError.alreadyRegistered),
        ('REQUEST_PENDING', AppError.requestPending),
        ('REQUEST_DECLINED', AppError.requestDeclined),
      ]) {
        expect(
          await submit({
            'request_id': null,
            'status_token': null,
            'problem': problem,
          }),
          error,
        );
      }
    });
  });
}
