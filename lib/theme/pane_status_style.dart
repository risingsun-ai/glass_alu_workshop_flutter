import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Lifecycle state of a nested pane, mirroring the source's per-pane classes.
enum PaneStatus {
  /// PANE_A1 — `border-status-available/80 bg-status-available/10`
  completed,

  /// PANE_A2 — `border-primary-container bg-primary-container/10`
  cutting,

  /// PANE_B1/B2 — `border-glass-stroke bg-surface-container-high/30`
  queued,

  /// REM_410 — dashed `border-status-available bg-status-available/5` + hatch
  salvage,
}

/// CAD render mode (setCadMode) — affects pane/bed styling via CSS modifiers.
enum CadMode { vector, shaded, wireframe, thermal }

/// Resolved visual style for a pane in a given [CadMode] + [PaneStatus],
/// mirroring `.cad-mode-shaded` / `.cad-mode-wireframe` overrides.
@immutable
class PaneStatusStyle {
  const PaneStatusStyle({
    required this.border,
    required this.borderWidth,
    required this.dashed,
    required this.background,
    required this.titleColor,
    required this.metaColor,
    required this.dividerColor,
    required this.glow,
    required this.hatch,
  });

  final Color border;
  final double borderWidth;
  final bool dashed;
  final Gradient? background;
  final Color titleColor;
  final Color metaColor;
  final Color dividerColor;
  final List<BoxShadow> glow;
  final bool hatch;

  static PaneStatusStyle resolve(PaneStatus status, CadMode mode) {
    // ── Base (vector) styles per status ────────────────────────────────────
    switch (status) {
      case PaneStatus.completed:
        return PaneStatusStyle(
          border: AppPalette.a(AppPalette.statusAvailable, 0.8),
          borderWidth: 2,
          dashed: false,
          background: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppPalette.a(AppPalette.statusAvailable, 0.10),
              AppPalette.a(AppPalette.statusAvailable, 0.10),
            ],
          ),
          titleColor: AppPalette.statusAvailable,
          metaColor: AppPalette.a(AppPalette.statusAvailable, 0.9),
          dividerColor: AppPalette.a(AppPalette.statusAvailable, 0.2),
          glow: const [],
          hatch: false,
        );
      case PaneStatus.cutting:
        return const PaneStatusStyle(
          border: AppPalette.primaryContainer,
          borderWidth: 2,
          dashed: false,
          background: null, // handled by bg-primary-container/10
          titleColor: AppPalette.primaryContainer,
          metaColor: Color(0xCCDBFCFF), // primary/80
          dividerColor: Color(0x3300F0FF), // primary-container/20
          glow: [], // paneCutting glow applied by widget
          hatch: false,
        );
      case PaneStatus.queued:
        return PaneStatusStyle(
          border: AppPalette.glassStroke,
          borderWidth: 2,
          dashed: false,
          background: null, // bg-surface-container-high/30
          titleColor: AppPalette.outline,
          metaColor: AppPalette.outline,
          dividerColor: AppPalette.glassStroke,
          glow: const [],
          hatch: false,
        );
      case PaneStatus.salvage:
        return PaneStatusStyle(
          border: AppPalette.statusAvailable,
          borderWidth: 2,
          dashed: true,
          background: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppPalette.a(AppPalette.statusAvailable, 0.05),
              AppPalette.a(AppPalette.statusAvailable, 0.05),
            ],
          ),
          titleColor: AppPalette.statusAvailable,
          metaColor: AppPalette.a(AppPalette.statusAvailable, 0.9),
          dividerColor: AppPalette.a(AppPalette.statusAvailable, 0.2),
          glow: const [],
          hatch: true,
        );
    }
  }

  /// `.cad-mode-shaded #cad-nest-grid > div` and per-pane shaded overrides.
  static Gradient? shadedBackground(PaneStatus status) {
    switch (status) {
      case PaneStatus.completed:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0x2E39FF14),
            Color(0xE60F1E14),
          ], // rgba(57,255,20,.18)→(15,30,20,.9)
        );
      case PaneStatus.cutting:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0x3800F0FF),
            Color(0xE60A1923),
          ], // rgba(0,240,255,.22)→(10,25,35,.9)
        );
      case PaneStatus.queued:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xE0141A24),
            Color(0xF50C0E14),
          ], // rgba(20,26,36,.88)→(12,14,20,.96)
        );
      case PaneStatus.salvage:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0x1F39FF14),
            Color(0xD9101C12),
          ], // rgba(57,255,20,.12)→(16,28,18,.85)
        );
    }
  }
}
