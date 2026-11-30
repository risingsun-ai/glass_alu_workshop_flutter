import 'package:flutter/material.dart';

import 'app_palette.dart';

/// ---------------------------------------------------------------------------
/// AppBorders — every border recipe from the source.
/// The source's dominant hairline is `border-glass-stroke`
/// (`rgba(0,240,255,0.16)` 1px) plus 2px status borders on CAD panes.
/// ---------------------------------------------------------------------------
@immutable
class AppBorders extends ThemeExtension<AppBorders> {
  const AppBorders();

  /// `border border-glass-stroke` — the universal 1px hairline.
  Border get glass => Border.all(color: AppPalette.glassStroke, width: 1);

  /// 2px glass border (heavier panels, e.g. sheet bed uses border-2).
  Border get glass2 => Border.all(color: AppPalette.glassStroke, width: 2);

  /// `border-t border-glass-stroke` — top-only hairline.
  Border get topGlass =>
      const Border(top: BorderSide(color: AppPalette.glassStroke, width: 1));

  /// `border-b border-glass-stroke` — bottom-only hairline.
  Border get bottomGlass =>
      const Border(bottom: BorderSide(color: AppPalette.glassStroke, width: 1));

  /// `border-l border-glass-stroke` — left-only hairline.
  Border get leftGlass =>
      const Border(left: BorderSide(color: AppPalette.glassStroke, width: 1));

  /// `border-l border-t border-b` — the collapsed solver expand tab.
  Border get expandTab => const Border(
    left: BorderSide(color: AppPalette.glassStroke, width: 1),
    top: BorderSide(color: AppPalette.glassStroke, width: 1),
    bottom: BorderSide(color: AppPalette.glassStroke, width: 1),
  );

  /// `border-2 border-<status>/80` etc.
  Border status2(Color color, {double opacity = 1.0}) =>
      Border.all(color: color.withValues(alpha: opacity), width: 2);

  /// `border border-<status>/30` — soft status outline.
  Border status1(Color color, {double opacity = 1.0}) =>
      Border.all(color: color.withValues(alpha: opacity), width: 1);

  /// `border-2 border-dashed` — remnant / salvage pane.
  Border dashed2(Color color, {double opacity = 1.0}) => Border.all(
    color: color.withValues(alpha: opacity),
    width: 2,
    style: BorderStyle.solid, // dashed handled via CustomPainter/shape
  );

  /// 2px dashed outline rendered with [DashBorder] semantics.
  Border get dashedGlass => Border.all(color: AppPalette.glassStroke, width: 2);

  /// `border-b-2 border-primary-container` — active sub-header tab.
  Border get bottomActiveTab => const Border(
    bottom: BorderSide(color: AppPalette.primaryContainer, width: 2),
  );

  /// `border-b-2 border-transparent` — inactive sub-header tab.
  Border get bottomInactiveTab =>
      const Border(bottom: BorderSide(color: Colors.transparent, width: 2));

  @override
  AppBorders copyWith() => const AppBorders();

  @override
  AppBorders lerp(AppBorders? other, double t) => const AppBorders();
}

extension AppBordersX on BuildContext {
  AppBorders get borders => Theme.of(this).extension<AppBorders>()!;
}
