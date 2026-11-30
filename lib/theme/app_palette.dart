import 'package:flutter/material.dart';

/// ---------------------------------------------------------------------------
/// AppPalette — the single source of truth for EVERY color in the workbench.
///
/// Extracted 1:1 from the Tailwind config and the inline styles of
/// `CadCanvasViewport_mine_refactored.html`. No widget may contain a raw
/// color literal; everything resolves through `context.palette`.
/// ---------------------------------------------------------------------------
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette();

  // ── Tailwind theme colors (exact values from tailwind.config) ─────────────
  static const Color background = Color(0xFF0A0A0C);
  static const Color surface = Color(0xFF131315);
  static const Color surfaceDim = Color(0xFF131315);
  static const Color surfaceBright = Color(0xFF2E2E32);
  static const Color surfaceContainerLowest = Color(0xFF0B0B0E);
  static const Color surfaceContainerLow = Color(0xFF121215);
  static const Color surfaceContainer = Color(0xFF18181B);
  static const Color surfaceContainerHigh = Color(0xFF2A2A2C);
  static const Color surfaceContainerHighest = Color(0xFF353437);
  static const Color onSurface = Color(0xFFE5E1E4);
  static const Color onSurfaceVariant = Color(0xFFB9CACB);
  static const Color outline = Color(0xFF849495);
  static const Color outlineVariant = Color(0xFF3B494B);
  static const Color primary = Color(0xFFDBFCFF);
  static const Color primaryContainer = Color(0xFF00F0FF);
  static const Color primaryFixedDim = Color(0xFF00DBE9);
  static const Color surfaceTint = Color(0xFF00DBE9);
  static const Color statusAvailable = Color(0xFF39FF14);
  // static const Color statusWarning = Color(0xFFFFAC1C);
  static const Color statusOccupied = Color(0xFFFF3131);
  static const Color neonAmber = Color(0xFFFFB800);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color onErrorContainer = Color(0xFFFFDAD6);
  static const Color error = Color(0xFFFF3131);
  // 
  // --- Glassmorphism Fills & Strokes ---
  // static const Color glassFill = Color(0x14FFFFFF); // ~8% White alpha fill
  static const Color glassFillElevated = Color(0x22FFFFFF); // ~13% White alpha
  static const Color glassFillSubtle = Color(0x0AFFFFFF); // ~4% White alpha
  // static const Color glassStroke = Color(0x1FFFFFFF); // 12% White 1px perimeter
  static const Color glassStrokeLuminescent = Color(0x4000F0FF); // 25% Cyan accent

  /// `rgba(0, 240, 255, 0.16)` — every hairline border in the app.
  static const Color glassStroke = Color(0x2900F0FF);

  /// `rgba(14, 14, 18, 0.75)` — translucent glass fill.
  static const Color glassFill = Color(0xBF0E0E12);

  /// `#002a2d` — text/icon color on top of cyan fills.
  static const Color onCyan = Color(0xFF002A2D);

  ///
  // --- Industrial Operational Status Colors ---
  static const Color statusOptimal = Color(0xFF10B981); // Emerald Green (Optimal / Passed)
  static const Color statusWarning = Color(0xFFF59E0B); // Amber (Tempering / Heat Soak)
  static const Color statusCritical = Color(0xFFEF4444); // Neon Red (E-Stop / Rush Batch)
  static const Color statusInfo = Color(0xFF06B6D4); // Cyan (Syncing / Cutting)

  // ── Raw surfaces used inline in the source (dark glassmorphic ladder) ─────
  static const Color chromeHeader = Color(0xFF0B0B0E); // header /95, tape tags
  static const Color chromeSubheader = Color(0xFF0F0F13); // sub-header /90
  static const Color chromePanel = Color(0xFF0E0E13); // toolbar, pills, HUD
  static const Color chromePanelDeep = Color(0xFF0C0C10); // bed, right panel
  static const Color chromeInset = Color(0xFF101015); // logo box, G54 chip
  static const Color chromeCard = Color(0xFF121216); // KPI / stage cards
  static const Color chromeHeaderDeep = Color(0xFF0A0A0D); // inspector header
  static const Color chromeFooter = Color(0xFF0E0E12); // pinned footer
  static const Color terminalBg = Color(0xFF08080A); // G-code FIFO block
  static const Color segmentBg = Color(0xFF09090C); // CAD mode segment track
  static const Color metaPillBg = Color(0xFF141418); // meta pill, ghost btn
  static const Color trackBg = Color(0xFF1E1E24); // progress track
  static const Color sliderTrackBg = Color(0xFF202026); // range track
  static const Color scrollbarThumb = Color(0xFF26262A);
  static const Color expandTabHover = Color(0xFF15151C);

  /// Scrollbar track `rgba(11, 11, 14, 0.8)`.
  static const Color scrollbarTrack = Color(0xCC0B0B0E);

  // ── Gradients ─────────────────────────────────────────────────────────────
  static const Gradient avatarGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0x6600F0FF), Color(0xFF2A2A2C)],
  );

  /// Stress legend bar: cyan → amber → red.
  static const Gradient stressLegend = LinearGradient(
    colors: [primaryContainer, statusWarning, statusOccupied],
  );

  /// Cutting-head comet trail.
  static const Gradient cutHeadTrail = LinearGradient(
    colors: [primaryContainer, Color(0x0000F0FF)],
  );

  /// `salvage-hatch` repeating −45° stripes (rendered by HatchPainter).
  static const Color hatchBase = Color(0x0A39FF14); // rgba(57,255,20,0.04)
  static const Color hatchStripe = Color(0x2939FF14); // rgba(57,255,20,0.16)
  static const Color hatchStripeStrong = Color(0x3339FF14); // rgba(...,0.20)

  // ── Blueprint grid backdrop ───────────────────────────────────────────────
  static const Color gridMinor = Color(0x06FFFFFF); // rgba(255,255,255,.025)
  static const Color gridMajor = Color(0x0F00F0FF); // rgba(0,240,255,.06)

  // ── Opacity helpers (mirror Tailwind's `/N` syntax) ───────────────────────
  /// `color.withValues(alpha: n)` for Tailwind's `bg-color/N` variants.
  static Color a(Color color, double opacity) =>
      color.withValues(alpha: opacity);

  // Frequently used alpha variants (kept as getters so call sites stay clean).
  Color get primaryContainer05 => a(primaryContainer, 0.05);
  Color get primaryContainer10 => a(primaryContainer, 0.10);
  Color get primaryContainer15 => a(primaryContainer, 0.15);
  Color get primaryContainer20 => a(primaryContainer, 0.20);
  Color get primaryContainer30 => a(primaryContainer, 0.30);
  Color get primaryContainer40 => a(primaryContainer, 0.40);
  Color get statusAvailable05 => a(statusAvailable, 0.05);
  Color get statusAvailable10 => a(statusAvailable, 0.10);
  Color get statusAvailable15 => a(statusAvailable, 0.15);
  Color get statusAvailable40 => a(statusAvailable, 0.40);
  Color get statusAvailable60 => a(statusAvailable, 0.60);
  Color get statusWarning15 => a(statusWarning, 0.15);
  Color get statusWarning40 => a(statusWarning, 0.40);
  Color get surfaceContainerHigh30 => a(surfaceContainerHigh, 0.30);
  Color get surfaceContainerHigh50 => a(surfaceContainerHigh, 0.50);

  @override
  AppPalette copyWith() => const AppPalette();

  @override
  AppPalette lerp(AppPalette? other, double t) => const AppPalette();
}

/// Shorthand for `Theme.of(context).extension<AppPalette>()!`.
extension AppPaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
