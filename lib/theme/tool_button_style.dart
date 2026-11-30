import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_shadows.dart';

/// Interaction/selection states of a toolbar button, mirroring the CSS
/// `.tool-btn` classes and the JS `setActiveTool` / `toggleSnap` /
/// `toggleOrtho` / `toggleKerfBandVisibility` / `cycleGuillotineStage`.
enum ToolButtonState {
  /// default: `text-outline hover:text-primary-container hover:bg-surface-container`
  idle,

  /// `bg-primary-container text-[#002a2d] shadow-[0_0_12px_rgba(0,240,255,0.4)]`
  activeCyan,

  /// kerf ON: `text-status-warning hover:bg-surface-container`
  activeAmber,

  /// OSNAP ON: `text-primary-container bg-surface-container`
  activeSurface,

  /// ORTHO ON: `text-status-warning bg-surface-container/60`
  activeWarningSurface,

  /// guillotine stage 1: `bg-[#FFAC1C] text-[#002a2d] shadow-[0_0_12px_#FFAC1C]`
  stageAmber,

  /// guillotine stage 2: `bg-[#00f0ff] text-[#002a2d] shadow-[0_0_12px_#00f0ff]`
  stageCyan,

  /// guillotine stage 3: `bg-[#39FF14] text-[#002a2d] shadow-[0_0_12px_#39FF14]`
  stageGreen,

  /// origin button: `text-primary-container hover:bg-primary-container/20`
  accentCyan,
}

@immutable
class ToolButtonStyle {
  const ToolButtonStyle({
    required this.foreground,
    required this.background,
    required this.shadows,
    required this.weight,
  });

  final Color foreground;
  final Color? background;
  final List<BoxShadow> shadows;
  final FontWeight weight;

  static ToolButtonStyle resolve(ToolButtonState state) {
    switch (state) {
      case ToolButtonState.idle:
        return const ToolButtonStyle(
          foreground: AppPalette.outline,
          background: null,
          shadows: [],
          weight: FontWeight.w400,
        );
      case ToolButtonState.activeCyan:
        return const ToolButtonStyle(
          foreground: AppPalette.onCyan,
          background: AppPalette.primaryContainer,
          shadows: [], // filled by AppShadows.cyanTool at build time
          weight: FontWeight.w700,
        );
      case ToolButtonState.activeAmber:
        return const ToolButtonStyle(
          foreground: AppPalette.statusWarning,
          background: null,
          shadows: [],
          weight: FontWeight.w400,
        );
      case ToolButtonState.activeSurface:
        return const ToolButtonStyle(
          foreground: AppPalette.primaryContainer,
          background: AppPalette.surfaceContainer,
          shadows: [],
          weight: FontWeight.w400,
        );
      case ToolButtonState.activeWarningSurface:
        return const ToolButtonStyle(
          foreground: AppPalette.statusWarning,
          background: Color(0x9918181B), // surface-container/60
          shadows: [],
          weight: FontWeight.w400,
        );
      case ToolButtonState.stageAmber:
        return const ToolButtonStyle(
          foreground: AppPalette.onCyan,
          background: AppPalette.statusWarning,
          shadows: [],
          weight: FontWeight.w700,
        );
      case ToolButtonState.stageCyan:
        return const ToolButtonStyle(
          foreground: AppPalette.onCyan,
          background: AppPalette.primaryContainer,
          shadows: [],
          weight: FontWeight.w700,
        );
      case ToolButtonState.stageGreen:
        return const ToolButtonStyle(
          foreground: AppPalette.onCyan,
          background: AppPalette.statusAvailable,
          shadows: [],
          weight: FontWeight.w700,
        );
      case ToolButtonState.accentCyan:
        return const ToolButtonStyle(
          foreground: AppPalette.primaryContainer,
          background: null,
          shadows: [],
          weight: FontWeight.w400,
        );
    }
  }

  /// Glow attached to each lit state (from the source's shadow classes).
  static List<BoxShadow> glowFor(ToolButtonState state) {
    switch (state) {
      case ToolButtonState.activeCyan:
        return const AppShadows().cyanTool;
      case ToolButtonState.stageAmber:
        return const AppShadows().amber12;
      case ToolButtonState.stageCyan:
        return const AppShadows().cyan12;
      case ToolButtonState.stageGreen:
        return const AppShadows().green12;
      default:
        return const [];
    }
  }

  /// Hover overlay for idle buttons: `hover:bg-surface-container`.
  static Color? hoverBackground(ToolButtonState state) =>
      state == ToolButtonState.idle ||
          state == ToolButtonState.activeAmber ||
          state == ToolButtonState.accentCyan
      ? AppPalette.surfaceContainer
      : null;
}

/// Shorthand resolver.
ToolButtonStyle toolStyle(ToolButtonState state) =>
    ToolButtonStyle.resolve(state);
