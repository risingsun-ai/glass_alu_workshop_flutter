import 'package:flutter/material.dart';

/// ---------------------------------------------------------------------------
/// AppSpacing — Tailwind's 4px scale plus every component-specific metric
/// found in the source (w-80 panel, w-9 buttons, w-60 menu, 920px bed…).
/// ---------------------------------------------------------------------------
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing();

  // ── Tailwind spacing scale (rem × 16) ─────────────────────────────────────
  double get s0_5 => 2; // px-0.5, py-0.2→2, gap-0.5
  double get s1 => 4; // p-1, m-1
  double get s1_5 => 6; // p-1.5, gap-1.5, py-0.5→2… (space-x-1.5)
  double get s2 => 8; // p-2, gap-2, m-2
  double get s2_5 => 10; // gap-2.5, grid gap
  double get s3 => 12; // p-3, px-3, gap-3
  double get s3_5 => 14; // p-3.5 (bed padding)
  double get s4 => 16; // px-4, p-4, gap-4
  double get s5 => 20; // p-5 (dialog padding)
  double get s6 => 24; // space-x-6 (brand↔nav)
  double get s8 => 32; // space-y-8 n/a; large gaps
  double get s10 => 40;
  double get s12 => 48;

  // ── Sub-pixel paddings used by Tailwind `py-0.2` / `px-1.5` variants ─────
  double get v2 => 2; // py-0.2
  double get h3 => 3; // py-0.2 horizontal? (px-1.5 → 6 handled by s1_5)

  // ── Component metrics (exact source values) ───────────────────────────────
  double get toolButton => 36; // w-9 h-9
  double get toolButtonGap => 4; // space-y-1
  double get toolbarPadding => 6; // p-1.5
  double get toolbarRadius => 6; // rounded-lg
  double get headerHeight => 44; // py-2 + content (approx; layout-driven)
  double get solverPanelWidth => 320; // w-80
  double get layersMenuWidth => 240; // w-60
  double get cmmDialogWidth => 384; // w-96
  double get legendWidth => 224; // w-56
  double get zoomSliderWidth => 80; // w-20
  double get logoSize => 28; // w-7 h-7
  double get avatarSize => 28; // w-7 h-7
  double get statusDot => 6; // w-1.5 h-1.5
  double get statusDotLg => 8; // w-2 h-2
  double get hairline => 1; // w-px
  double get hairlineH => 14; // h-3.5 dividers
  double get border1 => 1;
  double get border2 => 2;
  double get tapeHandle => 24; // w-6 h-6
  double get tapeHandleInner => 8; // w-2 h-2
  double get cutHeadRing => 32; // w-8 h-8
  double get cutHeadDot => 10; // w-2.5 h-2.5

  // ── Bed geometry (design space of the CAD sheet) ─────────────────────────
  double get bedWidth => 920;
  double get bedHeight => 645; // 920 × 2250/3210 ≈ 645 (aspect-[3210/2250])
  double get bedMmWidth => 3210;
  double get bedMmHeight => 2250;
  double get nestGap => 10; // gap-2.5
  double get nestPad => 4; // p-1

  // ── Z-layers (mirror the source's z-index ladder) ────────────────────────
  int get zGrid => 0;
  int get zTraverse => 10;
  int get zNest => 10;
  int get zTopbar => 20;
  int get zHud => 20;
  int get zTape => 30;
  int get zToolbar => 30;
  int get zPanel => 30;
  int get zCalloutHtml => 40;
  int get zDialog => 50;

  @override
  AppSpacing copyWith() => const AppSpacing();

  @override
  AppSpacing lerp(AppSpacing? other, double t) => const AppSpacing();
}

extension AppSpacingX on BuildContext {
  AppSpacing get space => Theme.of(this).extension<AppSpacing>()!;
}
