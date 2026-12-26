import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/connection/connection.dart';
import '../../core/widgets/common.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../auth/data/models.dart';
import 'data/output_models.dart';
import 'data/output_repository.dart';

/// Everything the employee's output screens show.
class OutputState {
  const OutputState({
    required this.today,
    required this.history,
    this.requests = const [],
    this.notices = const [],
    this.catalog = const OutputCatalog({}),
    this.pickable = const OutputCatalog({}),
    this.loading = false,
    this.loadError = false,
    this.hasData = true,
    this.isSample = false,
    this.lastStyle,
    this.submitting = false,
    this.submitFailed = false,
    this.requesting = false,
    this.requestFailed = false,
    this.saveFailed = false,
    this.pendingCount = 0,
  });

  final WorkDay today;

  /// Earlier days (and earlier sessions of today), newest first.
  final List<WorkDay> history;

  /// Payment requests, newest first.
  final List<PaymentRequest> requests;

  /// Changes Dina made to this employee's output (newest first).
  final List<OutputNotice> notices;

  /// The styles, operations and prices this employee may record.
  final OutputCatalog catalog;

  /// Only the job role's current styles and operations (Add output).
  final OutputCatalog pickable;

  /// Reading from the server (first load or a refresh).
  final bool loading;

  /// The last read failed (no internet); the screens offer Try again.
  final bool loadError;

  /// False until this phone has read the account's data once: the screens
  /// then show no amounts and no "nothing yet", which would be wrong.
  final bool hasData;

  /// Reading for the first time: the screens show grey shapes.
  bool get firstLoad => !hasData && loading;

  /// In-memory sample data (tests): the screens say "sample data".
  final bool isSample;

  /// The next Add output starts with the last style (GPT's draft).
  final String? lastStyle;
  final bool submitting;

  /// The last Time out did not reach the server; the work is kept for retry.
  final bool submitFailed;
  final bool requesting;
  final bool requestFailed;

  /// The last line change did not reach the server.
  final bool saveFailed;

  /// Actions saved on the phone, waiting for internet to be sent.
  final int pendingCount;

  int get unreadNotices => notices.where((n) => !n.read).length;

  /// The catalog for the Add output pickers. Server data is already limited
  /// to the employee's job role; the sample applies the same rule here.
  OutputCatalog pickCatalog(String? jobRole) =>
      isSample ? catalog.forJobRole(jobRole) : pickable;

  /// Today (when started) followed by the earlier days.
  List<WorkDay> get allDays => [
    if (today.status != DayStatus.notStarted) today,
    ...history,
  ];

  /// The request Dina has not paid yet (at most one).
  PaymentRequest? get openRequest {
    for (final r in requests) {
      if (!r.isPaid) return r;
    }
    return null;
  }

  /// History: what Dina paid in the last [paidHistoryDays] days, newest
  /// first. Paid on Dec 1 = shown Dec 1 to 10, gone on Dec 11.
  List<PaymentRequest> get recentlyPaid =>
      requests
          .where((r) => r.isPaid && inPaidHistory(r.paidAt!, today.date))
          .toList()
        ..sort((a, b) => b.paidAt!.compareTo(a.paidAt!));

  /// Timed-out days that are not in any request yet.
  List<WorkDay> get requestableDays =>
      allDays.where((d) => d.status == DayStatus.recorded).toList();

  /// A request needs at least one recorded line; days without output go along
  /// (Ken, 2026-12-26). Output, not pesos: work without a price counts too.
  bool get hasOutputToRequest =>
      requestableDays.any((d) => d.entries.isNotEmpty);

  /// Days of [request], newest first.
  List<WorkDay> daysOf(PaymentRequest request) => allDays
      .where(
        (d) => request.dayIds.isNotEmpty
            ? request.dayIds.contains(d.id)
            : request.dates.any((x) => _sameDay(x, d.date)),
      )
      .toList();

  /// What [request] is worth: the payment record once paid, else the days'
  /// priced total (Dina's corrections included). Always paid in full (Ken).
  double totalOf(PaymentRequest request, OutputCatalog catalog) =>
      request.paidAmount ??
      daysOf(request)
          .fold(0, (sum, d) => sum + Earnings.of(d.entries, catalog).total);

  /// Everything not paid yet: the unpaid days.
  double balance(OutputCatalog catalog) {
    var total = 0.0;
    for (final d in allDays) {
      if (unpaidStatuses.contains(d.status)) {
        total += Earnings.of(d.entries, catalog).total;
      }
    }
    return total;
  }

  OutputState copyWith({
    WorkDay? today,
    List<WorkDay>? history,
    List<PaymentRequest>? requests,
    List<OutputNotice>? notices,
    OutputCatalog? catalog,
    OutputCatalog? pickable,
    bool? loading,
    bool? loadError,
    bool? hasData,
    bool? isSample,
    String? lastStyle,
    bool? submitting,
    bool? submitFailed,
    bool? requesting,
    bool? requestFailed,
    bool? saveFailed,
    int? pendingCount,
  }) => OutputState(
    today: today ?? this.today,
    history: history ?? this.history,
    requests: requests ?? this.requests,
    notices: notices ?? this.notices,
    catalog: catalog ?? this.catalog,
    pickable: pickable ?? this.pickable,
    loading: loading ?? this.loading,
    loadError: loadError ?? this.loadError,
    hasData: hasData ?? this.hasData,
    isSample: isSample ?? this.isSample,
    lastStyle: lastStyle ?? this.lastStyle,
    submitting: submitting ?? this.submitting,
    submitFailed: submitFailed ?? this.submitFailed,
    requesting: requesting ?? this.requesting,
    requestFailed: requestFailed ?? this.requestFailed,
    saveFailed: saveFailed ?? this.saveFailed,
    pendingCount: pendingCount ?? this.pendingCount,
  );
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// The employee's styles, operations and prices (from the server).
final outputCatalogProvider = Provider<OutputCatalog>(
  (ref) => ref.watch(outputControllerProvider).catalog,
);

/// How long the sample data pretends a send takes (tests set it to zero).
final submitDelayProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 700),
);

/// See [timeInOpensHour]; tests can set another hour.
final timeInOpensHourProvider = Provider<int>((ref) => timeInOpensHour);

final outputControllerProvider =
    NotifierProvider<OutputController, OutputState>(OutputController.new);

/// The employee's day and payments – works OFFLINE (Ken, 2026-12-20):
/// every action is applied on the phone at once and put in a queue that is
/// kept on the phone; the queue is sent to the server, in order, whenever
/// there is internet. The phone's time is used for Time in / Time out. When
/// online, changes made elsewhere (Dina paying, Dina's corrections) arrive
/// in real time.
///
/// SECURITY (Ken's M4-09 rule, 2026-12-21): every account's data is its own.
/// The repository belongs to the signed-in person ([outputRepositoryProvider]
/// watches [signedInUserIdProvider]); switching accounts on the same phone
/// rebuilds this controller from nothing, and [_gen] stops any work still
/// running for the previous account from touching the new one.
class OutputController extends Notifier<OutputState> {
  late OutputRepository _boundRepo;
  OutputRepository get _repo => _boundRepo;
  DateTime _now() => ref.read(clockProvider)();

  /// Changes every time the controller is rebuilt (another account signed in).
  int _gen = 0;

  /// The last data from the server (or the copy kept on the phone).
  OutputSnapshot? _base;
  List<Map<String, dynamic>> _queue = [];

  /// The generation whose queue is being sent (-1 = none).
  int _flushing = -1;
  Timer? _retry;
  Timer? _debounce;
  void Function()? _unlisten;

  @override
  OutputState build() {
    ref.onDispose(() {
      _retry?.cancel();
      _debounce?.cancel();
      _unlisten?.call();
      _unlisten = null;
    });
    _boundRepo = ref.watch(outputRepositoryProvider);
    final gen = ++_gen;
    final now = _now();
    _queue = _repo.pending();
    _base = _repo.cached();
    Future.microtask(() async {
      if (gen != _gen) return;
      if (_base != null) _show();
      _unlisten = _repo.listen(_changedElsewhere);
      await sync();
    });
    return OutputState(
      today: WorkDay(
        date: DateTime(now.year, now.month, now.day),
        status: DayStatus.notStarted,
      ),
      history: const [],
      loading: true,
      hasData: false,
      pendingCount: _queue.length,
    );
  }

  void _online(bool online) {
    ref.read(onlineProvider.notifier).set(online);
    _retry?.cancel();
    // Offline: try again every 15 seconds until the internet is back.
    if (!online) _retry = Timer(const Duration(seconds: 15), sync);
  }

  void _toast(String Function(AppLocalizations l10n) text) =>
      ref.read(toastProvider.notifier).show(text);

  /// A change made elsewhere arrived in real time: read again (grouped).
  void _changedElsewhere() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), sync);
  }

  /// Sends what is waiting, then reads everything again from the server.
  Future<void> sync() async {
    final gen = _gen;
    final repo = _repo;
    await _flush();
    if (gen != _gen) return; // another account signed in meanwhile
    if (_queue.isNotEmpty) {
      _settle(loadError: false);
      return;
    }
    try {
      final snap = await repo.load();
      if (gen != _gen) return;
      _base = snap;
      _online(true);
      _show();
    } on AppException catch (e) {
      if (gen != _gen) return;
      if (e.error == AppError.noInternet) _online(false);
      _settle(loadError: _base == null);
    }
  }

  /// Ends "loading" without redrawing when nothing changed (a quiet retry
  /// every 15 s while offline must not keep the screen busy).
  void _settle({required bool loadError}) {
    if (state.loading || state.loadError != loadError) {
      state = state.copyWith(loading: false, loadError: loadError);
    }
  }

  /// Pull-down and Try again. Without any data yet, the screens show that
  /// they are loading again.
  Future<void> refresh() {
    if (!state.hasData) state = state.copyWith(loading: true, loadError: false);
    return sync();
  }

  /// Sends the waiting actions in order. Stops at the first one that can't
  /// reach the server (kept for later); an action the server refuses (its
  /// rules) is dropped with a toast so the rest can go.
  Future<void> _flush() async {
    final gen = _gen;
    if (_flushing == gen) return;
    _flushing = gen;
    final repo = _repo;
    final queue = _queue;
    try {
      while (queue.isNotEmpty && gen == _gen) {
        final a = queue.first;
        try {
          await _send(a, repo);
        } on AppException catch (e) {
          if (gen != _gen) return;
          if (e.error == AppError.noInternet || e.error == AppError.generic) {
            _online(false);
            return;
          }
          final error = e.error;
          // Deactivated: the work stays on the phone, in case the account is
          // switched on again. The internet is fine.
          if (error == AppError.notEmployee) {
            _online(true);
            return;
          }
          _toast(
            (l10n) => a['type'] == 'save_line'
                ? l10n.lineNotSaved(
                    '${a['operation']}, ${l10n.piecesCount(a['pieces'] as int)}',
                  )
                : errorText(l10n, error),
          );
        }
        queue.removeAt(0);
        // Saved under the owner's own key, even if another account signed in.
        await repo.savePending(queue);
        if (gen != _gen) return;
        state = state.copyWith(pendingCount: queue.length);
      }
    } finally {
      if (_flushing == gen) _flushing = -1;
    }
  }

  Future<void> _send(Map<String, dynamic> a, OutputRepository repo) {
    DateTime at() => DateTime.parse(a['at'] as String);
    // Sent more than 2 minutes after it happened = recorded offline.
    // Lines queued by an older version of the app have no time.
    DateTime typed() => a['at'] == null ? _now() : at();
    bool late() => _now().difference(at()) > const Duration(minutes: 2);
    return switch (a['type']) {
      'time_in' => repo.timeIn(
        id: a['id'] as String,
        at: at(),
        offline: late(),
      ),
      'save_line' => repo.saveLine(
        id: a['id'] as String,
        dayId: a['day'] as String,
        style: a['style'] as String,
        operation: a['operation'] as String,
        operationId: a['operation_id'] as String?,
        pieces: a['pieces'] as int,
        at: typed(),
      ),
      'delete_line' => repo.deleteLine(a['id'] as String, at: typed()),
      'time_out' => repo.timeOut(
        a['day'] as String,
        zeroReason: a['reason'] as String?,
        at: at(),
        offline: late(),
      ),
      _ => Future.value(),
    };
  }

  /// Adds an action to the queue (kept on the phone), shows it at once and
  /// tries to send it.
  Future<void> _enqueue(Map<String, dynamic> action) async {
    final gen = _gen;
    _queue.add({'at': _now().toIso8601String(), ...action});
    await _repo.savePending(_queue);
    if (gen != _gen) return;
    _show();
    await sync();
  }

  /// The screen = the server data with the waiting actions applied on top.
  void _show() {
    final now = _now();
    final base =
        _base ??
        OutputSnapshot(
          today: DateTime(now.year, now.month, now.day),
          catalog: const OutputCatalog({}),
          days: const [],
          requests: const [],
        );
    final days = [...base.days];
    final today = DateTime(now.year, now.month, now.day);
    int find(String id) => days.indexWhere((d) => d.id == id);
    for (final a in _queue) {
      switch (a['type']) {
        case 'time_in':
          if (find(a['id'] as String) >= 0) break;
          final at = DateTime.parse(a['at'] as String);
          final date = DateTime(at.year, at.month, at.day);
          final same = days.where((d) => _sameDay(d.date, date));
          days.insert(
            0,
            WorkDay(
              id: a['id'] as String,
              sessionNo: same.fold(0, (m, d) => max(m, d.sessionNo)) + 1,
              date: date,
              status: DayStatus.recording,
              timeIn: at,
            ),
          );
        case 'save_line':
          final i = find(a['day'] as String);
          if (i < 0) break;
          final entries = [...days[i].entries];
          final line = OutputEntry(
            id: a['id'] as String,
            style: a['style'] as String,
            operation: a['operation'] as String,
            pieces: a['pieces'] as int,
            operationId: a['operation_id'] as String?,
          );
          final j = entries.indexWhere((e) => e.id == line.id);
          if (j < 0) {
            entries.add(line);
          } else {
            entries[j] = line;
          }
          days[i] = days[i].copyWith(entries: entries);
        case 'delete_line':
          for (var i = 0; i < days.length; i++) {
            days[i] = days[i].copyWith(
              entries: days[i].entries.where((e) => e.id != a['id']).toList(),
            );
          }
        case 'time_out':
          final i = find(a['day'] as String);
          if (i < 0 || days[i].status != DayStatus.recording) break;
          final reason = a['reason'] as String?;
          days[i] = days[i].copyWith(
            status: DayStatus.recorded,
            timeOut: DateTime.parse(a['at'] as String),
            zeroReason: days[i].entries.isEmpty ? reason : null,
          );
      }
    }
    final todays = days.where((d) => _sameDay(d.date, today)).toList()
      ..sort((a, b) => b.sessionNo.compareTo(a.sessionNo));
    final latest = todays.isEmpty ? null : todays.first;
    final fresh = latest == null;
    state = state.copyWith(
      today: fresh
          ? WorkDay(date: today, status: DayStatus.notStarted)
          : latest,
      history: [
        for (final d in days)
          if (fresh || d.id != latest.id) d,
      ],
      requests: base.requests,
      notices: base.notices,
      catalog: base.catalog,
      pickable: base.pickable,
      isSample: _repo.isSample,
      loading: false,
      loadError: false,
      hasData: _base != null,
      pendingCount: _queue.length,
    );
  }

  /// Before 5:00 AM (phone time) Time in is closed (Ken, 2026-12-21); the
  /// server checks it too.
  bool get timeInOpen => _now().hour >= ref.read(timeInOpensHourProvider);

  Future<void> timeIn() async {
    if (state.today.status != DayStatus.notStarted) return;
    if (!timeInOpen) {
      _toast((l10n) => l10n.timeInOpensAt5);
      return;
    }
    await _enqueue({
      'type': 'time_in',
      'id': newId(),
      'at': _now().toIso8601String(),
    });
  }

  static final _random = Random.secure();

  /// A new id made on the phone, so a retry never adds anything twice.
  static String newId() {
    String hex(int n) =>
        [for (var i = 0; i < n; i++) _random.nextInt(16).toRadixString(16)]
            .join();
    return '${hex(8)}-${hex(4)}-4${hex(3)}-a${hex(3)}-${hex(12)}';
  }

  /// Adds a new entry, or replaces the one with [id] (works offline).
  Future<bool> saveEntry({
    String? id,
    required String style,
    required String operation,
    required int pieces,
  }) async {
    final day = state.today;
    if (!day.isEditable || day.id == null || pieces <= 0) return false;
    state = state.copyWith(lastStyle: style);
    // A saved line keeps its own operation, also when it was switched off or
    // deleted since: its pieces can still be corrected (Ken, 2026-12-26).
    String? own;
    for (final e in day.entries) {
      if (e.id == id && e.style == style && e.operation == operation) {
        own = e.operationId;
      }
    }
    final operationId = own ?? state.catalog.idFor(style, operation);
    // Ken (M2-11): one line per style + operation in a day. Saving the same
    // style and operation again adds the pieces to the line already there
    // (Button Hole 30 + 24 = one Button Hole 54). A different style stays a
    // separate line. Lines above the server's limit stay apart.
    OutputEntry? twin;
    for (final e in day.entries) {
      if (e.id != id &&
          e.style == style &&
          e.operation == operation &&
          // A new operation can have the name of a deleted one.
          (e.operationId == null || e.operationId == operationId)) {
        twin = e;
        break;
      }
    }
    if (twin != null && twin.pieces + pieces <= maxLinePieces) {
      await _enqueue({
        'type': 'save_line',
        'id': twin.id,
        'day': day.id,
        'style': style,
        'operation': operation,
        'operation_id': operationId,
        'pieces': twin.pieces + pieces,
      });
      // An edited line that now matches another one is folded into it.
      if (id != null) await _enqueue({'type': 'delete_line', 'id': id});
      return true;
    }
    await _enqueue({
      'type': 'save_line',
      'id': id ?? newId(),
      'day': day.id,
      'style': style,
      'operation': operation,
      'operation_id': operationId,
      'pieces': pieces,
    });
    return true;
  }

  /// The server's limit for one line (save_line: 1 … 99999 pieces).
  static const maxLinePieces = 99999;

  Future<void> deleteEntry(String id) async {
    if (!state.today.isEditable) return;
    await _enqueue({'type': 'delete_line', 'id': id});
  }

  /// Time out: saves and locks today on the phone at once (sent when there
  /// is internet). A zero-output day needs [zeroReason].
  Future<bool> timeOut({String? zeroReason}) async {
    final day = state.today;
    if (day.status != DayStatus.recording || day.id == null) return false;
    final reason = zeroReason?.trim() ?? '';
    if (day.entries.isEmpty && reason.isEmpty) return false;
    await _enqueue({
      'type': 'time_out',
      'day': day.id,
      'reason': reason.isEmpty ? null : reason,
      'at': _now().toIso8601String(),
    });
    return true;
  }

  /// Whether Request payment can be pressed now.
  bool get canRequest =>
      state.openRequest == null &&
      !state.requesting &&
      state.hasOutputToRequest;

  /// Sends every timed-out unpaid day to Dina in one request. Needs the
  /// internet. Returns null when sent, else what went wrong. Only one open request at a
  /// time; it cannot be cancelled (Ken).
  Future<AppError?> requestPayment() async {
    if (!canRequest) {
      return state.openRequest != null || state.requesting
          ? AppError.requestOpen
          : AppError.nothingToRequest;
    }
    final gen = _gen;
    final repo = _repo;
    state = state.copyWith(requesting: true);
    try {
      await _flush();
      if (gen != _gen) return AppError.generic;
      if (_queue.isNotEmpty) throw const AppException(AppError.noInternet);
      await repo.requestPayment();
      if (gen != _gen) return AppError.generic;
      _online(true);
      await sync();
      if (gen != _gen) return AppError.generic;
      state = state.copyWith(requesting: false);
      return null;
    } catch (e) {
      if (gen != _gen) return AppError.generic;
      final error = e is AppException ? e.error : AppError.generic;
      if (error == AppError.noInternet) _online(false);
      state = state.copyWith(requesting: false);
      return error;
    }
  }

  /// The employee opened the list of Dina's changes.
  Future<void> markNoticesRead() async {
    if (state.unreadNotices == 0) return;
    final gen = _gen;
    try {
      await _repo.markNoticesRead();
      if (gen != _gen) return;
      await sync();
    } catch (_) {
      // Marked next time; nothing is lost.
    }
  }

  /// Deletes notifications from the employee's list. Needs the internet;
  /// false (with a toast) when it could not be done.
  Future<bool> deleteNotices(Set<String> ids) async {
    final gen = _gen;
    try {
      await _repo.deleteNotices(ids.toList());
      if (gen != _gen) return false;
      state = state.copyWith(
        notices: state.notices.where((n) => !ids.contains(n.id)).toList(),
      );
      await sync();
      return gen == _gen;
    } on AppException catch (e) {
      if (gen != _gen) return false;
      if (e.error == AppError.noInternet) _online(false);
      _toast((l10n) => l10n.noticesNotDeleted);
      return false;
    }
  }
}
