import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/connection/connection.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand_bar.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/popups.dart';
import '../../../core/widgets/screen_frame.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/auth_controller.dart';
import '../../auth/data/models.dart';
import '../../output/widgets/output_widgets.dart';
import '../data/insights_models.dart';
import '../data/insights_repository.dart';
import '../data/report_files.dart';
import '../data/report_tables.dart';
import '../widgets/insight_widgets.dart';

/// Module 6 – Reports: any period as PDF or Excel through the phone's share
/// window, and the automatic 3-weekly archives. Read only.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key, required this.period});

  /// The period Analytics shows; changing it here stays here.
  final PeriodChoice period;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  late PeriodChoice _period = widget.period;

  /// The file being made ("main-pdf", an archive's id + "-xlsx"…).
  String? _busy;

  Future<void> _share(
    String key,
    Future<ReportData> Function() load, {
    required bool pdf,
    bool archive = false,
  }) async {
    if (_busy != null) return;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final person = ref.read(signedInUserIdProvider);
    setState(() => _busy = '$key-${pdf ? 'pdf' : 'xlsx'}');
    try {
      final r = await load();
      // M4-09: never hand over a file after the account changed.
      if (!mounted || ref.read(signedInUserIdProvider) != person) return;
      await ref.read(reportSharerProvider)(
        reportFile(l10n, locale, r, archive: archive),
        reportFileName(r, archive: archive),
        pdf: pdf,
      );
    } catch (e) {
      if (!mounted) return;
      ref
          .read(toastProvider.notifier)
          .show((l) => e is AppException ? errorText(l, e.error) : l.repFailed);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final small = t.bodySmall?.copyWith(color: Brand.muted);
    final person = ref.watch(signedInUserIdProvider);
    // M4-09: this page never stays open for the next account.
    ref.listen(signedInUserIdProvider, (_, _) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    });
    final data = reportProvider((userId: person, range: _period.range));
    final archives = archivesProvider(person);
    final report = ref.watch(data);
    Future<ReportData> current() => ref.read(data.future);
    final file = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    );

    Widget archiveLine(ArchiveInfo x) {
      Widget button(bool pdf) {
        final from = file.format(x.from), to = file.format(x.to);
        final busy = _busy == '${x.id}-${pdf ? 'pdf' : 'xlsx'}';
        return Expanded(
          child: Semantics(
            label: pdf
                ? l10n.repSharePdfOf(from, to)
                : l10n.repShareExcelOf(from, to),
            button: true,
            excludeSemantics: true,
            onTap: _busy != null ? null : () => _archive(x, pdf),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: _busy != null ? null : () => _archive(x, pdf),
              child: Text(
                busy
                    ? '…'
                    : pdf
                    ? 'PDF'
                    : 'Excel',
              ),
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${file.format(x.from)} – ${file.format(x.to)}',
            style: t.titleSmall?.copyWith(
              color: Brand.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '${l10n.piecesCount(x.pieces)} · ${formatPeso(x.amount)}',
            style: small,
          ),
          const SizedBox(height: 8),
          Row(
            children: [button(true), const SizedBox(width: 8), button(false)],
          ),
        ],
      );
    }

    return Theme(
      data: redesignTheme(Theme.of(context), buttonHeight: 52),
      child: ScreenFrame(
        redesigned: true,
        appBar: const BrandBar(back: true),
        title: l10n.navReports,
        subtitle: l10n.reportsSubtitle,
        // Side by side: they float over the page, and stacked ones would show
        // it in between.
        primary: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    disabledBackgroundColor: Colors.white,
                  ),
                  onPressed: _busy != null
                      ? null
                      : () => _share('main', current, pdf: false),
                  child: Text(
                    _busy == 'main-xlsx' ? l10n.repMaking : l10n.repShareExcel,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MainButton(
                  label: l10n.repShareIt,
                  busy: _busy == 'main-pdf',
                  onPressed: () => _share('main', current, pdf: true),
                ),
              ),
            ],
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PeriodPicker(
              value: _period,
              onChanged: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: 12),
            LoadedPart(
              value: report,
              skeleton: const Skeleton(
                heights: [70, 70],
                columns: 2,
                radius: 15,
                gap: 10,
                atOnce: true,
              ),
              onRetry: () => ref.invalidate(data),
              builder: (r) {
                num n(String k) => (r.summary[k] as num?) ?? 0;
                return MetricGrid([
                  (
                    label: l10n.repEmployees,
                    value: wholeText(n('workers')),
                    note: null,
                  ),
                  (
                    label: l10n.colPieces,
                    value: wholeText(n('pieces')),
                    note: null,
                  ),
                  (
                    label: l10n.anWorkValue,
                    value: formatPeso(n('amount').toDouble()),
                    note: null,
                  ),
                  (
                    label: l10n.colPaid,
                    value: formatPeso(n('paid').toDouble()),
                    note: null,
                  ),
                ]);
              },
            ),
            const SizedBox(height: 8),
            Text(l10n.repContents, style: small),
            const SizedBox(height: 20),
            SectionHeading(l10n.repArchives),
            const SizedBox(height: 4),
            Text(l10n.repArchivesHelp, style: small),
            const SizedBox(height: 8),
            LoadedPart(
              value: ref.watch(archives),
              skeleton: const Skeleton(heights: [84], radius: 12, atOnce: true),
              onRetry: () => ref.invalidate(archives),
              builder: (list) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (list.nextFrom == null)
                    InfoNote(l10n.repNoArchives)
                  else
                    InfoNote(
                      l10n.repNextDates(
                        formatDay(context, list.nextFrom!),
                        formatDay(context, list.nextTo!),
                        formatDay(context, list.nextOn!),
                      ),
                      title: l10n.repNextTitle,
                    ),
                  if (list.archives.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    LineList(
                      children: [for (final x in list.archives) archiveLine(x)],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _archive(ArchiveInfo x, bool pdf) => _share(
    x.id,
    () => ref.read(insightsRepositoryProvider).archive(x.id),
    pdf: pdf,
    archive: true,
  );
}
