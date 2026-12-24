import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/popups.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../output/widgets/day_widgets.dart' show KeepOffset;
import '../../output/widgets/output_widgets.dart';
import '../data/insights_models.dart';
import '../data/report_files.dart';
import 'insight_widgets.dart';

/// Never a peso amount for work without a price.
String _money(AppLocalizations l10n, double amount, int unpriced) =>
    unpriced > 0 && amount == 0 ? l10n.ratePending : formatPeso(amount);

/// One style of the catalog on Analytics; tapping it opens its operations.
class StyleCard extends StatelessWidget {
  const StyleCard({
    super.key,
    required this.style,
    required this.operations,
    required this.range,
  });
  final StyleInsight style;

  /// Its operations with output, the most pieces first.
  final List<OperationInsight> operations;
  final DayRange range;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final name = t.titleMedium?.copyWith(
      color: Brand.navy,
      fontWeight: FontWeight.w800,
    );
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Brand.line),
      ),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: () => showRedesignPopup<void>(
            context,
            dismissible: true,
            fadeOnly: true,
            list: true,
            child: _StylePopup(card: this),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 10, 13),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(style.name, style: name)),
                          const SizedBox(width: 8),
                          Text(
                            _money(l10n, style.amount, style.unpriced),
                            style: name,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        style.pieces == 0
                            ? l10n.anStyleNoOutput
                            : '${l10n.piecesCount(style.pieces)} · '
                                  '${l10n.anOperationCount(operations.length)}',
                        style: t.bodyMedium?.copyWith(color: Brand.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right, color: Brand.navy),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A style's totals and operations. "Operations without output" slides in
/// inside the same pop-up; "Go back" (or the phone's Back, like every pop-up
/// with a second view) slides back to the same place. The X closes it.
class _StylePopup extends StatefulWidget {
  const _StylePopup({required this.card});
  final StyleCard card;

  @override
  State<_StylePopup> createState() => _StylePopupState();
}

class _StylePopupState extends State<_StylePopup> {
  bool _idle = false;
  bool _returned = false;
  double _offset = 0;

  void _back() => setState(() {
    _idle = false;
    _returned = true;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = widget.card.style;
    final muted = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Brand.muted);
    final period = rangeText(context, widget.card.range);
    return PopScope(
      canPop: !_idle,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: RiseIn(
          key: ValueKey(_idle),
          play: _idle || _returned,
          distance: 0,
          slide: _idle ? 17 : -17,
          from: .4,
          duration: const Duration(milliseconds: 185),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PopupHeader(_idle ? l10n.anIdle : style.name),
              const SizedBox(height: 4),
              Text(_idle ? '${style.name} · $period' : period, style: muted),
              const SizedBox(height: 10),
              Flexible(
                child: _idle
                    ? SingleChildScrollView(child: _idleList())
                    : KeepOffset(
                        initial: _offset,
                        onChanged: (o) => _offset = o,
                        child: _summary(context),
                      ),
              ),
              if (_idle)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: TextButton.icon(
                      autofocus: true,
                      onPressed: _back,
                      icon: const Icon(Icons.chevron_left, size: 20),
                      label: Text(l10n.goBack),
                    ),
                  ),
                )
              else if (style.idle.isNotEmpty) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  autofocus: _returned,
                  onPressed: () => setState(() => _idle = true),
                  child: Text(l10n.anIdle, textAlign: TextAlign.center),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _idleList() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final o in widget.card.style.idle)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 9),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Brand.line)),
          ),
          child: Text(o),
        ),
    ],
  );

  Widget _summary(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final small = t.bodySmall?.copyWith(color: Brand.muted);
    final style = widget.card.style;
    final operations = widget.card.operations;
    final top = operations.fold(1, (m, o) => math.max(m, o.pieces));
    Widget total(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: small),
          Text(
            value,
            style: t.titleSmall?.copyWith(
              color: Brand.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Brand.softBlue,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              total(l10n.colPieces, wholeText(style.pieces)),
              const SizedBox(width: 6),
              total(
                l10n.anWorkValue,
                _money(l10n, style.amount, style.unpriced),
              ),
              const SizedBox(width: 6),
              total(l10n.repEmployees, wholeText(style.workers)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SectionHeading(l10n.repOperations),
        const SizedBox(height: 4),
        if (operations.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(l10n.anNoOperations, style: small),
          ),
        for (final (i, o) in operations.indexed) ...[
          if (i > 0) const Divider(height: 1, color: Brand.line),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        o.operation,
                        style: t.titleSmall?.copyWith(
                          color: Brand.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (o.behind)
                      StatusBadge(l10n.anBehind, kind: BadgeKind.pending),
                  ],
                ),
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: o.pieces / top,
                      minHeight: 5,
                      color: Brand.teal,
                      backgroundColor: const Color(0xFFEDF2F5),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${l10n.piecesCount(o.pieces)} · '
                  '${_money(l10n, o.amount, o.unpriced)} · '
                  '${l10n.anWorkersCount(o.workers)}',
                  style: small,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
