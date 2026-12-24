import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/auth_controller.dart';
import '../../auth/data/models.dart';
import '../../auth/data/repositories.dart';
import '../../output/data/output_models.dart';
import '../../output/data/output_repository.dart';
import 'admin_models.dart';

/// Everything Dina's screens need, in one read.
class AdminSnapshot {
  const AdminSnapshot({
    required this.today,
    required this.employees,
    required this.requests,
    required this.catalog,
  });
  final DateTime today;
  final List<AdminEmployee> employees;
  final List<AdminRequest> requests;

  /// Every style/operation price Dina's screens may need to show.
  final OutputCatalog catalog;
}

/// Where Dina's review and payments are saved. The app uses Supabase; the
/// tests use [SampleAdminRepository]. The server checks every rule again:
/// only the reviewing admin may change or pay, no price = no payment, paid
/// changes adjust the payment record, the employee is notified.
abstract class AdminRepository {
  bool get isSample;
  Future<AdminSnapshot> load();

  /// Calls [onChange] whenever output, requests or employee profiles change
  /// on the server (real time). Returns a function that stops listening.
  void Function() listen(void Function() onChange);
  Future<void> claim(String requestId);

  /// Edits line [lineId] of day [dayId], or adds it when it is new.
  Future<void> saveLine({
    required String requestId,
    required String dayId,
    required String lineId,
    required String style,
    required String operation,
    required String? operationId,
    required int pieces,
  });
  Future<void> deleteLine({required String requestId, required String lineId});
  Future<void> markPaid({
    required String requestId,
    required PayMethod method,
    String? note,
  });

  /// Testing only (remove after testing): one more Time in today.
  Future<void> allowTimeInAgain(String employeeId);
}

/// One repository per signed-in admin (Ken's M4-09 security rule).
final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => SupabaseAdminRepository(
    Supabase.instance.client,
    ref.watch(signedInUserIdProvider),
  ),
);

// ================================ Supabase ======================================

class SupabaseAdminRepository implements AdminRepository {
  SupabaseAdminRepository(this._db, this._owner);
  final SupabaseClient _db;

  /// The admin this repository belongs to (fixed when it is made).
  final String? _owner;

  @override
  bool get isSample => false;

  Future<T> _call<T>(Future<T> Function() f) async {
    try {
      return await f().timeout(const Duration(seconds: 20));
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  void Function() listen(void Function() onChange) {
    final channel = _db.channel('admin-${_owner ?? 'none'}');
    for (final table in [
      'work_days',
      'output_lines',
      'payment_requests',
      'profiles',
      // Module 3: the Super Admin changed styles, operations, prices or
      // job roles in the portal.
      ...catalogTables,
    ]) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        callback: (_) => onChange(),
      );
    }
    channel.subscribe();
    return () => _db.removeChannel(channel);
  }

  static PayMethod? _method(Object? v) => switch (v) {
    'gcash' => PayMethod.gcash,
    'cash' => PayMethod.cash,
    _ => null,
  };
  static DateTime? _time(Object? v) =>
      v == null ? null : DateTime.parse(v as String).toLocal();
  static double? _num(Object? v) => v == null ? null : (v as num).toDouble();

  @override
  Future<AdminSnapshot> load() => _call(() async {
    final j = await _db.rpc('admin_snapshot') as Map<String, dynamic>;
    final rates = <String, Map<String, double?>>{};
    var catalog = const OutputCatalog({});
    final employees = <AdminEmployee>[];
    for (final row in (j['employees'] as List? ?? const [])) {
      final m = row as Map<String, dynamic>;
      final own = catalogFromJson(m['catalog']);
      catalog = catalog.merge(own);
      employees.add(
        AdminEmployee(
          id: m['id'] as String,
          name: m['name'] as String,
          kind: m['worker_type'] == 'outside'
              ? WorkerKind.outside
              : WorkerKind.inside,
          jobRole: m['job_role'] as String? ?? '',
          method: _method(m['method']) ?? PayMethod.cash,
          mobile: m['mobile'] as String?,
          gcashNo: m['gcash_no'] as String?,
          address: m['address'] as String?,
          today: switch (m['today']) {
            'recording' => TodayStatus.recording,
            'timed_out' => TodayStatus.timedOut,
            _ => TodayStatus.notTimedIn,
          },
          unrequestedDays: [
            for (final d in (m['unrequested_days'] as List? ?? const []))
              dayFromJson(d as Map<String, dynamic>, rates),
          ],
          catalog: own,
          allowTimeInAgain: m['allow_time_in_again'] as bool? ?? false,
        ),
      );
    }
    final requests = [
      for (final row in (j['requests'] as List? ?? const []))
        () {
          final m = row as Map<String, dynamic>;
          return AdminRequest(
            id: m['id'] as String,
            employeeId: m['employee_id'] as String,
            requestedAt: _time(m['requested_at'])!,
            days: [
              for (final d in (m['days'] as List? ?? const []))
                dayFromJson(d as Map<String, dynamic>, rates),
            ],
            reviewer: m['reviewer'] as String?,
            paidAt: _time(m['paid_at']),
            method: _method(m['method']),
            note: m['note'] as String?,
            paidAmount: _num(m['paid_amount']),
            adjustedBy: m['adjusted_by'] as String?,
            adjustedAt: _time(m['adjusted_at']),
            previousAmount: _num(m['previous_amount']),
          );
        }(),
    ];
    return AdminSnapshot(
      today: DateTime.parse(j['today'] as String),
      employees: employees,
      requests: requests,
      catalog: catalog.merge(OutputCatalog(rates)),
    );
  });

  @override
  Future<void> claim(String requestId) => _call(
    () => _db.rpc('admin_claim_request', params: {'p_request': requestId}),
  );

  @override
  Future<void> saveLine({
    required String requestId,
    required String dayId,
    required String lineId,
    required String style,
    required String operation,
    required String? operationId,
    required int pieces,
  }) => _call(
    () => _db.rpc(
      'admin_save_line',
      params: {
        'p_request': requestId,
        'p_day': dayId,
        'p_line': lineId,
        'p_operation': operationId,
        'p_pieces': pieces,
      },
    ),
  );

  @override
  Future<void> deleteLine({
    required String requestId,
    required String lineId,
  }) => _call(
    () => _db.rpc(
      'admin_delete_line',
      params: {'p_request': requestId, 'p_line': lineId},
    ),
  );

  @override
  Future<void> markPaid({
    required String requestId,
    required PayMethod method,
    String? note,
  }) => _call(
    () => _db.rpc(
      'admin_mark_paid',
      params: {
        'p_request': requestId,
        'p_method': method == PayMethod.gcash ? 'gcash' : 'cash',
        'p_note': note,
      },
    ),
  );

  @override
  Future<void> allowTimeInAgain(String employeeId) => _call(
    () => _db.rpc(
      'admin_allow_time_in_again',
      params: {'p_employee': employeeId},
    ),
  );
}

// ================================ Sample (tests) =================================

/// In-memory stand-in with fictional people (tests). It follows the same
/// rules as the server. [me] is the signed-in admin's name.
class SampleAdminRepository implements AdminRepository {
  SampleAdminRepository({
    required this.clock,
    this.me = 'Dina Pitarde',
    this.delay = Duration.zero,
  }) {
    final now = clock();
    _today = DateTime(now.year, now.month, now.day);
    _sample(_today);
  }

  final DateTime Function() clock;
  final String me;
  final Duration delay;
  late final DateTime _today;
  final _employees = <AdminEmployee>[];
  final _requests = <AdminRequest>[];
  final _allowed = <String>{};
  bool failNextPay = false;

  /// No internet: every server call fails.
  bool offline = false;
  void Function() _onChange = () {};

  @override
  bool get isSample => true;

  @override
  void Function() listen(void Function() onChange) {
    _onChange = onChange;
    return () => _onChange = () {};
  }

  /// Simulates a change made elsewhere arriving in real time.
  void pushChange() => _onChange();

  void _check() {
    if (offline) throw const AppException(AppError.noInternet);
  }

  @override
  Future<AdminSnapshot> load() async {
    _check();
    return _snapshot();
  }

  AdminSnapshot _snapshot() => AdminSnapshot(
    today: _today,
    employees: [
      for (final e in _employees)
        e.copyWith(
          catalog: sampleCatalog.forJobRole(e.jobRole),
          allowTimeInAgain: _allowed.contains(e.id),
        ),
    ],
    requests: [..._requests],
    catalog: sampleCatalog,
  );

  int _find(String id) => _requests.indexWhere((r) => r.id == id);

  AdminRequest _mine(String requestId) {
    final r = _requests[_find(requestId)];
    if (r.reviewer != null && r.reviewer != me) {
      throw const AppException(AppError.notYourRequest);
    }
    return r.reviewer == null ? r.copyWith(reviewer: me) : r;
  }

  void _put(AdminRequest before, AdminRequest after) {
    if (before.isPaid) {
      if (after.pendingLines(sampleCatalog) > 0) {
        throw const AppException(AppError.noRateForPaid);
      }
      after = after.copyWith(
        paidAmount: after.total(sampleCatalog),
        adjustedBy: me,
        adjustedAt: clock(),
        previousAmount: before.previousAmount ?? before.paidAmount,
      );
    }
    _requests[_find(after.id)] = after;
  }

  @override
  Future<void> claim(String requestId) async {
    _check();
    final i = _find(requestId);
    final r = _requests[i];
    if (!r.isPaid && r.reviewer == null) {
      _requests[i] = r.copyWith(reviewer: me);
    }
  }

  @override
  Future<void> saveLine({
    required String requestId,
    required String dayId,
    required String lineId,
    required String style,
    required String operation,
    required String? operationId,
    required int pieces,
  }) async {
    _check();
    final before = _requests[_find(requestId)];
    final r = _mine(requestId);
    final days = [...r.days];
    final k = days.indexWhere((d) => d.id == dayId);
    final day = days[k];
    final entries = [...day.entries];
    final i = entries.indexWhere((e) => e.id == lineId);
    if (i < 0) {
      entries.add(
        OutputEntry(
          id: lineId,
          style: style,
          operation: operation,
          pieces: pieces,
          addedInReview: true,
        ),
      );
    } else {
      entries[i] = entries[i].reviewedAs(
        style: style,
        operation: operation,
        pieces: pieces,
      );
    }
    days[k] = day.copyWith(entries: entries);
    _put(before, r.copyWith(days: days));
  }

  @override
  Future<void> deleteLine({
    required String requestId,
    required String lineId,
  }) async {
    _check();
    final before = _requests[_find(requestId)];
    final r = _mine(requestId);
    final days = [
      for (final d in r.days)
        () {
          final gone = d.entries.where((e) => e.id == lineId).toList();
          if (gone.isEmpty) return d;
          return d.copyWith(
            entries: d.entries.where((e) => e.id != lineId).toList(),
            removed: gone.first.addedInReview
                ? d.removed
                : [...d.removed, gone.first],
          );
        }(),
    ];
    _put(before, r.copyWith(days: days));
  }

  @override
  Future<void> markPaid({
    required String requestId,
    required PayMethod method,
    String? note,
  }) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    _check();
    if (failNextPay) {
      failNextPay = false;
      throw const AppException(AppError.noInternet);
    }
    final r = _mine(requestId);
    if (r.isPaid) throw const AppException(AppError.alreadyPaid);
    if (r.pendingLines(sampleCatalog) > 0) {
      throw const AppException(AppError.ratePending);
    }
    final text = note?.trim() ?? '';
    _requests[_find(requestId)] = r.copyWith(
      paidAt: clock(),
      method: method,
      note: text.isEmpty ? null : text,
      paidAmount: r.total(sampleCatalog),
      days: [for (final d in r.days) d.copyWith(status: DayStatus.paid)],
    );
  }

  @override
  Future<void> allowTimeInAgain(String employeeId) async {
    _check();
    _allowed.add(employeeId);
  }

  /// SAMPLE people, days and requests (design test only; fictional).
  void _sample(DateTime today) {
    DateTime day(int ago) => today.subtract(Duration(days: ago));
    DateTime at(DateTime d, int h, int m) =>
        DateTime(d.year, d.month, d.day, h, m);
    var n = 0;
    OutputEntry e(String op, int pieces, {String style = 'Polo Straight'}) =>
        OutputEntry(id: 's${n++}', style: style, operation: op, pieces: pieces);
    WorkDay worked(
      int ago,
      DayStatus status,
      List<OutputEntry> entries, {
      String? zeroReason,
    }) => WorkDay(
      id: 'w${n++}',
      date: day(ago),
      status: status,
      timeIn: at(day(ago), 8, 0),
      timeOut: at(day(ago), zeroReason == null ? 17 : 12, 0),
      entries: entries,
      zeroReason: zeroReason,
    );
    const aw = DayStatus.awaiting, pd = DayStatus.paid;
    final employees = [
      const AdminEmployee(
        id: 'maria',
        name: 'Maria Reyes',
        kind: WorkerKind.inside,
        jobRole: 'Sewer',
        method: PayMethod.gcash,
        mobile: '0917 123 4567',
        gcashNo: '0917 123 4567',
        address: '12 Mabini St., Taytay, Rizal',
        today: TodayStatus.recording,
      ),
      const AdminEmployee(
        id: 'joel',
        name: 'Joel Lim',
        kind: WorkerKind.outside,
        jobRole: 'All Around',
        method: PayMethod.cash,
        mobile: '0918 555 0101',
        today: TodayStatus.recording,
      ),
      const AdminEmployee(
        id: 'ana',
        name: 'Ana Santos',
        kind: WorkerKind.inside,
        jobRole: 'Trimmer/Folder',
        method: PayMethod.cash,
        mobile: '0919 222 3344',
        today: TodayStatus.recording,
      ),
      const AdminEmployee(
        id: 'ben',
        name: 'Ben Torres',
        kind: WorkerKind.inside,
        jobRole: 'Sewer',
        method: PayMethod.gcash,
        mobile: '0920 765 4321',
        gcashNo: '0920 765 4321',
        today: TodayStatus.recording,
      ),
      AdminEmployee(
        id: 'liza',
        name: 'Liza Cruz',
        kind: WorkerKind.inside,
        jobRole: 'All Around',
        method: PayMethod.cash,
        mobile: '0921 000 1111',
        today: TodayStatus.timedOut,
        unrequestedDays: [
          worked(0, DayStatus.recorded, [e('Packing', 120), e('QC', 120)]),
          worked(1, DayStatus.recorded, [e('Attach Sleeve', 60)]),
        ],
      ),
      const AdminEmployee(
        id: 'mark',
        name: 'Mark Diaz',
        kind: WorkerKind.inside,
        jobRole: 'Sewer',
        method: PayMethod.cash,
        mobile: '0922 333 4444',
      ),
      const AdminEmployee(
        id: 'rhea',
        name: 'Rhea Lopez',
        kind: WorkerKind.outside,
        jobRole: 'Sewer',
        method: PayMethod.gcash,
        gcashNo: '0923 888 9999',
      ),
    ];

    final requests = <AdminRequest>[
      // Waiting – Maria (oldest), nobody reviewing yet.
      AdminRequest(
        id: 'r-maria',
        employeeId: 'maria',
        requestedAt: at(day(1), 17, 30),
        days: [
          worked(1, aw, [e('Collar Prep to Body', 30), e('Join Shoulder', 60)]),
          worked(2, aw, [e('Hemming', 18), e('Pocket', 40)]),
        ],
      ),
      // Waiting – Ana, being reviewed by another admin; has a zero day.
      AdminRequest(
        id: 'r-ana',
        employeeId: 'ana',
        requestedAt: at(day(0), 7, 45),
        reviewer: 'Rosa Cruz',
        days: [
          worked(1, aw, [e('Trim', 120), e('Packing', 120)]),
          worked(
            2,
            aw,
            const [],
            zeroReason: 'No cut pieces were ready today.',
          ),
        ],
      ),
      // Waiting – Joel (outside worker), one line without a rate.
      AdminRequest(
        id: 'r-joel',
        employeeId: 'joel',
        requestedAt: at(day(0), 9, 0),
        days: [
          worked(1, aw, [
            e('Attach Sleeve', 20, style: 'Polo Jack'),
            e('QC', 50),
          ]),
        ],
      ),
    ];

    // Paid history: 11 recent payments, so "See all" can be tried, and one
    // older than 10 days. Ben's newest one was adjusted after it was paid.
    final names = ['ben', 'maria', 'ana', 'rhea', 'liza', 'joel'];
    for (var k = 0; k < 12; k++) {
      final who = names[k % names.length];
      final ago = k == 11 ? 25 : 3 + k ~/ 2;
      final d = worked(ago, pd, [e('Attach Sleeve', 40 + k), e('Pocket', 20)]);
      var r = AdminRequest(
        id: 'p$k',
        employeeId: who,
        requestedAt: at(day(ago), 17, 15),
        days: [d],
        reviewer: k.isEven ? 'Dina Pitarde' : 'Rosa Cruz',
        paidAt: at(day(ago - 1), 10, 0),
        method: k.isEven ? PayMethod.cash : PayMethod.gcash,
        note: k == 1 ? 'GCash ref 0012345' : null,
      );
      r = r.copyWith(paidAmount: r.total(sampleCatalog));
      requests.add(r);
    }
    // Ben's newest payment: Dina later found 2 more Pocket pieces.
    final ben = requests.indexWhere((r) => r.id == 'p0');
    final b = requests[ben];
    final fixed = b.copyWith(
      days: [
        b.days.first.copyWith(
          entries: [
            b.days.first.entries.first,
            b.days.first.entries.last.reviewedAs(
              style: 'Polo Straight',
              operation: 'Pocket',
              pieces: 22,
            ),
          ],
        ),
      ],
    );
    requests[ben] = fixed.copyWith(
      paidAmount: fixed.total(sampleCatalog),
      previousAmount: b.paidAmount,
      adjustedBy: 'Rosa Cruz',
      adjustedAt: at(day(1), 15, 20),
    );

    _employees.addAll(employees);
    _requests.addAll(requests);
  }
}

/// The sample repository wired to the app's clock (tests override with it).
SampleAdminRepository sampleAdminRepository(Ref ref) =>
    SampleAdminRepository(clock: ref.read(clockProvider));
