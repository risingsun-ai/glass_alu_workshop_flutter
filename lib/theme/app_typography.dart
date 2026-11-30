import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:google_fonts/google_fonts.dart';

/// ---------------------------------------------------------------------------
/// AppTypography — every text style used by the workbench.
///
/// Families (from the source's Google Fonts link):
///   • Geist          → headline + body  (`font-headline` / `font-body`)
///   • JetBrains Mono → mono             (`font-mono`)
///
/// Roles are named `<family><size>[<weight>][<tracking>]` matching the exact
/// (family / px / weight / tracking) combinations extracted from
/// `CadCanvasViewport_mine_refactored.html`. Widgets must reference roles —
/// never construct or pass raw font sizes.
/// ---------------------------------------------------------------------------
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography();

  // ── Family builders ───────────────────────────────────────────────────────
  static TextStyle _mono(
    double size, {
    FontWeight weight = FontWeight.w400,
    double? height,
    double tracking = 0,
  }) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: tracking,
      );

  static TextStyle _sans(
    double size, {
    FontWeight weight = FontWeight.w400,
    double? height,
    double tracking = 0,
  }) =>
      GoogleFonts.geist(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: tracking,
      );

  // Tracking helpers — Tailwind em-based values resolved per size.
  static double _tight(double size) => size * -0.025;
  static double _wider(double size) => size * 0.05;
  static double _widest(double size) => size * 0.1;

  // ══════════════════════════════════════════════════════════════════════════
  // MONO — JetBrains Mono
  // ══════════════════════════════════════════════════════════════════════════
  TextStyle get mono8 => _mono(8);
  TextStyle get mono8Bold => _mono(8, weight: FontWeight.w700);
  TextStyle get mono9 => _mono(9);
  TextStyle get mono9Bold => _mono(9, weight: FontWeight.w700);
  TextStyle get mono10 => _mono(10);
  TextStyle get mono10Medium => _mono(10, weight: FontWeight.w500);
  TextStyle get mono10Bold => _mono(10, weight: FontWeight.w700);
  TextStyle get mono10BoldWider =>
      _mono(10, weight: FontWeight.w700, tracking: _wider(10));
  TextStyle get mono10BoldWidest =>
      _mono(10, weight: FontWeight.w700, tracking: _widest(10));
  TextStyle get mono11 => _mono(11);
  TextStyle get mono11Bold => _mono(11, weight: FontWeight.w700);
  TextStyle get mono12 => _mono(12);
  TextStyle get mono12Medium => _mono(12, weight: FontWeight.w500);
  TextStyle get mono12Semi => _mono(12, weight: FontWeight.w600);
  TextStyle get mono12Bold => _mono(12, weight: FontWeight.w700);
  TextStyle get mono16BoldTight =>
      _mono(16, weight: FontWeight.w700, tracking: _tight(16));

  // ══════════════════════════════════════════════════════════════════════════
  // BODY / HEADLINE — Geist
  // ══════════════════════════════════════════════════════════════════════════
  TextStyle get sans9 => _sans(9);
  TextStyle get sans9Tight => _sans(9, tracking: _tight(9));
  TextStyle get sans9Medium => _sans(9, weight: FontWeight.w500);
  TextStyle get sans9Bold => _sans(9, weight: FontWeight.w700);
  TextStyle get sans10 => _sans(10);
  TextStyle get sans10Medium => _sans(10, weight: FontWeight.w500);
  TextStyle get sans10Semi => _sans(10, weight: FontWeight.w600);
  TextStyle get sans10Bold => _sans(10, weight: FontWeight.w700);
  TextStyle get sans10SemiWider =>
      _sans(10, weight: FontWeight.w600, tracking: _wider(10));
  TextStyle get sans11 => _sans(11);
  TextStyle get sans11Bold => _sans(11, weight: FontWeight.w700);
  TextStyle get sans12 => _sans(12, height: 16 / 12); // Tailwind text-xs
  TextStyle get sans12Semi =>
      _sans(12, weight: FontWeight.w600, height: 16 / 12);
  TextStyle get sans12Bold =>
      _sans(12, weight: FontWeight.w700, height: 16 / 12);
  TextStyle get sans13 => _sans(13);
  TextStyle get sans14 => _sans(14, height: 20 / 14); // Tailwind text-sm
  TextStyle get sans14Bold =>
      _sans(14, weight: FontWeight.w700, height: 20 / 14);
  TextStyle get headline12Wider =>
      _sans(12, weight: FontWeight.w700, tracking: _wider(12));
  TextStyle get headline14Tight =>
      _sans(14, weight: FontWeight.w700, tracking: _tight(14));
  TextStyle get sans15 => _sans(15);
  TextStyle get sans16 => _sans(16, height: 24 / 16); // Tailwind text-base
  TextStyle get sans17 => _sans(17);
  TextStyle get sans18 => _sans(18);
  TextStyle get sans19 => _sans(19);
  TextStyle get sans20 => _sans(20);
  TextStyle get sans28 => _sans(28);

  /// The default body style for the app (mirrors `body.font-body`).
  TextStyle get bodyDefault => sans12;

  @override
  AppTypography copyWith() => const AppTypography();

  @override
  AppTypography lerp(AppTypography? other, double t) => const AppTypography();
}

/// Shorthand for `Theme.of(context).extension<AppTypography>()!`.
extension AppTypographyX on BuildContext {
  AppTypography get type => Theme.of(this).extension<AppTypography>()!;
}

/// Obsidian Neon Color Tokens for Typography contrast
class ObsidianNeonColors {
  ObsidianNeonColors._();

  static const Color textPrimary =
      Color(0xFFF3F4F6); // Crisp high-contrast white
  static const Color textSecondary = Color(0xFF9CA3AF); // Muted neutral grey
  static const Color textTertiary = Color(0xFF6B7280); // Darker metadata grey
  static const Color neonCyan = Color(0xFF00F0FF); // Primary interactive neon
  static const Color neonViolet = Color(0xFFA855F7); // Secondary accent violet
  static const Color neonGreen = Color(0xFF10B981); // Status OK / Optimal
  static const Color neonAmber = Color(0xFFF59E0B); // Warning / In-progress
  static const Color neonRed = Color(0xFFEF4444); // Critical rush / Alert
}

/// Obsidian Neon Typography Definitions
/// Built for high-density Flutter Desktop interfaces (CNC, Glass Workshop & Telemetry)
class ObsidianNeonTextStyles {
  ObsidianNeonTextStyles._();

  // Primary UI Font: Geist
  static TextStyle _baseGeist({
    required double fontSize,
    required double height,
    required FontWeight fontWeight,
    double letterSpacing = 0.0,
    Color color = ObsidianNeonColors.textPrimary,
  }) {
    return GoogleFonts.geist(
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  // Telemetry & Code Font: Geist Mono (with Tabular Figures)
  static TextStyle _baseMono({
    required double fontSize,
    required double height,
    required FontWeight fontWeight,
    double letterSpacing = 0.0,
    Color color = ObsidianNeonColors.textPrimary,
  }) {
    return GoogleFonts.geistMono(
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: const [
        FontFeature.tabularFigures(),
        FontFeature.slashedZero(),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // DISPLAY TOKENS (Hero KPIs, Top-level Totals, Big Alert Metrics)
  // ---------------------------------------------------------------------------

  /// Display Large: 36px / Line Height 44px (1.22) / Bold / Tracking -0.025em
  static TextStyle get displayLarge => _baseGeist(
        fontSize: 36.0,
        height: 44.0 / 36.0,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.9, // -0.025em
      );

  /// Display Medium: 30px / Line Height 36px (1.2) / Bold / Tracking -0.02em
  /// e.g. Primary KPI figures: "184.2 m²", "$539.78"
  static TextStyle get displayMedium => _baseGeist(
        fontSize: 30.0,
        height: 36.0 / 30.0,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6, // -0.02em
      );

  /// Display Small: 24px / Line Height 30px (1.25) / SemiBold / Tracking -0.015em
  static TextStyle get displaySmall => _baseGeist(
        fontSize: 24.0,
        height: 30.0 / 24.0,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.36, // -0.015em
      );

  // ---------------------------------------------------------------------------
  // HEADING TOKENS (Module titles, Card headers, Modal headlines)
  // ---------------------------------------------------------------------------

  /// Heading Large: 20px / Line Height 26px (1.3) / SemiBold / Tracking -0.01em
  /// Screen headers & module navigation titles
  static TextStyle get headingLarge => _baseGeist(
        fontSize: 20.0,
        height: 26.0 / 20.0,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2, // -0.01em
      );

  /// Heading Medium: 16px / Line Height 22px (1.375) / SemiBold / Tracking -0.005em
  /// Section headers, card titles, modal titles
  static TextStyle get headingMedium => _baseGeist(
        fontSize: 16.0,
        height: 22.0 / 16.0,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.08, // -0.005em
      );

  /// Heading Small: 14px / Line Height 20px (1.43) / SemiBold / Tracking 0.0em
  /// Sub-panel titles, grouped control headers, rack bay labels
  static TextStyle get headingSmall => _baseGeist(
        fontSize: 14.0,
        height: 20.0 / 14.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.0,
      );

  // ---------------------------------------------------------------------------
  // BODY TOKENS (Copy, Table cells, descriptions, form input text)
  // ---------------------------------------------------------------------------

  /// Body Large: 15px / Line Height 22px (1.47) / Regular
  static TextStyle get bodyLarge => _baseGeist(
        fontSize: 15.0,
        height: 22.0 / 15.0,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.0,
      );

  /// Body Medium: 13px / Line Height 18px (1.38) / Regular
  /// Standard UI copy, table row values, manifest item descriptions
  static TextStyle get bodyMedium => _baseGeist(
        fontSize: 13.0,
        height: 18.0 / 13.0,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.0,
      );

  /// Body Small: 11px / Line Height 15px (1.36) / Regular / Tracking +0.01em
  /// Secondary explanations, helper text, timestamps
  static TextStyle get bodySmall => _baseGeist(
        fontSize: 11.0,
        height: 15.0 / 11.0,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.11, // +0.01em
        color: ObsidianNeonColors.textSecondary,
      );

  // ---------------------------------------------------------------------------
  // LABEL TOKENS (Buttons, form field tags, metadata badges, caps indicators)
  // ---------------------------------------------------------------------------

  /// Label Large: 12px / Line Height 16px (1.33) / SemiBold / Tracking +0.02em
  /// Form field labels, standard action button text, filter tabs
  static TextStyle get labelLarge => _baseGeist(
        fontSize: 12.0,
        height: 16.0 / 12.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.24, // +0.02em
      );

  /// Label Medium: 10px / Line Height 14px (1.4) / Medium / Tracking +0.04em
  /// Compact input captions, grid axis markers, telemetry units
  static TextStyle get labelMedium => _baseGeist(
        fontSize: 10.0,
        height: 14.0 / 10.0,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4, // +0.04em
        color: ObsidianNeonColors.textSecondary,
      );

  /// Label Small: 9px / Line Height 12px (1.33) / Bold / Tracking +0.08em
  /// All-caps status pills, micro tags ('RUNNING', 'CRITICAL RUSH', 'SAFE LOAD')
  static TextStyle get labelSmall => _baseMono(
        fontSize: 9.0,
        height: 12.0 / 9.0,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.72, // +0.08em
      );

  // ---------------------------------------------------------------------------
  // SPECIALIZED INDUSTRIAL / TELEMETRY MONOSPACE TOKENS
  // ---------------------------------------------------------------------------

  /// Telemetry Standard: 12px / Line Height 16px / SemiBold / Tabular
  /// Used for dimensions ("3210 × 2250 mm"), pressure ("3,820 Bar"), spindle RPM
  static TextStyle get telemetry => _baseMono(
        fontSize: 12.0,
        height: 16.0 / 12.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.0,
        color: ObsidianNeonColors.neonCyan,
      );

  /// Telemetry Large: 18px / Line Height 24px / Bold / Tabular
  /// Large machine gauges, feed speed, active cycle countdowns
  static TextStyle get telemetryLarge => _baseMono(
        fontSize: 18.0,
        height: 24.0 / 18.0,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: ObsidianNeonColors.neonCyan,
      );

  /// Telemetry Micro: 10px / Line Height 13px / Medium / Tabular
  /// Table coordinates, G-code step execution markers, kerf tolerances
  static TextStyle get telemetryMicro => _baseMono(
        fontSize: 10.0,
        height: 13.0 / 10.0,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.0,
        color: ObsidianNeonColors.textSecondary,
      );
}

/// Maps tokens directly into Flutter's standard [TextTheme]
TextTheme createObsidianNeonTextTheme() {
  return TextTheme(
    displayLarge: ObsidianNeonTextStyles.displayLarge,
    displayMedium: ObsidianNeonTextStyles.displayMedium,
    displaySmall: ObsidianNeonTextStyles.displaySmall,
    headlineLarge: ObsidianNeonTextStyles.headingLarge,
    headlineMedium: ObsidianNeonTextStyles.headingMedium,
    headlineSmall: ObsidianNeonTextStyles.headingSmall,
    titleLarge: ObsidianNeonTextStyles.headingLarge,
    titleMedium: ObsidianNeonTextStyles.headingMedium,
    titleSmall: ObsidianNeonTextStyles.headingSmall,
    bodyLarge: ObsidianNeonTextStyles.bodyLarge,
    bodyMedium: ObsidianNeonTextStyles.bodyMedium,
    bodySmall: ObsidianNeonTextStyles.bodySmall,
    labelLarge: ObsidianNeonTextStyles.labelLarge,
    labelMedium: ObsidianNeonTextStyles.labelMedium,
    labelSmall: ObsidianNeonTextStyles.labelSmall,
  ).apply(
    // fontFamily: bodyDefault.fontFamily,
    bodyColor: AppPalette.onSurface,
    displayColor: AppPalette.onSurface,
  );
}

/// ThemeExtension allowing direct typed access via `Theme.of(context).extension<ObsidianNeonTypography>()`
class ObsidianNeonTypography extends ThemeExtension<ObsidianNeonTypography> {
  final TextStyle telemetry;
  final TextStyle telemetryLarge;
  final TextStyle telemetryMicro;

  const ObsidianNeonTypography({
    required this.telemetry,
    required this.telemetryLarge,
    required this.telemetryMicro,
  });

  factory ObsidianNeonTypography.standard() {
    return ObsidianNeonTypography(
      telemetry: ObsidianNeonTextStyles.telemetry,
      telemetryLarge: ObsidianNeonTextStyles.telemetryLarge,
      telemetryMicro: ObsidianNeonTextStyles.telemetryMicro,
    );
  }

  @override
  ThemeExtension<ObsidianNeonTypography> copyWith({
    TextStyle? telemetry,
    TextStyle? telemetryLarge,
    TextStyle? telemetryMicro,
  }) {
    return ObsidianNeonTypography(
      telemetry: telemetry ?? this.telemetry,
      telemetryLarge: telemetryLarge ?? this.telemetryLarge,
      telemetryMicro: telemetryMicro ?? this.telemetryMicro,
    );
  }

  @override
  ThemeExtension<ObsidianNeonTypography> lerp(
    covariant ThemeExtension<ObsidianNeonTypography>? other,
    double t,
  ) {
    if (other is! ObsidianNeonTypography) return this;
    return ObsidianNeonTypography(
      telemetry: TextStyle.lerp(telemetry, other.telemetry, t)!,
      telemetryLarge: TextStyle.lerp(telemetryLarge, other.telemetryLarge, t)!,
      telemetryMicro: TextStyle.lerp(telemetryMicro, other.telemetryMicro, t)!,
    );
  }
}
