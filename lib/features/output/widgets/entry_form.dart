import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalog_image/catalog_image_view.dart';
import '../data/output_models.dart';
import '../../../core/widgets/popups.dart';

/// What the Add / Edit output form returns.
sealed class EntryFormResult {
  const EntryFormResult();
}

class EntrySaved extends EntryFormResult {
  const EntrySaved(this.style, this.operation, this.pieces);
  final String style, operation;
  final int pieces;
}

class EntryDeleted extends EntryFormResult {
  const EntryDeleted();
}

/// Opens the Add output (or Edit output, when [entry] is given) form: ONE
/// pop-up whose content slides between the form and the two lists
/// (GPT's Record Input draft, 2026-12-22).
Future<EntryFormResult?> showEntryForm(
  BuildContext context, {
  required OutputCatalog catalog,
  OutputEntry? entry,
  String? lastStyle,
  String? title,
  String? note,
  bool allowDelete = true,
}) => showRedesignPopup<EntryFormResult>(
  context,
  child: EntryForm(
    catalog: catalog,
    entry: entry,
    style: lastStyle,
    title: title,
    note: note,
    allowDelete: allowDelete,
  ),
);

enum _View { form, style, operation }

/// The form itself: alone in a pop-up ([showEntryForm]) or as a view inside
/// one ([onSave], [onCancel]).
class EntryForm extends StatefulWidget {
  const EntryForm({
    super.key,
    required this.catalog,
    required this.entry,
    this.style,
    this.title,
    this.note,
    this.allowDelete = true,
    this.onSave,
    this.onCancel,
  });
  final OutputCatalog catalog;
  final OutputEntry? entry;
  final String? style;

  /// Replaces "Add output" / "Edit output" (Dina's review uses its own).
  final String? title;

  /// A short line under the title (e.g. "The employee will see this").
  final String? note;

  /// Dina deletes from the line's menu instead, so her form hides it.
  final bool allowDelete;

  /// Used as a view inside another pop-up: saves without closing it. True =
  /// saved (the pop-up moves on), false = keep the form to try again.
  final Future<bool> Function(EntrySaved)? onSave;

  /// Cancel and Back of that view.
  final VoidCallback? onCancel;

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm>
    with SingleTickerProviderStateMixin {
  late String? _style = widget.entry?.style ?? widget.style;
  late String? _operation = widget.entry?.operation;
  late final _pieces = TextEditingController(
    text: widget.entry == null ? '' : '${widget.entry!.pieces}',
  );
  final _piecesFocus = FocusNode();
  late final _motion = AnimationController(vsync: this, value: 1);
  var _view = _View.form;

  /// Where the content slides in from: +24 = right (a list), -24 = left.
  double _slideFrom = 0;

  /// A choice was tapped: the list is popping out.
  bool _choosing = false;
  bool _closed = false;
  bool _saving = false;

  @override
  void dispose() {
    _pieces.dispose();
    _piecesFocus.dispose();
    _motion.dispose();
    super.dispose();
  }

  int? get _piecesValue {
    final n = int.tryParse(_pieces.text.trim());
    return n != null && n > 0 ? n : null;
  }

  bool get _ready =>
      _style != null && _operation != null && _piecesValue != null;

  void _close(EntryFormResult result) {
    if (_closed) return; // a double tap saves once
    _closed = true;
    Navigator.pop(context, result);
  }

  void _show(_View view, double from) {
    if (_choosing) return;
    setState(() {
      _view = view;
      _slideFrom = from;
    });
    if (noMotion(context)) return;
    _motion.duration = const Duration(milliseconds: 185);
    _motion.forward(from: 0);
  }

  void _backToForm() => _show(_View.form, -24);

  Future<void> _choose(String value) async {
    if (_choosing) return;
    final view = _view;
    if (!noMotion(context)) {
      setState(() => _choosing = true);
      _motion.duration = kExitTime;
      await _motion.forward(from: 0);
      if (!mounted) return;
    }
    setState(() {
      _choosing = false;
      _slideFrom = 0;
      _view = _View.form;
      if (view == _View.style) {
        if (value != _style) _operation = null; // belongs to a style
        _style = value;
      } else {
        _operation = value;
      }
    });
    if (view == _View.operation) _piecesFocus.requestFocus();
  }

  Future<void> _save() async {
    if (!_ready || _saving) return;
    final result = EntrySaved(_style!, _operation!, _piecesValue!);
    final onSave = widget.onSave;
    if (onSave == null) return _close(result);
    setState(() => _saving = true);
    final saved = await onSave(result);
    if (mounted && !saved) setState(() => _saving = false);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final e = widget.entry!;
    final ok = await confirmAction(
      context,
      title: l10n.deleteEntryTitle,
      body: l10n.deleteEntryBody(e.operation, l10n.piecesCount(e.pieces)),
      confirmLabel: l10n.deleteEntry,
    );
    if (ok && mounted) _close(const EntryDeleted());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      // In a list, the phone's Back goes back to the form (the typed values
      // stay); on the form it closes the pop-up.
      canPop: _view == _View.form && widget.onCancel == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _saving) return;
        _view == _View.form ? widget.onCancel?.call() : _backToForm();
      },
      child: AnimatedBuilder(
        animation: _motion,
        builder: (_, child) {
          if (_choosing) {
            final v = Curves.easeIn.transform(_motion.value);
            return Opacity(
              opacity: 1 - v,
              child: Transform.scale(scale: 1 - .04 * v, child: child),
            );
          }
          final v = kPopCurve.transform(_motion.value).clamp(0.0, 1.0);
          return Opacity(
            opacity: .35 + .65 * v,
            child: Transform.translate(
              offset: Offset(_slideFrom * (1 - v), 0),
              child: child,
            ),
          );
        },
        child: IgnorePointer(
          ignoring: _choosing,
          child: switch (_view) {
            _View.form => _form(context),
            _View.style => _PickList(
              key: const ValueKey(_View.style),
              title: l10n.chooseStyle,
              options: widget.catalog.styleNames,
              imageOf: (style) => widget.catalog.styleImages[style],
              noOptionsText: l10n.pickerNoStyles,
              onChoose: _choose,
              onBack: _backToForm,
            ),
            _View.operation => _PickList(
              key: const ValueKey(_View.operation),
              title: l10n.chooseOperation,
              options: widget.catalog.operationsFor(_style),
              imageOf: (operation) => widget.catalog.images[_style]?[operation],
              noOptionsText: l10n.pickerNoOperations,
              onChoose: _choose,
              onBack: _backToForm,
            ),
          },
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final editing = widget.entry != null;
    // Style first, then the operation done (Ken: no boss).
    final style = _PickerField(
      label: l10n.styleLabel,
      value: _style,
      placeholder: l10n.chooseStyle,
      onTap: () => _show(_View.style, 24),
    );
    final operation = _PickerField(
      label: l10n.operationLabel,
      value: _operation,
      placeholder: _style == null
          ? l10n.chooseStyleFirst
          : l10n.chooseOperation,
      onTap: _style == null ? null : () => _show(_View.operation, 24),
    );
    final short = MediaQuery.sizeOf(context).height < 500;
    final pieces = Semantics(
      label: l10n.piecesLabel,
      child: TextField(
        key: const ValueKey('pieces-field'),
        controller: _pieces,
        focusNode: _piecesFocus,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        maxLength: 5,
        buildCounter: nearLimitCounter,
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          hintText: l10n.piecesHint,
          errorText: _pieces.text.isNotEmpty && _piecesValue == null
              ? l10n.piecesInvalid
              : null,
        ),
      ),
    );
    final delete = !editing || !widget.allowDelete
        ? null
        : TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            icon: const Icon(Icons.delete_outline, size: 20),
            label: Text(l10n.deleteEntry),
            onPressed: _delete,
          );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PopupHeader(
            widget.title ?? (editing ? l10n.editOutput : l10n.addOutput),
            locked: _saving,
          ),
          if (widget.note != null)
            Text(
              widget.note!,
              style: t.bodySmall?.copyWith(color: Brand.muted),
            ),
          // On a phone held sideways the two sit side by side, so the whole
          // form fits.
          if (short)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: style),
                const SizedBox(width: 10),
                Expanded(child: operation),
              ],
            )
          else ...[
            style,
            operation,
          ],
          FieldLabel(l10n.piecesLabel),
          if (short && delete != null)
            Row(
              children: [
                Expanded(child: pieces),
                delete,
              ],
            )
          else ...[
            pieces,
            if (delete != null)
              Align(alignment: Alignment.centerLeft, child: delete),
          ],
          const SizedBox(height: 16),
          PopupActions(
            cancelLabel: l10n.cancel,
            onCancel: widget.onCancel,
            label: l10n.saveOutput,
            busy: _saving,
            onPressed: _ready ? _save : null,
          ),
        ],
      ),
    );
  }
}

/// A box with the chosen value; tapping it slides in the search list.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.placeholder,
    required this.onTap,
  });
  final String label;
  final String? value;
  final String placeholder;

  /// Null = off (Operation before a style is chosen).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldLabel(label),
        Semantics(
          button: true,
          enabled: onTap != null,
          label: '$label: ${value ?? placeholder}',
          onTap: onTap,
          excludeSemantics: true,
          child: Material(
            color: Brand.background,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: const BorderSide(color: Brand.line),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          value ?? placeholder,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: value == null ? Brand.muted : Brand.ink,
                              ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: onTap == null ? Brand.border : Brand.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The numbered list inside the pop-up (no search box – Ken, 2026-12-23).
/// It scrolls, with a scroll bar, when there are more rows than fit. View at
/// the right opens the image; the rest of the row chooses it.
class _PickList extends StatefulWidget {
  const _PickList({
    super.key,
    required this.title,
    required this.options,
    required this.imageOf,
    required this.noOptionsText,
    required this.onChoose,
    required this.onBack,
  });
  final String title;
  final List<String> options;

  /// Where the image of an option is; null = none.
  final String? Function(String option) imageOf;
  final String noOptionsText;
  final ValueChanged<String> onChoose;
  final VoidCallback onBack;

  @override
  State<_PickList> createState() => _PickListState();
}

class _PickListState extends State<_PickList> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _choice(BuildContext context, int i) {
    final t = Theme.of(context).textTheme;
    final option = widget.options[i];
    return ListTile(
      title: Row(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 28),
            child: Text(
              '${i + 1}.',
              style: t.bodyLarge?.copyWith(
                color: Brand.muted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Expanded(
            child: Text(
              option,
              // Bold, the number before it not (Ken, 2026-12-26).
              style: t.bodyLarge?.copyWith(
                color: Brand.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          ViewImageButton(name: option, path: widget.imageOf(option)),
        ],
      ),
      minTileHeight: 48,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      shape: const Border(bottom: BorderSide(color: Brand.line)),
      onTap: () => widget.onChoose(option),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PopupHeader(widget.title),
            const SizedBox(height: 6),
            if (widget.options.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Text(
                  widget.noOptionsText,
                  style: t.bodyMedium?.copyWith(color: Brand.muted),
                ),
              )
            else
              ConstrainedBox(
                // What is left under the title and above the Back link.
                constraints: BoxConstraints(
                  maxHeight: (c.maxHeight - 136).clamp(120, 400),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: Scrollbar(
                    controller: _scroll,
                    thumbVisibility: true,
                    child: ListView.builder(
                      key: const ValueKey('pick-list'),
                      controller: _scroll,
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(right: 12),
                      itemCount: widget.options.length,
                      itemBuilder: _choice,
                    ),
                  ),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.chevron_left, size: 20),
                label: Text(l10n.backToOutput),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
