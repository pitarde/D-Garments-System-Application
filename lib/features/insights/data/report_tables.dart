import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../output/data/output_models.dart';
import '../../output/widgets/output_widgets.dart';
import 'insights_models.dart';
import 'report_files.dart';

String reportFileName(ReportData r, {required bool archive}) =>
    'Dinas-Garments-${archive ? 'Archive' : 'Report'}-'
    '${isoDay(r.from)}-to-${isoDay(r.to)}';

/// The same six tables, in the same order, as Ken's portal.
ReportFile reportFile(
  AppLocalizations l,
  String locale,
  ReportData r, {
  required bool archive,
}) {
  final day = DateFormat.yMMMd(locale);
  final time = DateFormat.jm(locale);
  ReportColumn text(String label, [double width = 18]) =>
      (label: label, type: CellType.text, width: width);
  ReportColumn whole(String label) =>
      (label: label, type: CellType.whole, width: 11);
  ReportColumn php(String label) =>
      (label: '$label (PHP)', type: CellType.money, width: 16);
  DateTime? when(Object? v) =>
      v == null ? null : DateTime.parse(v as String).toLocal();
  String date(Object? v) => switch (when(v)) {
    null => '',
    final d => isoDay(d),
  };
  String clock(Object? v) => switch (when(v)) {
    null => '',
    final d => time.format(d),
  };
  String place(Object? v) => switch (v) {
    'inside' => l.workerInside,
    'outside' => l.workerOutside,
    _ => '',
  };
  String status(Object? v) => switch (DayStatus.values.asNameMap()[v]) {
    null => '$v',
    final s => dayStatusText(l, s),
  };
  num n(Object? v) => (v as num?) ?? 0;
  String joined(List<Object?> parts) =>
      parts.where((x) => x != null && x != false && x != '').join(' · ');
  final s = r.summary;

  return ReportFile(
    title:
        "Dina's Garments · ${archive ? l.repArchiveTitle : l.repReportTitle}",
    subtitle: l.repSubtitle(
      day.format(r.from),
      day.format(r.to),
      '${day.format(r.madeAt)} ${time.format(r.madeAt)}',
    ),
    empty: l.repNothing,
    page: l.repPage('#', '##'),
    tables: [
      ReportTable(
        l.repSummary,
        [text(l.repItem, 34), text(l.repValue, 20)],
        [
          [l.repEmployees, wholeText(n(s['workers']))],
          [l.anWorkDays, wholeText(n(s['worker_days']))],
          [l.colPieces, wholeText(n(s['pieces']))],
          ['${l.anWorkValue} (PHP)', moneyText(n(s['amount']))],
          ['${l.colPaid} (PHP)', moneyText(n(s['paid']))],
          [l.repPayments, wholeText(n(s['payments']))],
          if (n(s['unpriced']) > 0)
            [l.repUnpriced, wholeText(n(s['unpriced']))],
        ],
      ),
      ReportTable(
        l.repEmployees,
        [
          text(l.colEmployee, 26),
          text(l.colJobRole),
          text(l.colWorkerType, 20),
          whole(l.colDays),
          whole(l.colPieces),
          php(l.anWorkValue),
          php(l.colPaid),
        ],
        [
          for (final e in r.employees)
            [
              '${e['name']}',
              '${e['job_role'] ?? ''}',
              place(e['worker_type']),
              n(e['days']),
              n(e['pieces']),
              n(e['amount']),
              n(e['paid']),
            ],
        ],
      ),
      ReportTable(
        l.repOperations,
        [
          text(l.colStyle),
          text(l.colOperation, 26),
          whole(l.repEmployees),
          whole(l.colPieces),
          php(l.anWorkValue),
        ],
        [
          for (final o in r.operations)
            [
              '${o['style']}',
              '${o['operation']}',
              n(o['workers']),
              n(o['pieces']),
              n(o['unpriced']) > 0 && n(o['amount']) == 0
                  ? l.ratePending
                  : n(o['amount']),
            ],
        ],
      ),
      ReportTable(
        l.repPayments,
        [
          text(l.repPaidOn, 13),
          text(l.colEmployee, 26),
          php(l.colAmount),
          text(l.repMethod, 10),
          text(l.repRequestedOn, 13),
          text(l.repPaidBy),
          text(l.colNotes, 30),
        ],
        [
          for (final p in r.payments)
            [
              date(p['paid_at']),
              '${p['employee']}',
              n(p['amount']),
              p['method'] == 'gcash' ? l.paymentGcash : l.paymentCash,
              date(p['requested_at']),
              '${p['reviewer'] ?? ''}',
              joined([
                p['note'],
                if (p['adjusted_by'] != null)
                  l.repAdjusted(
                    '${p['adjusted_by']}',
                    moneyText(n(p['previous_amount'])),
                  ),
              ]),
            ],
        ],
      ),
      ReportTable(
        l.repLines,
        [
          text(l.colDate, 13),
          text(l.colEmployee, 26),
          text(l.colStyle),
          text(l.colOperation, 26),
          whole(l.colPieces),
          php(l.colRate),
          php(l.colAmount),
          text(l.colStatus, 14),
        ],
        [
          for (final x in r.lines)
            [
              '${x['date']}',
              '${x['employee']}',
              '${x['style']}',
              '${x['operation']}',
              n(x['pieces']),
              (x['rate'] as num?) ?? l.ratePending,
              (x['amount'] as num?) ?? '',
              status(x['status']),
            ],
        ],
      ),
      ReportTable(
        l.repDays,
        [
          text(l.colDate, 13),
          text(l.colEmployee, 26),
          text(l.repTimeIn, 11),
          text(l.repTimeOut, 11),
          text(l.colStatus, 14),
          text(l.colNotes, 44),
        ],
        [
          for (final d in r.days)
            [
              '${d['date']}',
              '${d['employee']}',
              clock(d['time_in']),
              clock(d['time_out']),
              status(d['status']),
              joined([
                if (d['auto_timed_out'] == true) l.autoTimeOutBadge,
                d['zero_reason'],
              ]),
            ],
        ],
      ),
    ],
  );
}
