import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_bar.dart';
import '../../core/widgets/popups.dart';
import '../../core/widgets/screen_frame.dart';
import '../../l10n/generated/app_localizations.dart';
import '../output/widgets/output_widgets.dart' show SectionHeading;
import 'legal_text.dart';

/// Terms and Privacy (Ken, 2026-12-24): what data the app keeps and what for.
/// Open to everyone, also before signing in; it shows nobody's data.
Future<void> showLegal(BuildContext context) =>
    openFullPage<void>(context, const LegalPage());

class LegalPage extends StatefulWidget {
  const LegalPage({super.key});

  @override
  State<LegalPage> createState() => _LegalPageState();
}

class _LegalPageState extends State<LegalPage> {
  bool _terms = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final sections = _terms
        ? termsSections(locale.languageCode)
        : privacySections(locale.languageCode);
    return ScreenFrame(
      redesigned: true,
      appBar: const CloseBar(),
      title: l10n.legalTitle,
      subtitle: l10n.legalUpdated(
        DateFormat.yMMMd(locale.toLanguageTag()).format(legalUpdated),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChoiceSwitch<bool>(
            options: [(false, l10n.legalPrivacy), (true, l10n.legalTerms)],
            value: _terms,
            onChanged: (v) => setState(() => _terms = v),
          ),
          for (final s in sections) ...[
            const SizedBox(height: 12),
            _SectionCard(s),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard(this.section);
  final LegalSection section;

  @override
  Widget build(BuildContext context) {
    final body = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Brand.ink, height: 1.45);
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Brand.line),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(section.title),
          for (final p in section.points)
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 7, right: 9),
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: Brand.teal,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: Text(p, style: body)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "By … you agree to the Terms and Privacy" with a link that opens them.
/// Without [text] only the link.
class LegalNotice extends StatelessWidget {
  const LegalNotice({super.key, this.text});
  final String? text;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (text != null)
        Text(
          text!,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Brand.muted),
        ),
      TextButton(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          foregroundColor: Brand.tealText,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        onPressed: () => showLegal(context),
        child: Text(AppLocalizations.of(context).legalTitle),
      ),
    ],
  );
}
