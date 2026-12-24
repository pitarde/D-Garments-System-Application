import 'package:material_ui/material_ui.dart';

/// Dina's Garments brand palette (GPT's "Unified brand palette · Draft 01",
/// matching the logo): navy anchors, teal for actions, gold as a small accent.
abstract final class Brand {
  static const navy = Color(0xFF123B5D);
  static const teal = Color(0xFF168C88);

  /// Teal for small text and links (readable on the light page).
  static const tealText = Color(0xFF10736F);

  /// Darker teal of the redesigned Record Input: selected tab, Edit, links.
  static const tealInk = Color(0xFF106961);

  /// The day card while the day is open, and behind every Total (Ken,
  /// 2026-12-24).
  static const softBlue = Color(0xFFE8F0FA);
  static const softBlueLine = Color(0xFFCBDCED);

  /// A chosen option (payment method, language).
  static const softTeal = Color(0xFFE5F4F0);

  /// The paid days inside a payment (History; Ken, 2026-12-24).
  static const mint = Color(0xFFD5F5E6);
  static const mintLine = Color(0xFFA9E2C8);
  static const gold = Color(0xFFD99A32);
  static const cream = Color(0xFFFFF8EA);
  static const background = Color(0xFFF5F7FA);
  static const ink = Color(0xFF172B3A);
  static const muted = Color(0xFF526575);
  static const line = Color(0xFFD8E1E8);
  static const success = Color(0xFF287A4B);
  static const warning = Color(0xFFA85B00);
  static const error = Color(0xFFB42318);

  /// Soft grey for text-field and outlined-button borders (Ken, 2026-12-17:
  /// the darker default looked almost black on the Google button).
  static const border = Color(0xFFB4BBC4);
}

/// Colors for status badges (Pending / Approved / Declined ...). The app is
/// always in light mode (Ken's decision, 2026-12-17).
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.pendingBg,
    required this.pendingFg,
    required this.okBg,
    required this.okFg,
    required this.errorBg,
    required this.errorFg,
    required this.infoBg,
    required this.infoFg,
  });

  final Color pendingBg,
      pendingFg,
      okBg,
      okFg,
      errorBg,
      errorFg,
      infoBg,
      infoFg;

  static const light = StatusColors(
    pendingBg: Color(0xFFFFF1D7),
    pendingFg: Color(0xFF8A4C00),
    okBg: Color(0xFFE5F4E9),
    okFg: Color(0xFF23683F),
    errorBg: Color(0xFFFCE9E7),
    errorFg: Color(0xFFA4271D),
    infoBg: Color(0xFFE9F1F8),
    infoFg: Color(0xFF245779),
  );
  @override
  StatusColors copyWith() => this;

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) =>
      other is StatusColors && t >= 0.5 ? other : this;
}

/// App-wide look: large, simple controls for non-technical users
/// (48 dp+ touch targets, one filled main button per screen).
abstract final class AppTheme {
  static ThemeData light() => _build(
    ColorScheme.fromSeed(
      seedColor: Brand.navy,
      primary: Brand.navy,
      secondary: Brand.teal,
      tertiary: Brand.gold,
      error: Brand.error,
      surface: Colors.white,
    ),
    StatusColors.light,
    Brand.background,
  );

  static ThemeData _build(
    ColorScheme scheme,
    StatusColors status,
    Color background,
  ) {
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      extensions: [status],
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.primary,
        centerTitle: false,
        elevation: 0,
        // Solid white, also while the page scrolls under it: no tint and no
        // shadow (Ken, 2026-12-23).
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Brand.border),
        ),
        filled: true,
        fillColor: scheme.surface,
      ),
      // One look for every main action (HCI consistency): navy, rounded
      // pill, 56 dp, bold – the Log in button.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
    );
  }
}

extension StatusColorsX on BuildContext {
  StatusColors get statusColors => Theme.of(this).extension<StatusColors>()!;
}
