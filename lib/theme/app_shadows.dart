import 'package:flutter/material.dart';

import 'app_palette.dart';

/// ---------------------------------------------------------------------------
/// AppShadows — every `shadow-*` recipe from the source, exact values.
/// `shadow-[0_0_20px_rgba(0,240,255,0.25)]` → glow(color, blur, spread: 0).
/// ---------------------------------------------------------------------------
@immutable
class AppShadows extends ThemeExtension<AppShadows> {
  const AppShadows();

  // ── Elevation shadows (Tailwind scale + custom) ──────────────────────────
  /// `shadow-sm`
  List<BoxShadow> get sm => const [
    BoxShadow(color: Color(0x1A000000), blurRadius: 3, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
  ];

  /// `shadow-lg` — top-bar pills, HUD pills.
  List<BoxShadow> get lg => const [
    BoxShadow(color: Color(0x1A000000), blurRadius: 15, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 4)),
  ];

  /// `shadow-xl` — legend card, zoom bar, HUD.
  List<BoxShadow> get xl => const [
    BoxShadow(color: Color(0x4D000000), blurRadius: 25, offset: Offset(0, 20)),
    BoxShadow(color: Color(0x4D000000), blurRadius: 10, offset: Offset(0, 8)),
  ];

  /// `shadow-2xl` — CMM dialog.
  List<BoxShadow> get xxl => const [
    BoxShadow(color: Color(0x80000000), blurRadius: 50, offset: Offset(0, 25)),
  ];

  /// `shadow-inner` — G-code terminal block.
  List<BoxShadow> get inner => const [
    BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 2)),
  ];

  // ── Component elevation shadows ───────────────────────────────────────────
  /// `shadow-[0_8px_32px_rgba(0,0,0,0.6)]` — left tool palette.
  List<BoxShadow> get toolbar => const [
    BoxShadow(color: Color(0x99000000), blurRadius: 32, offset: Offset(0, 8)),
  ];

  /// `shadow-[0_0_50px_rgba(0,0,0,0.8)]` — sheet bed.
  List<BoxShadow> get bed => const [
    BoxShadow(color: Color(0xCC000000), blurRadius: 50),
  ];

  /// `shadow-[-8px_0_24px_rgba(0,0,0,0.5)]` — right solver panel.
  List<BoxShadow> get panel => const [
    BoxShadow(color: Color(0x80000000), blurRadius: 24, offset: Offset(-8, 0)),
  ];

  /// `shadow-[-6px_0_24px_rgba(0,0,0,0.6)]` — collapsed expand tab.
  List<BoxShadow> get expandTab => const [
    BoxShadow(color: Color(0x99000000), blurRadius: 24, offset: Offset(-6, 0)),
  ];

  // ── Neon glow helpers ─────────────────────────────────────────────────────
  /// Generic radial glow: `0 0 <blur> <color>`.
  static List<BoxShadow> glow(Color color, double blur, {double opacity = 1}) =>
      [
        BoxShadow(
          color: color.withValues(alpha: opacity),
          blurRadius: blur,
        ),
      ];

  /// Cyan glow presets used across the source.
  List<BoxShadow> get cyan4 => glow(AppPalette.primaryContainer, 4);
  List<BoxShadow> get cyan6 => glow(AppPalette.primaryContainer, 6);
  List<BoxShadow> get cyan8 => glow(AppPalette.primaryContainer, 8);
  List<BoxShadow> get cyan10 => glow(AppPalette.primaryContainer, 10);
  List<BoxShadow> get cyan12 => glow(AppPalette.primaryContainer, 12);
  List<BoxShadow> get cyan15 => glow(AppPalette.primaryContainer, 15);
  List<BoxShadow> get cyan20 => glow(AppPalette.primaryContainer, 20);
  List<BoxShadow> get cyan24 => glow(AppPalette.primaryContainer, 24);

  /// `shadow-[0_0_15px_rgba(0,240,255,0.45)]` — Run Optimization button.
  List<BoxShadow> get cyanBtn =>
      glow(AppPalette.primaryContainer, 15, opacity: 0.45);

  /// `shadow-[0_0_12px_rgba(0,240,255,0.4)]` — active tool button.
  List<BoxShadow> get cyanTool =>
      glow(AppPalette.primaryContainer, 12, opacity: 0.4);

  /// `shadow-[0_0_8px_rgba(0,240,255,0.2)]` — soft cyan card glow.
  List<BoxShadow> get cyanSoft =>
      glow(AppPalette.primaryContainer, 8, opacity: 0.2);

  /// `shadow-[0_0_20px_rgba(57,255,20,0.3)]` — pane hover (available green).
  List<BoxShadow> get green20 =>
      glow(AppPalette.statusAvailable, 20, opacity: 0.3);

  /// `shadow-[0_0_8px_rgba(57,255,20,0.2)]` — green badge glow.
  List<BoxShadow> get green8 =>
      glow(AppPalette.statusAvailable, 8, opacity: 0.2);

  /// `shadow-[0_0_6px_#39FF14]` — status dot glow.
  List<BoxShadow> get greenDot => glow(AppPalette.statusAvailable, 6);

  /// `shadow-[0_0_12px_#39FF14]` — guillotine stage 3 ring.
  List<BoxShadow> get green12 => glow(AppPalette.statusAvailable, 12);

  /// `shadow-[0_0_4px_#FFAC1C]` / `6px` / `12px` — amber glows.
  List<BoxShadow> get amber4 => glow(AppPalette.statusWarning, 4);
  List<BoxShadow> get amber6 => glow(AppPalette.statusWarning, 6);
  List<BoxShadow> get amber12 => glow(AppPalette.statusWarning, 12);

  /// `shadow-[0_0_10px_#00f0ff]` — solver progress bar.
  List<BoxShadow> get progress => glow(AppPalette.primaryContainer, 10);

  /// `shadow-[0_0_10px_rgba(0,240,255,0.4)]` — export button.
  List<BoxShadow> get cyan10Soft =>
      glow(AppPalette.primaryContainer, 10, opacity: 0.4);

  // ── Pane state glows ──────────────────────────────────────────────────────
  /// `shadow-[0_0_20px_rgba(0,240,255,0.25)]` — PANE_A2 cutting.
  List<BoxShadow> get paneCutting =>
      glow(AppPalette.primaryContainer, 20, opacity: 0.25);

  /// Selection glow outer ring (mid keyframe of `selectionGlow`).
  List<BoxShadow> get paneSelected => [
    const BoxShadow(color: Color(0x6600F0FF), blurRadius: 20),
    const BoxShadow(
      color: Color(0x2600F0FF),
      blurRadius: 14,
      spreadRadius: -10,
      blurStyle: BlurStyle.inner,
    ),
  ];

  /// Guillotine stage highlight rings (2px spread + 18px halo).
  List<BoxShadow> get stage1 => [
    BoxShadow(color: AppPalette.statusWarning, blurRadius: 0, spreadRadius: 2),
    glow(AppPalette.statusWarning, 18, opacity: 0.5).first,
  ];

  List<BoxShadow> get stage2 => [
    BoxShadow(
      color: AppPalette.primaryContainer,
      blurRadius: 0,
      spreadRadius: 2,
    ),
    glow(AppPalette.primaryContainer, 18, opacity: 0.5).first,
  ];

  List<BoxShadow> get stage3 => [
    BoxShadow(
      color: AppPalette.statusAvailable,
      blurRadius: 0,
      spreadRadius: 2,
    ),
    glow(AppPalette.statusAvailable, 18, opacity: 0.5).first,
  ];

  @override
  AppShadows copyWith() => const AppShadows();

  @override
  AppShadows lerp(AppShadows? other, double t) => const AppShadows();
}

extension AppShadowsX on BuildContext {
  AppShadows get shadows => Theme.of(this).extension<AppShadows>()!;
}
