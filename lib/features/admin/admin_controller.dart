import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/connection/connection.dart';
import '../../core/widgets/common.dart';
import '../../l10n/generated/app_localizations.dart';

import '../auth/data/models.dart';
import '../output/data/output_models.dart';
import '../output/output_controller.dart';
import 'data/admin_models.dart';
import 'data/admin_repository.dart';

/// Everything Dina's screens show.
class AdminState {
  const AdminState({
    required this.employees,
    required this.requests,
    this.catalog = const OutputCatalog({}),
    this.loading = false,
    this.loadError = false,
    this.hasData = true,
    this.isSample = false,
    this.paying = false,
    this.payFailed = false,
  });

  final List<AdminEmployee> employees;
  final List<AdminRequest> requests;

  /// Prices of every style/operation the screens show.
  final OutputCatalog catalog;
  final bool loading;
  final bool loadError;

  /// False until Dina's data was read once: the screens then show no counts,
  /// no amounts and no "nothing waiting", which would be wrong.
  final bool hasData;

  /// Reading for the first time: the screens show grey shapes. After a
  /// failure the message stays during the quiet retries.
  bool get firstLoad => !hasData && !loadError;
  final bool isSample;
  final bool paying;

  /// The last Mark as paid did not reach the server; nothing was paid.
  final bool payFailed;

  /// Never fails: a request must stay readable and payable, whatever happened
  /// to the account.
  AdminEmployee employee(String id) => employees.firstWhere(
    (e) => e.id == id,
    orElse: () => AdminEmployee(
      id: id,
      name: '–',
      kind: WorkerKind.inside,
      jobRole: '',
      method: PayMethod.cash,
      active: false,
    ),
  );

  AdminRequest request(String id) => requests.firstWhere((r) => r.id == id);

  /// Waiting requests, OLDEST first (first come, first paid).
  List<AdminRequest> get awaiting =>
      requests.where((r) => !r.isPaid).toList()
        ..sort((a, b) => a.requestedAt.compareTo(b.requestedAt));

  /// What was paid in the last [paidHistoryDays] days, NEWEST payment first
  /// (Ken, 2026-12-23: like the employees' History). Older payments only
  /// leave the lists; the records stay (portal, reports, Analytics).
  List<AdminRequest> recentlyPaid(DateTime today) =>
      requests
          .where((r) => r.isPaid && inPaidHistory(r.paidAt!, today))
          .toList()
        ..sort((a, b) => b.paidAt!.compareTo(a.paidAt!));

  AdminRequest? openRequestOf(String employeeId) {
    for (final r in requests) {
      if (r.employeeId == employeeId && !r.isPaid) return r;
    }
    return null;
  }

  List<AdminRequest> recentlyPaidOf(String employeeId, DateTime today) =>
      recentlyPaid(today).where((r) => r.employeeId == employeeId).toList();

  AdminState copyWith({
    List<AdminEmployee>? employees,
    List<AdminRequest>? requests,
    OutputCatalog? catalog,
    bool? loading,
    bool? loadError,
    bool? hasData,
    bool? isSample,
    bool? paying,
    bool? payFailed,
  }) => AdminState(
    employees: employees ?? this.employees,
    requests: requests ?? this.requests,
    catalog: catalog ?? this.catalog,
    loading: loading ?? this.loading,
    loadError: loadError ?? this.loadError,
    hasData: hasData ?? this.hasData,
    isSample: isSample ?? this.isSample,
    paying: paying ?? this.paying,
    payFailed: payFailed ?? this.payFailed,
  );
}

/// Result of a change Dina tries to make to a request.
enum AdminChange {
  ok,

  /// Another admin is reviewing this request.
  notYours,

  /// The request is paid and the changed line has no rate: the payment
  /// record can't be recalculated until the Super Admin sets the price.
  noRateForPaid,

  /// Not saved (no internet or another problem); nothing changed.
  failed,
}

final adminControllerProvider = NotifierProvider<AdminController, AdminState>(
  AdminController.new,
);

/// Prices for Dina's screens (from the server).
final adminCatalogProvider = Provider<OutputCatalog>(
  (ref) => ref.watch(adminControllerProvider).catalog,
);

/// Dina's review and payments. Every action is saved on the server (which
/// enforces the reviewer, the price rule and the audit history, and
/// notifies the employee), then the screens reload.
///
/// SECURITY (Ken's M4-09 rule): the repository belongs to the signed-in admin
/// (it watches [signedInUserIdProvider]); another account on the same phone
/// rebuilds this from nothing, and [_gen] stops old work from writing here.
class AdminController extends Notifier<AdminState> {
  late AdminRepository _boundRepo;
  AdminRepository get _repo => _boundRepo;
  int _gen = 0;
  Timer? _retry;
  Timer? _debounce;
  void Function()? _unlisten;

  @override
  AdminState build() {
    ref.onDispose(() {
      _retry?.cancel();
      _debounce?.cancel();
      _unlisten?.call();
      _unlisten = null;
    });
    _boundRepo = ref.watch(adminRepositoryProvider);
    final gen = ++_gen;
    Future.microtask(() async {
      if (gen != _gen) return;
      _unlisten = _repo.listen(_changedElsewhere);
      await refresh();
    });
    return const AdminState(
      employees: [],
      requests: [],
      loading: true,
      hasData: false,
    );
  }

  /// A change arrived in real time (a new request, a Time in…): read again.
  void _changedElsewhere() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), refresh);
  }

  void _online(bool online) {
    ref.read(onlineProvider.notifier).set(online);
    _retry?.cancel();
    // Offline: Dina keeps seeing the last data; try again every 15 s.
    if (!online) _retry = Timer(const Duration(seconds: 15), refresh);
  }

  void _toast(String Function(AppLocalizations l10n) text) =>
      ref.read(toastProvider.notifier).show(text);

  /// Toast for an action that could not be done (Ken: toasts, not boxes).
  void _failed(Object e) {
    final error = e is AppException ? e.error : AppError.generic;
    if (error == AppError.noInternet) _online(false);
    _toast(
      (l10n) => error == AppError.noInternet
          ? l10n.notSavedTryAgain
          : errorText(l10n, error),
    );
  }

  /// Try again: shows that it is loading again.
  Future<void> retry() {
    if (!state.hasData) state = state.copyWith(loadError: false);
    return refresh();
  }

  Future<void> refresh() async {
    final gen = _gen;
    if (!state.loading) state = state.copyWith(loading: true);
    try {
      final s = await _repo.load();
      if (gen != _gen) return; // another account signed in meanwhile
      _online(true);
      // A person or payment the server no longer sends (paid more than
      // [paidHistoryDays] days ago) may still be open on the screen.
      final people = {for (final e in s.employees) e.id};
      final known = {for (final r in s.requests) r.id};
      state = state.copyWith(
        employees: [
          ...s.employees,
          for (final e in state.employees)
            if (!people.contains(e.id)) e.copyWith(active: false),
        ],
        requests: [
          ...s.requests,
          for (final r in state.requests)
            if (r.isPaid && !known.contains(r.id)) r,
        ],
        catalog: s.catalog,
        isSample: _repo.isSample,
        loading: false,
        loadError: false,
        hasData: true,
      );
    } catch (e) {
      if (gen != _gen) return;
      if (e is AppException && e.error == AppError.noInternet) _online(false);
      // Keep what is on screen; "Try again" only when there is nothing.
      final error = !state.hasData;
      if (state.loading || state.loadError != error) {
        state = state.copyWith(loading: false, loadError: error);
      }
    }
  }

  /// Opening a waiting request makes [me] its reviewer when nobody is.
  Future<void> claim(String requestId, String me) async {
    final r = state.request(requestId);
    if (r.isPaid || r.reviewer != null) return;
    try {
      await _repo.claim(requestId);
    } catch (_) {
      // Not claimed now; the next change claims it on the server anyway.
    }
    await refresh();
  }

  /// Whether [me] may change or pay [r] (nobody else is reviewing it).
  bool canEdit(AdminRequest r, String me) =>
      r.reviewer == null || r.reviewer == me || r.reviewerLeft;

  Future<AdminChange> _change(Future<void> Function() action) async {
    try {
      await action();
      return AdminChange.ok;
    } on AppException catch (e) {
      if (e.error == AppError.noInternet) _online(false);
      return switch (e.error) {
        AppError.notYourRequest => AdminChange.notYours,
        AppError.noRateForPaid => AdminChange.noRateForPaid,
        _ => AdminChange.failed,
      };
    } finally {
      await refresh();
    }
  }

  /// Edits line [entryId] of day [dayIndex], or adds a new line when
  /// [entryId] is null; what the employee entered is kept so they see it.
  Future<AdminChange> saveLine({
    required String requestId,
    required int dayIndex,
    String? entryId,
    required String style,
    required String operation,
    required int pieces,
    required String me,
  }) async {
    final r = state.request(requestId);
    if (!canEdit(r, me)) return AdminChange.notYours;
    final emp = state.employee(r.employeeId);
    // The line's own operation, also when it was switched off since.
    String? operationId;
    for (final e in r.days[dayIndex].entries) {
      if (e.id == entryId && e.style == style && e.operation == operation) {
        operationId = e.operationId;
      }
    }
    return _change(
      () => _repo.saveLine(
        requestId: requestId,
        dayId: r.days[dayIndex].id!,
        lineId: entryId ?? OutputController.newId(),
        style: style,
        operation: operation,
        operationId:
            operationId ??
            emp.catalogOn(r.days[dayIndex]).idFor(style, operation) ??
            state.catalog.idFor(style, operation),
        pieces: pieces,
      ),
    );
  }

  /// Deletes a line (an employee's line is kept as "removed" so they see it).
  Future<AdminChange> deleteLine({
    required String requestId,
    required int dayIndex,
    required String entryId,
    required String me,
  }) async {
    final r = state.request(requestId);
    if (!canEdit(r, me)) return AdminChange.notYours;
    return _change(
      () => _repo.deleteLine(requestId: requestId, lineId: entryId),
    );
  }

  /// Whether [me] can pay [r] now: waiting, mine (or nobody's), all priced.
  bool canPay(AdminRequest r, String me) =>
      !r.isPaid && canEdit(r, me) && r.pendingLines(state.catalog) == 0;

  /// Records the full payment. The server never pays a request twice.
  Future<bool> markPaid({
    required String requestId,
    required PayMethod method,
    String? note,
    required String me,
  }) async {
    final r = state.request(requestId);
    if (state.paying || !canPay(r, me)) return false;
    final gen = _gen;
    state = state.copyWith(paying: true, payFailed: false);
    try {
      await _repo.markPaid(requestId: requestId, method: method, note: note);
      await refresh();
      if (gen != _gen) return false;
      state = state.copyWith(paying: false);
      return true;
    } catch (e) {
      if (gen != _gen) return false;
      _failed(e);
      await refresh();
      state = state.copyWith(paying: false, payFailed: true);
      return false;
    }
  }
}
