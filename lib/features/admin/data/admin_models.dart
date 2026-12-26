/// Admin (Dina) – Module 2 review and payment (UI test version, 2026-12-19).
///
/// Shapes Dina's screens need, filled with SAMPLE data in memory only
/// (Ken: "only the front-end, the back-end later"). Rules: SECOND_BRAIN.md,
/// "ADMIN (DINA) ANSWERS" and GPT's Admin Dina UI report.
library;

import '../../output/data/output_models.dart';

enum WorkerKind { inside, outside }

/// Where a worker is today. Inside and outside workers both time in and out
/// (Ken, 2026-12-19: no difference between them).
enum TodayStatus { notTimedIn, recording, timedOut }

/// One employee as Dina sees them. Account fields are read-only here: the
/// Super Admin (Ken) edits accounts in the portal.
/// One operation that is off, with the moment it went off.
typedef SwitchedOff = ({OutputCatalog catalog, DateTime offAt});

class AdminEmployee {
  const AdminEmployee({
    required this.id,
    required this.name,
    required this.kind,
    required this.jobRole,
    required this.method,
    this.mobile,
    this.gcashNo,
    this.address,
    this.today = TodayStatus.notTimedIn,
    this.unrequestedDays = const [],
    this.catalog = const OutputCatalog({}),
    this.switchedOff = const [],
    this.active = true,
  });

  final String id;
  final String name;

  /// False = deactivated (or no longer an employee), but there is still work
  /// to pay or a recent payment to show (Ken, 2026-12-24).
  final bool active;
  final WorkerKind kind;

  /// Sewer, Trimmer/Folder or All Around.
  final String jobRole;
  final PayMethod method;
  final String? mobile;
  final String? gcashNo;

  /// Dina sees the employee's address too (Ken, M2-25).
  final String? address;
  final TodayStatus today;

  /// Timed-out days the employee has not asked to be paid for yet. Dina
  /// only views these; she changes output inside a request review.
  final List<WorkDay> unrequestedDays;

  /// What this employee may record (their job role's list, with prices):
  /// Dina's Edit line / Add missing line use it.
  final OutputCatalog catalog;

  /// Operations of their job role that were switched off or deleted lately.
  final List<SwitchedOff> switchedOff;

  /// What Dina can add to [day]: also what was still on when it started
  /// (Ken, 2026-12-26; the server checks it too). The same name in use wins.
  OutputCatalog catalogOn(WorkDay day) {
    final start = day.timeIn;
    var off = const OutputCatalog({});
    for (final x in switchedOff) {
      if (start != null && x.offAt.isAfter(start)) off = off.merge(x.catalog);
    }
    return off.merge(catalog);
  }

  AdminEmployee copyWith({OutputCatalog? catalog, bool? active}) =>
      AdminEmployee(
        id: id,
        name: name,
        kind: kind,
        jobRole: jobRole,
        method: method,
        mobile: mobile,
        gcashNo: gcashNo,
        address: address,
        today: today,
        unrequestedDays: unrequestedDays,
        catalog: catalog ?? this.catalog,
        switchedOff: switchedOff,
        active: active ?? this.active,
      );
}

/// A payment request as Dina reviews it: the employee's days, who is
/// reviewing, and – once paid – how, when and any later adjustment.
class AdminRequest {
  const AdminRequest({
    required this.id,
    required this.employeeId,
    required this.requestedAt,
    required this.days,
    this.reviewer,
    this.reviewerLeft = false,
    this.paidAt,
    this.method,
    this.note,
    this.paidAmount,
    this.adjustedBy,
    this.adjustedAt,
    this.previousAmount,
  });

  final String id;
  final String employeeId;
  final DateTime requestedAt;
  final List<WorkDay> days;

  /// The admin reviewing it. Only that admin can change or pay it (GPT's
  /// report: prevent two admins paying the same request; the server will
  /// enforce this too).
  final String? reviewer;

  /// The reviewer's account is closed: another admin may continue.
  final bool reviewerLeft;

  final DateTime? paidAt;
  final PayMethod? method;
  final String? note;

  /// What the payment record says was paid (always the full total).
  final double? paidAmount;

  /// Paid output changed later (GPT's report, from Ken): the payment record
  /// shows the new total, who adjusted it, when, and the amount before.
  final String? adjustedBy;
  final DateTime? adjustedAt;
  final double? previousAmount;

  bool get isPaid => paidAt != null;

  int get pieces =>
      days.fold(0, (sum, d) => sum + d.entries.fold(0, (s, e) => s + e.pieces));

  /// Priced total (lines without a rate are left out – never invented).
  double total(OutputCatalog catalog) =>
      days.fold(0, (sum, d) => sum + Earnings.of(d.entries, catalog).total);

  /// How many lines have no rate yet (these block payment).
  int pendingLines(OutputCatalog catalog) => [
    for (final d in days)
      for (final e in d.entries)
        if (catalog.rateOf(e) == null) e,
  ].length;

  AdminRequest copyWith({
    List<WorkDay>? days,
    String? reviewer,
    DateTime? paidAt,
    PayMethod? method,
    String? note,
    double? paidAmount,
    String? adjustedBy,
    DateTime? adjustedAt,
    double? previousAmount,
  }) => AdminRequest(
    id: id,
    employeeId: employeeId,
    requestedAt: requestedAt,
    days: days ?? this.days,
    reviewer: reviewer ?? this.reviewer,
    reviewerLeft: reviewerLeft,
    paidAt: paidAt ?? this.paidAt,
    method: method ?? this.method,
    note: note ?? this.note,
    paidAmount: paidAmount ?? this.paidAmount,
    adjustedBy: adjustedBy ?? this.adjustedBy,
    adjustedAt: adjustedAt ?? this.adjustedAt,
    previousAmount: previousAmount ?? this.previousAmount,
  );
}
