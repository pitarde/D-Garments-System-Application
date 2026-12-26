import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/auth_controller.dart';
import '../../auth/data/device_store.dart';
import '../../auth/data/models.dart';
import '../../auth/data/repositories.dart';
import 'output_models.dart';

/// Catalog tables the apps listen to in real time (Module 3).
const catalogTables = [
  'garments',
  'operations',
  'operation_rates',
  'job_role_operations',
];

/// Everything the employee's output screens need, in one read.
class OutputSnapshot {
  const OutputSnapshot({
    required this.today,
    required this.catalog,
    required this.days,
    required this.requests,
    this.notices = const [],
    OutputCatalog? pickable,
  }) : pickable = pickable ?? catalog;

  /// The business date (Asia/Manila) according to the server.
  final DateTime today;

  /// What this employee may record: their job role's styles and operations
  /// with today's prices (plus the prices of lines already recorded).
  final OutputCatalog catalog;

  /// ONLY what the job role may record now (Add output pickers). It leaves
  /// out the operations of old lines: after a job role change (e.g. Sewer →
  /// Trimmer/Folder) the old role's operations must not be offered (M2-04).
  final OutputCatalog pickable;

  /// Every work day, newest first (today's sessions included).
  final List<WorkDay> days;
  final List<PaymentRequest> requests;
  final List<OutputNotice> notices;
}

/// Where the employee's output is saved. The app uses Supabase; tests use
/// [SampleOutputRepository]. Every write is checked again on the server.
///
/// Offline (Ken, 2026-12-20): the last data read is kept on the phone
/// ([cached]) and actions done without internet wait in [pending] (oldest
/// first) until they can be sent.
abstract class OutputRepository {
  /// True for the in-memory sample (the screens then say "sample data").
  bool get isSample;

  /// Reads from the server (and keeps a copy on the phone).
  Future<OutputSnapshot> load();

  /// The copy kept on the phone from the last [load], if any.
  OutputSnapshot? cached();

  /// Actions waiting to be sent, oldest first (kept on the phone).
  List<Map<String, dynamic>> pending();
  Future<void> savePending(List<Map<String, dynamic>> actions);

  /// Calls [onChange] whenever this employee's data changes on the server
  /// (real time). Returns a function that stops listening.
  void Function() listen(void Function() onChange);

  /// Starts day [id] at [at] (the phone's time; [offline] = sent late).
  Future<void> timeIn({
    required String id,
    required DateTime at,
    required bool offline,
  });

  /// Adds line [id], or changes it when it already exists (safe to retry).
  Future<void> saveLine({
    required String id,
    required String dayId,
    required String style,
    required String operation,
    required String? operationId,
    required int pieces,
    required DateTime at,
  });

  /// [at] = when it was typed on this phone: work typed offline still
  /// arrives after the day was timed out (Ken, 2026-12-24).
  Future<void> deleteLine(String id, {required DateTime at});
  Future<void> timeOut(
    String dayId, {
    String? zeroReason,
    required DateTime at,
    required bool offline,
  });
  Future<void> requestPayment();
  Future<void> markNoticesRead();

  /// Removes these notifications from the employee's own list.
  Future<void> deleteNotices(List<String> ids);
}

/// One repository per signed-in person (Ken's M4-09 security rule): its
/// phone copy and waiting actions are stored under that person's id only.
final outputRepositoryProvider = Provider<OutputRepository>(
  (ref) => SupabaseOutputRepository(
    Supabase.instance.client,
    ref.read(sharedPreferencesProvider),
    ref.watch(signedInUserIdProvider),
  ),
);

// ================================ Supabase ======================================

DateTime _date(Object? v) => DateTime.parse(v as String);
DateTime? _time(Object? v) =>
    v == null ? null : DateTime.parse(v as String).toLocal();
double? _num(Object? v) => v == null ? null : (v as num).toDouble();
PayMethod? _method(Object? v) => switch (v) {
  'gcash' => PayMethod.gcash,
  'cash' => PayMethod.cash,
  _ => null,
};

DayStatus _status(Object? v) => switch (v) {
  'recording' => DayStatus.recording,
  'recorded' => DayStatus.recorded,
  'awaiting' => DayStatus.awaiting,
  'paid' => DayStatus.paid,
  _ => DayStatus.recorded,
};

/// Reads a catalog list `[{style, operation_id, operation, rate}]`.
OutputCatalog catalogFromJson(Object? json) {
  final styles = <String, Map<String, double?>>{};
  final ids = <String, Map<String, String>>{};
  final styleImages = <String, String?>{};
  final images = <String, Map<String, String?>>{};
  for (final row in (json as List? ?? const [])) {
    final m = row as Map<String, dynamic>;
    final style = m['style'] as String;
    final op = m['operation'] as String;
    (styles[style] ??= {})[op] = _num(m['rate']);
    (ids[style] ??= {})[op] = m['operation_id'] as String;
    styleImages[style] = m['style_image'] as String?;
    (images[style] ??= {})[op] = m['image'] as String?;
  }
  return OutputCatalog(
    styles,
    ids: ids,
    styleImages: styleImages,
    images: images,
  );
}

/// Reads one server day (with its lines) and collects the line prices into
/// [rates] so amounts can be shown with the price of the work date.
WorkDay dayFromJson(
  Map<String, dynamic> m,
  Map<String, Map<String, double?>> rates,
) {
  final entries = <OutputEntry>[];
  final removed = <OutputEntry>[];
  for (final row in (m['lines'] as List? ?? const [])) {
    final l = row as Map<String, dynamic>;
    final style = l['style'] as String;
    final op = l['operation'] as String;
    (rates[style] ??= {}).putIfAbsent(op, () => _num(l['rate']));
    final e = OutputEntry(
      id: l['id'] as String,
      style: style,
      operation: op,
      pieces: l['pieces'] as int,
      originalPieces: l['original_pieces'] as int?,
      originalLabel: l['original_label'] as String?,
      addedInReview: l['added_in_review'] as bool? ?? false,
      price: (rate: _num(l['rate'])),
      operationId: l['operation_id'] as String?,
    );
    (l['removed'] == true ? removed : entries).add(e);
  }
  return WorkDay(
    id: m['id'] as String,
    sessionNo: m['session_no'] as int? ?? 1,
    savedOffline: m['saved_offline'] as bool? ?? false,
    autoTimedOut: m['auto_timed_out'] as bool? ?? false,
    date: _date(m['work_date']),
    status: _status(m['status']),
    timeIn: _time(m['time_in']),
    timeOut: _time(m['time_out']),
    entries: entries,
    removed: removed,
    zeroReason: m['zero_reason'] as String?,
  );
}

/// Reads employee_snapshot() (also the copy kept on the phone).
OutputSnapshot employeeSnapshotFromJson(Map<String, dynamic> j) {
  final rates = <String, Map<String, double?>>{};
  final days = [
    for (final d in (j['days'] as List? ?? const []))
      dayFromJson(d as Map<String, dynamic>, rates),
  ];
  final requestOf = {
    for (final d in (j['days'] as List? ?? const []))
      (d as Map<String, dynamic>)['id'] as String: d['request_id'] as String?,
  };
  final requests = [
    for (final r in (j['requests'] as List? ?? const []))
      () {
        final m = r as Map<String, dynamic>;
        final mine = days.where((d) => requestOf[d.id] == m['id']).toList();
        return PaymentRequest(
          id: m['id'] as String,
          requestedAt: _time(m['requested_at'])!,
          dates: [for (final d in mine) d.date],
          dayIds: [for (final d in mine) d.id!],
          paidAt: _time(m['paid_at']),
          method: _method(m['method']),
          note: m['note'] as String?,
          paidAmount: _num(m['paid_amount']),
        );
      }(),
  ];
  final notices = [
    for (final n in (j['notices'] as List? ?? const []))
      () {
        final m = n as Map<String, dynamic>;
        return OutputNotice(
          id: m['id'] as String,
          kind: switch (m['kind']) {
            'added' => NoticeKind.added,
            'removed' => NoticeKind.removed,
            _ => NoticeKind.edited,
          },
          workDate: _date(m['work_date']),
          by: m['by'] as String? ?? '',
          at: _time(m['changed_at'])!,
          read: m['read'] as bool? ?? false,
        );
      }(),
  ];
  final pickable = catalogFromJson(j['catalog']);
  return OutputSnapshot(
    today: _date(j['today']),
    pickable: pickable,
    catalog: OutputCatalog(rates).merge(pickable), // today's price wins
    days: days,
    requests: requests,
    notices: notices,
  );
}

class SupabaseOutputRepository implements OutputRepository {
  SupabaseOutputRepository(this._db, this._prefs, this._owner);
  final SupabaseClient _db;
  final SharedPreferences _prefs;

  /// The person this repository belongs to (fixed when it is made), so two
  /// accounts on one phone never mix – also for work still running when
  /// someone logs out.
  final String? _owner;
  String get _me => _owner ?? 'none';
  String get _cacheKey => 'output_cache_$_me';
  String get _pendingKey => 'output_pending_$_me';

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
  Future<OutputSnapshot> load() => _call(() async {
    final j = await _db.rpc('employee_snapshot') as Map<String, dynamic>;
    await _prefs.setString(_cacheKey, jsonEncode(j));
    return _parse(j);
  });

  @override
  OutputSnapshot? cached() {
    final raw = _prefs.getString(_cacheKey);
    if (raw == null) return null;
    try {
      return _parse(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Map<String, dynamic>> pending() {
    final raw = _prefs.getString(_pendingKey);
    if (raw == null) return [];
    return [
      for (final a in jsonDecode(raw) as List)
        (a as Map).cast<String, dynamic>(),
    ];
  }

  @override
  Future<void> savePending(List<Map<String, dynamic>> actions) =>
      _prefs.setString(_pendingKey, jsonEncode(actions));

  @override
  void Function() listen(void Function() onChange) {
    final me = _owner;
    if (me == null) return () {};
    final channel = _db.channel('employee-$me');
    for (final table in ['work_days', 'payment_requests', 'output_changes']) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'employee_id',
          value: me,
        ),
        callback: (_) => onChange(),
      );
    }
    // Module 3 (2026-12-21): the Super Admin changed the catalog in the
    // portal (a new style or operation, a price, a job role) – read again so
    // Add output and the prices are current without reopening the app.
    for (final table in catalogTables) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        callback: (_) => onChange(),
      );
    }
    // The Super Admin changed this person's details.
    channel.onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'profiles',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'id',
        value: me,
      ),
      callback: (_) => onChange(),
    );
    channel.subscribe();
    return () => _db.removeChannel(channel);
  }

  OutputSnapshot _parse(Map<String, dynamic> j) => employeeSnapshotFromJson(j);

  @override
  Future<void> timeIn({
    required String id,
    required DateTime at,
    required bool offline,
  }) => _call(
    () => _db.rpc(
      'time_in',
      params: {
        'p_id': id,
        'p_at': at.toUtc().toIso8601String(),
        'p_offline': offline,
      },
    ),
  );

  @override
  Future<void> saveLine({
    required String id,
    required String dayId,
    required String style,
    required String operation,
    required String? operationId,
    required int pieces,
    required DateTime at,
  }) => _call(
    () => _db.rpc(
      'save_line',
      params: {
        'p_id': id,
        'p_day': dayId,
        'p_operation': operationId,
        'p_pieces': pieces,
        'p_at': at.toUtc().toIso8601String(),
      },
    ),
  );

  @override
  Future<void> deleteLine(String id, {required DateTime at}) => _call(
    () => _db.rpc(
      'delete_line',
      params: {'p_id': id, 'p_at': at.toUtc().toIso8601String()},
    ),
  );

  @override
  Future<void> timeOut(
    String dayId, {
    String? zeroReason,
    required DateTime at,
    required bool offline,
  }) => _call(
    () => _db.rpc(
      'time_out',
      params: {
        'p_day': dayId,
        'p_zero_reason': zeroReason,
        'p_at': at.toUtc().toIso8601String(),
        'p_offline': offline,
      },
    ),
  );

  @override
  Future<void> requestPayment() => _call(() => _db.rpc('request_payment'));

  @override
  Future<void> markNoticesRead() =>
      _call(() => _db.rpc('mark_my_notices_read'));

  @override
  Future<void> deleteNotices(List<String> ids) =>
      _call(() => _db.rpc('delete_my_notices', params: {'p_ids': ids}));
}

// ================================ Sample (tests) =================================

/// In-memory stand-in with fictional days and payments (used by the tests,
/// and the reference for how the server behaves). [failNextSubmit] and
/// [failNextRequest] make the next Time out / Request payment fail once.
class SampleOutputRepository implements OutputRepository {
  SampleOutputRepository({required this.clock, this.delay = Duration.zero}) {
    _sample(_today);
  }

  final DateTime Function() clock;
  final Duration delay;
  DateTime get _today {
    final now = clock();
    return DateTime(now.year, now.month, now.day);
  }

  final _days = <WorkDay>[];
  final _requests = <PaymentRequest>[];
  final _notices = <OutputNotice>[];
  bool failNextRequest = false;

  /// No internet: every server call fails (the phone keeps working).
  bool offline = false;
  int _next = 1;
  OutputSnapshot? _cached;
  List<Map<String, dynamic>> _pending = [];

  /// Sent actions, for tests (e.g. to check the phone's time was used).
  final sent = <String>[];

  @override
  bool get isSample => true;

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (offline) throw const AppException(AppError.noInternet);
  }

  @override
  OutputSnapshot? cached() => _cached;

  @override
  List<Map<String, dynamic>> pending() => [..._pending];

  @override
  Future<void> savePending(List<Map<String, dynamic>> actions) async =>
      _pending = [...actions];

  void Function() _onChange = () {};

  @override
  void Function() listen(void Function() onChange) {
    _onChange = onChange;
    return () => _onChange = () {};
  }

  /// Simulates a change made elsewhere (Dina) arriving in real time.
  void pushChange() => _onChange();

  @override
  Future<OutputSnapshot> load() async {
    await _wait();
    return _cached = _snapshot();
  }

  OutputSnapshot _snapshot() => OutputSnapshot(
    today: _today,
    catalog: sampleCatalog,
    days: [..._days]
      ..sort((a, b) {
        final c = b.date.compareTo(a.date);
        return c != 0 ? c : b.sessionNo.compareTo(a.sessionNo);
      }),
    requests: [..._requests],
    notices: [..._notices],
  );

  int _index(String dayId) => _days.indexWhere((d) => d.id == dayId);

  @override
  Future<void> timeIn({
    required String id,
    required DateTime at,
    required bool offline,
  }) async {
    await _wait();
    sent.add('time_in $id ${offline ? 'offline' : 'online'}');
    if (_days.any((d) => d.id == id)) return;
    final todays = _days.where((d) => d.date == _today).toList()
      ..sort((a, b) => b.sessionNo.compareTo(a.sessionNo));
    if (todays.isNotEmpty) {
      if (todays.first.status == DayStatus.recording) return;
      throw const AppException(AppError.alreadyTimedOut);
    }
    _days.add(
      WorkDay(
        id: id,
        sessionNo: todays.isEmpty ? 1 : todays.first.sessionNo + 1,
        savedOffline: offline,
        date: _today,
        status: DayStatus.recording,
        timeIn: at,
      ),
    );
  }

  @override
  Future<void> saveLine({
    required String id,
    required String dayId,
    required String style,
    required String operation,
    required String? operationId,
    required int pieces,
    required DateTime at,
  }) async {
    await _wait();
    final i = _index(dayId);
    if (i < 0 || _days[i].status != DayStatus.recording) {
      throw const AppException(AppError.dayClosed);
    }
    final d = _days[i];
    final entries = [...d.entries];
    final j = entries.indexWhere((e) => e.id == id);
    final line = OutputEntry(
      id: id,
      style: style,
      operation: operation,
      pieces: pieces,
    );
    if (j < 0) {
      entries.add(line);
    } else {
      entries[j] = line;
    }
    _days[i] = d.copyWith(entries: entries);
  }

  @override
  Future<void> deleteLine(String id, {required DateTime at}) async {
    await _wait();
    for (var i = 0; i < _days.length; i++) {
      final d = _days[i];
      if (d.status != DayStatus.recording) continue;
      _days[i] = d.copyWith(
        entries: d.entries.where((e) => e.id != id).toList(),
      );
    }
  }

  @override
  Future<void> timeOut(
    String dayId, {
    String? zeroReason,
    required DateTime at,
    required bool offline,
  }) async {
    await _wait();
    final i = _index(dayId);
    final d = _days[i];
    if (d.status != DayStatus.recording) return;
    final reason = zeroReason?.trim() ?? '';
    if (d.entries.isEmpty && reason.isEmpty) {
      throw const AppException(AppError.zeroReasonRequired);
    }
    _days[i] = d.copyWith(
      status: DayStatus.recorded,
      timeOut: at,
      zeroReason: d.entries.isEmpty ? reason : null,
    );
  }

  @override
  Future<void> requestPayment() async {
    await _wait();
    if (failNextRequest) {
      failNextRequest = false;
      throw const AppException(AppError.noInternet);
    }
    if (_requests.any((r) => !r.isPaid)) {
      throw const AppException(AppError.requestOpen);
    }
    final days = _days.where((d) => d.status == DayStatus.recorded).toList();
    if (days.every((d) => d.entries.isEmpty)) {
      throw const AppException(AppError.nothingToRequest);
    }
    _requests.insert(
      0,
      PaymentRequest(
        id: 'r${_next++}',
        requestedAt: clock(),
        dates: [for (final d in days) d.date],
        dayIds: [for (final d in days) d.id!],
      ),
    );
    for (var i = 0; i < _days.length; i++) {
      if (_days[i].status == DayStatus.recorded) {
        _days[i] = _days[i].copyWith(status: DayStatus.awaiting);
      }
    }
  }

  @override
  Future<void> deleteNotices(List<String> ids) async {
    await _wait();
    _notices.removeWhere((n) => ids.contains(n.id));
  }

  @override
  Future<void> markNoticesRead() async {
    await _wait();
    for (var i = 0; i < _notices.length; i++) {
      final n = _notices[i];
      _notices[i] = OutputNotice(
        id: n.id,
        kind: n.kind,
        workDate: n.workDate,
        by: n.by,
        at: n.at,
        read: true,
      );
    }
  }

  // ---- Stand-ins for Dina's side (tests only) ----

  PaymentRequest? get _open {
    for (final r in _requests) {
      if (!r.isPaid) return r;
    }
    return null;
  }

  /// Dina lowers the first line of the open request by 2 pieces (the day
  /// stays Awaiting Dina) and the employee gets a notice.
  void sampleDinaCorrects() {
    final open = _open;
    if (open == null) return;
    final order = [..._days]..sort((a, b) => a.date.compareTo(b.date));
    for (final d in order) {
      if (!open.dayIds.contains(d.id) || d.entries.isEmpty) continue;
      final e = d.entries.first;
      final i = _index(d.id!);
      _days[i] = d.copyWith(
        entries: [
          e.reviewedAs(
            style: e.style,
            operation: e.operation,
            pieces: e.pieces > 2 ? e.pieces - 2 : 1,
          ),
          ...d.entries.skip(1),
        ],
      );
      _notices.insert(
        0,
        OutputNotice(
          id: 'n${_next++}',
          kind: NoticeKind.edited,
          workDate: d.date,
          by: 'Dina Pitarde',
          at: clock(),
        ),
      );
      return;
    }
  }

  /// Dina pays the open request in full.
  void sampleDinaPays({required PayMethod method, String? note}) {
    final open = _open;
    if (open == null) return;
    final i = _requests.indexOf(open);
    _requests[i] = open.paid(at: clock(), method: method, note: note);
    for (var k = 0; k < _days.length; k++) {
      if (open.dayIds.contains(_days[k].id)) {
        _days[k] = _days[k].copyWith(status: DayStatus.paid);
      }
    }
  }

  /// SAMPLE: one more notification about the day before yesterday.
  void addSampleNotice(NoticeKind kind) => _notices.insert(
    0,
    OutputNotice(
      id: 'sample-${_notices.length}',
      kind: kind,
      workDate: _today.subtract(const Duration(days: 2)),
      by: 'Dina Pitarde',
      at: clock(),
    ),
  );

  /// SAMPLE days and payments. Three recent days are recorded but not
  /// requested yet, so Request payment can be tried.
  void _sample(DateTime today) {
    DateTime day(int ago) => today.subtract(Duration(days: ago));
    DateTime at(DateTime d, int h, int m) =>
        DateTime(d.year, d.month, d.day, h, m);
    OutputEntry e(
      String id,
      String op,
      int pieces, {
      String style = 'Polo Straight',
      int? was,
    }) => OutputEntry(
      id: id,
      style: style,
      operation: op,
      pieces: pieces,
      originalPieces: was,
    );
    WorkDay worked(
      int ago,
      DayStatus status,
      List<OutputEntry> entries, {
      String? zeroReason,
    }) => WorkDay(
      id: 'day-$ago',
      date: day(ago),
      status: status,
      timeIn: at(day(ago), 8, 0),
      timeOut: at(day(ago), zeroReason == null ? 17 : 12, 0),
      entries: entries,
      zeroReason: zeroReason,
    );

    _days.addAll([
      worked(1, DayStatus.recorded, [
        e('s1', 'Attach Sleeve', 48),
        e('s2', 'Side Close', 36),
        e('s3', 'Hemming', 20, style: 'Polo Jack'),
      ]),
      worked(2, DayStatus.recorded, [
        e('s4', 'Collar Prep to Body', 30),
        e('s5', 'Join Shoulder', 60),
      ]),
      worked(
        3,
        DayStatus.recorded,
        const [],
        zeroReason: 'No cut pieces were ready today.',
      ),
      worked(4, DayStatus.paid, [
        e('s6', 'Attach Sleeve', 50),
        e('s7', 'Button Hole', 120),
      ]),
      worked(5, DayStatus.paid, [
        e('s8', 'Prep Sleeve', 70, was: 72),
        e('s9', 'Pocket', 40),
      ]),
      worked(8, DayStatus.paid, [e('s10', 'Hemming', 80)]),
      worked(9, DayStatus.paid, [e('s11', 'Side Close', 90)]),
    ]);
    _requests.addAll([
      PaymentRequest(
        id: 'p2',
        requestedAt: at(day(4), 17, 10),
        dates: [day(4), day(5)],
        dayIds: const ['day-4', 'day-5'],
        paidAt: at(day(3), 16, 30),
        method: PayMethod.cash,
      ),
      PaymentRequest(
        id: 'p1',
        requestedAt: at(day(8), 17, 5),
        dates: [day(8), day(9)],
        dayIds: const ['day-8', 'day-9'],
        paidAt: at(day(7), 10, 0),
        method: PayMethod.gcash,
        note: 'GCash ref 0012345',
      ),
    ]);
    // 11 older one-day payments, so Paid history has more than 10.
    for (var k = 0; k < 11; k++) {
      final ago = 11 + k * 2;
      _days.add(worked(ago, DayStatus.paid, [e('o$k', 'Attach Sleeve', 40)]));
      _requests.add(
        PaymentRequest(
          id: 'o$k',
          requestedAt: at(day(ago), 17, 0),
          dates: [day(ago)],
          dayIds: ['day-$ago'],
          paidAt: at(day(ago - 1), 9, 0),
          method: k.isEven ? PayMethod.cash : PayMethod.gcash,
        ),
      );
    }
  }
}

/// The sample repository wired to the app's clock (tests override with it).
SampleOutputRepository sampleOutputRepository(Ref ref) =>
    SampleOutputRepository(clock: ref.read(clockProvider));
