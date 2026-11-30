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

  // ── Obsidian Neon colors (1:1 from DESIGN.md) ───────────────────────────
  static const Color obsidianBase = Color(0xFF0A0A0C);
  static const Color background = Color(0xFF131315);
  static const Color onBackground = Color(0xFFE5E1E4);
  static const Color surface = Color(0xFF131315);
  static const Color surfaceDim = Color(0xFF131315);
  static const Color surfaceBright = Color(0xFF39393B);
  static const Color surfaceVariant = Color(0xFF353437);
  static const Color surfaceContainerLowest = Color(0xFF0E0E10);
  static const Color surfaceContainerLow = Color(0xFF1C1B1D);
  static const Color surfaceContainer = Color(0xFF201F21);
  static const Color surfaceContainerHigh = Color(0xFF2A2A2C);
  static const Color surfaceContainerHighest = Color(0xFF353437);
  static const Color onSurface = Color(0xFFE5E1E4);
  static const Color onSurfaceVariant = Color(0xFFB9CACB);
  static const Color inverseSurface = Color(0xFFE5E1E4);
  static const Color inverseOnSurface = Color(0xFF303032);
  static const Color outline = Color(0xFF849495);
  static const Color outlineVariant = Color(0xFF3B494B);
  static const Color surfaceTint = Color(0xFF00DBE9);

  static const Color primary = Color(0xFFDBFCFF);
  static const Color onPrimary = Color(0xFF00363A);
  static const Color primaryContainer = Color(0xFF00F0FF);
  static const Color onPrimaryContainer = Color(0xFF006970);
  static const Color inversePrimary = Color(0xFF006970);
  static const Color primaryFixed = Color(0xFF7DF4FF);
  static const Color primaryFixedDim = Color(0xFF00DBE9);
  static const Color onPrimaryFixed = Color(0xFF002022);
  static const Color onPrimaryFixedVariant = Color(0xFF004F54);

  static const Color secondary = Color(0xFFDDB7FF);
  static const Color onSecondary = Color(0xFF490080);
  static const Color secondaryContainer = Color(0xFF6F00BE);
  static const Color onSecondaryContainer = Color(0xFFD6A9FF);
  static const Color secondaryFixed = Color(0xFFF0DBFF);
  static const Color secondaryFixedDim = Color(0xFFDDB7FF);
  static const Color onSecondaryFixed = Color(0xFF2C0051);
  static const Color onSecondaryFixedVariant = Color(0xFF6900B3);
  static const Color secondaryViolet = Color(0xFFA855F7);

  static const Color tertiary = Color(0xFFF8F4FF);
  static const Color onTertiary = Color(0xFF302F38);
  static const Color tertiaryContainer = Color(0xFFDBD8E3);
  static const Color onTertiaryContainer = Color(0xFF5F5E67);
  static const Color tertiaryFixed = Color(0xFFE4E1EC);
  static const Color tertiaryFixedDim = Color(0xFFC8C5CF);
  static const Color onTertiaryFixed = Color(0xFF1B1B22);
  static const Color onTertiaryFixedVariant = Color(0xFF47464E);

  static const Color error = Color(0xFFFFB4AB);
  static const Color onError = Color(0xFF690005);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color onErrorContainer = Color(0xFFFFDAD6);

  // ── Semantic Telemetry Signals ───────────────────────────────────────────
  static const Color statusAvailable = Color(0xFF39FF14);
  static const Color statusOccupied = Color(0xFFFF3131);
  static const Color statusWarning = Color(0xFFFFAC1C);
  static const Color statusReserved = Color(0xFF0096FF);
  static const Color neonAmber = Color(0xFFFFB800);

  // ── Glassmorphism Fills & Strokes ────────────────────────────────────────
  static const Color glassFillElevated = Color(0x22FFFFFF); // ~13% White alpha
  static const Color glassFillSubtle = Color(0x0AFFFFFF); // ~4% White alpha
  static const Color glassStrokeLuminescent = Color(0x4000F0FF); // 25% Cyan accent

  /// `rgba(255, 255, 255, 0.12)` — crisp 1px translucent glass border.
  static const Color glassStroke = Color(0x1FFFFFFF);

  /// `rgba(18, 18, 26, 0.75)` — translucent glass fill.
  static const Color glassFill = Color(0xBF12121A);

  /// `#002a2d` — text/icon color on top of cyan fills.
  static const Color onCyan = Color(0xFF002A2D);

  // --- Industrial Operational Status Colors ---
  static const Color statusOptimal = Color(0xFF10B981); // Emerald Green (Optimal / Passed)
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
