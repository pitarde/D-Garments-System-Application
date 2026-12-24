/// Modules 5 and 6 (Ken, 2026-12-22): Dina's analytics, reports and the
/// 3-weekly archive. The numbers and rules (low output, prediction,
/// suggestions) come from the database (analytics_snapshot), so the app and
/// Ken's portal always agree. Read only.
library;

double _d(Object? v) => (v as num?)?.toDouble() ?? 0;
int _i(Object? v) => (v as num?)?.toInt() ?? 0;
double? _dn(Object? v) => (v as num?)?.toDouble();
DateTime _date(Object? v) => DateTime.parse(v as String);
DateTime? _time(Object? v) =>
    v == null ? null : DateTime.parse(v as String).toLocal();
Iterable<Map<String, dynamic>> _rows(Object? v) =>
    ((v as List?) ?? const []).cast<Map<String, dynamic>>();

/// First and last day of a period (dates only).
typedef DayRange = ({DateTime from, DateTime to});

enum InsightPeriod { thisWeek, lastWeek, thisMonth }

DayRange rangeOf(InsightPeriod p, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  DateTime add(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
  final monday = add(today, 1 - today.weekday);
  return switch (p) {
    InsightPeriod.lastWeek => (from: add(monday, -7), to: add(monday, -1)),
    InsightPeriod.thisMonth => (
      from: DateTime(today.year, today.month),
      to: today,
    ),
    InsightPeriod.thisWeek => (from: monday, to: add(monday, 6)),
  };
}

/// "2026-12-19" for the server and file names.
String isoDay(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

class InsightTotals {
  InsightTotals.fromJson(Map<String, dynamic> j)
    : pieces = _i(j['pieces']),
      amount = _d(j['amount']),
      workerDays = _i(j['worker_days']),
      workers = _i(j['workers']),
      unpriced = _i(j['unpriced']);
  final int pieces, workerDays, workers, unpriced;
  final double amount;
}

/// One bar of the chart: a day, or the days [date] to [to] of one week.
class InsightBar {
  const InsightBar(this.date, this.to, this.pieces, this.amount);
  InsightBar.fromJson(Map<String, dynamic> j)
    : date = _date(j['date']),
      to = _date(j['date']),
      pieces = _d(j['pieces']),
      amount = _d(j['amount']);
  final DateTime date, to;
  final double pieces, amount;
}

class EmployeeInsight {
  EmployeeInsight.fromJson(Map<String, dynamic> j)
    : name = j['name'] as String,
      jobRole = j['job_role'] as String? ?? '',
      days = _i(j['days']),
      pieces = _i(j['pieces']),
      amount = _d(j['amount']),
      unpriced = _i(j['unpriced']),
      perDay = _dn(j['per_day']),
      usual = _dn(j['usual']),
      changePct = (j['change_pct'] as num?)?.toInt(),
      low = j['low'] == true;
  final String name, jobRole;
  final int days, pieces, unpriced;
  final double amount;

  /// Peso value per day worked, now and in the 4 weeks before (null = not
  /// enough days to know their usual).
  final double? perDay, usual;

  /// Null = not judged (no usual yet, or a price is missing).
  final int? changePct;

  /// 20% or more below their own usual (Ken's rule).
  final bool low;
}

class OperationInsight {
  OperationInsight.fromJson(Map<String, dynamic> j)
    : style = j['style'] as String,
      operation = j['operation'] as String,
      pieces = _i(j['pieces']),
      amount = _d(j['amount']),
      workers = _i(j['workers']),
      unpriced = _i(j['unpriced']),
      previous = _i(j['previous']),
      behind = j['behind'] == true;
  final String style, operation;
  final int pieces, workers, unpriced, previous;
  final double amount;
  final bool behind;
}

/// A style of the catalog with its totals (style_snapshot). [workers] counts
/// different people; [idle] = its active operations without output, A–Z.
class StyleInsight {
  StyleInsight.fromJson(Map<String, dynamic> j)
    : name = j['style'] as String,
      pieces = _i(j['pieces']),
      amount = _d(j['amount']),
      workers = _i(j['workers']),
      unpriced = _i(j['unpriced']),
      idle = ((j['idle'] as List?) ?? const []).cast<String>();
  final String name;
  final int pieces, workers, unpriced;
  final double amount;
  final List<String> idle;
}

/// Next week = the average of the last 4 full weeks; at least 2 are needed.
class Forecast {
  Forecast.fromJson(Map<String, dynamic> j)
    : enough = j['enough'] == true,
      weeks = _i(j['weeks']),
      from = _date(j['from']),
      to = _date(j['to']),
      pieces = _i(j['pieces']),
      amount = _d(j['amount']);
  final bool enough;
  final int weeks, pieces;
  final DateTime from, to;
  final double amount;
}

class Analytics {
  /// [styles] = the answer of style_snapshot for the same period.
  Analytics.fromJson(Map<String, dynamic> j, {List<dynamic> styles = const []})
    : styles = [for (final x in _rows(styles)) StyleInsight.fromJson(x)],
      now = InsightTotals.fromJson(j['now'] as Map<String, dynamic>),
      previous = InsightTotals.fromJson(j['previous'] as Map<String, dynamic>),
      previousFrom = _date((j['previous'] as Map)['from']),
      previousTo = _date((j['previous'] as Map)['to']),
      series = [for (final x in _rows(j['series'])) InsightBar.fromJson(x)],
      employees = [
        for (final x in _rows(j['employees'])) EmployeeInsight.fromJson(x),
      ],
      operations = [
        for (final x in _rows(j['operations'])) OperationInsight.fromJson(x),
      ],
      forecast = Forecast.fromJson(j['forecast'] as Map<String, dynamic>),
      suggestions = _rows(j['suggestions']).toList(),
      unpaidNow = _d(j['unpaid_now']),
      paid = _d(j['paid']);

  final InsightTotals now, previous;
  final DateTime previousFrom, previousTo;
  final List<InsightBar> series;
  final List<EmployeeInsight> employees;
  final List<OperationInsight> operations;
  final List<StyleInsight> styles;

  /// A style's operations with output, the most pieces first.
  List<OperationInsight> operationsOf(String style) => [
    for (final o in operations)
      if (o.style == style) o,
  ]..sort((a, b) => b.pieces.compareTo(a.pieces));
  final Forecast forecast;

  /// What to do next, most urgent first: {code, name/style/operation, …}.
  final List<Map<String, dynamic>> suggestions;
  final double unpaidNow, paid;

  /// A week shows its days; a month shows its weeks.
  bool get weekly => series.length > 7;

  List<InsightBar> get bars {
    if (!weekly) return series;
    final weeks = <DateTime, InsightBar>{};
    for (final x in series) {
      final d = x.date;
      final monday = DateTime(d.year, d.month, d.day + 1 - d.weekday);
      final w = weeks[monday];
      weeks[monday] = InsightBar(
        w?.date ?? d, // a month can start in the middle of a week
        d,
        (w?.pieces ?? 0) + x.pieces,
        (w?.amount ?? 0) + x.amount,
      );
    }
    return weeks.values.toList();
  }

  /// Why the value changed: from more/fewer work days, and from more/less
  /// work per day; together the whole change. Null = nothing to compare.
  ({double total, double days, double perDay})? get drivers {
    if (previous.amount <= 0 || previous.workerDays <= 0) return null;
    final total = now.amount - previous.amount;
    final days =
        (now.workerDays - previous.workerDays) *
        previous.amount /
        previous.workerDays;
    return (total: total, days: days, perDay: total - days);
  }
}

/// Change in % against the period before; null when there was nothing.
int? changePct(num now, num before) =>
    before > 0 ? ((now / before - 1) * 100).round() : null;

// ------------------------------------------------------------------ reports

/// Every record of a period (report_snapshot, or a saved archive).
class ReportData {
  ReportData.fromJson(Map<String, dynamic> j)
    : from = _date(j['from']),
      to = _date(j['to']),
      madeAt = _time(j['made_at'])!,
      summary = j['summary'] as Map<String, dynamic>,
      employees = _rows(j['employees']).toList(),
      operations = _rows(j['operations']).toList(),
      lines = _rows(j['lines']).toList(),
      days = _rows(j['days']).toList(),
      payments = _rows(j['payments']).toList();
  final DateTime from, to, madeAt;
  final Map<String, dynamic> summary;
  final List<Map<String, dynamic>> employees, operations, lines, days, payments;
}

class ArchiveInfo {
  ArchiveInfo.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      from = _date(j['from']),
      to = _date(j['to']),
      pieces = _i((j['summary'] as Map?)?['pieces']),
      amount = _d((j['summary'] as Map?)?['amount']);
  final String id;
  final DateTime from, to;
  final int pieces;
  final double amount;
}

class ArchiveList {
  ArchiveList.fromJson(Map<String, dynamic> j)
    : nextFrom = j['next_from'] == null ? null : _date(j['next_from']),
      nextTo = j['next_to'] == null ? null : _date(j['next_to']),
      archives = [
        for (final x in _rows(j['archives'])) ArchiveInfo.fromJson(x),
      ];
  final DateTime? nextFrom, nextTo;
  final List<ArchiveInfo> archives;

  /// Saved shortly after midnight of the day after the last Sunday.
  DateTime? get nextOn => nextTo == null
      ? null
      : DateTime(nextTo!.year, nextTo!.month, nextTo!.day + 1);
}
