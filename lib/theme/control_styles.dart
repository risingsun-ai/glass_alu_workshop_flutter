import 'package:flutter/material.dart';

import 'app_palette.dart';

/// State of an inspector tab button (JS `switchInspectorTab` class swap).
enum InspectorTabState { active, inactive }

/// `.inspector-tab-btn` styles from the source:
/// active   → `font-bold text-primary-container bg-primary-container/15
///             border border-primary-container/30 shadow-[0_0_8px_rgba(0,240,255,0.2)]`
/// inactive → `text-outline hover:text-white hover:bg-surface-container`
@immutable
class InspectorTabStyle {
  const InspectorTabStyle({
    required this.foreground,
    required this.background,
    required this.borderColor,
    required this.shadows,
    required this.weight,
  });

  final Color foreground;
  final Color? background;
  final Color? borderColor;
  final List<BoxShadow> shadows;
  final FontWeight weight;

  static InspectorTabStyle resolve(InspectorTabState state) {
    switch (state) {
      case InspectorTabState.active:
        return const InspectorTabStyle(
          foreground: AppPalette.primaryContainer,
          background: Color(0x2600F0FF), // primary-container/15
          borderColor: Color(0x4D00F0FF), // primary-container/30
          shadows: [], // cyanSoft filled by widget
          weight: FontWeight.w700,
        );
      case InspectorTabState.inactive:
        return const InspectorTabStyle(
          foreground: AppPalette.outline,
          background: null,
          borderColor: null,
          shadows: [],
          weight: FontWeight.w400,
        );
    }
  }
}

/// State of the sub-header underline tabs (`.border-b-2` variants).
enum NavTabState { active, inactive }

@immutable
class NavTabStyle {
  const NavTabStyle({
    required this.foreground,
    required this.borderColor,
    required this.background,
    required this.weight,
  });

  final Color foreground;
  final Color borderColor;
  final Color? background;
  final FontWeight weight;

  static NavTabStyle resolve(NavTabState state) {
    switch (state) {
      case NavTabState.active:
        return const NavTabStyle(
          foreground: AppPalette.primaryContainer,
          borderColor: AppPalette.primaryContainer,
          background: Color(0x0D00F0FF), // primary-container/5
          weight: FontWeight.w600,
        );
      case NavTabState.inactive:
        return const NavTabStyle(
          foreground: AppPalette.outline,
          borderColor: Colors.transparent,
          background: null,
          weight: FontWeight.w400,
        );
    }
  }
}

/// State of a kerf preset chip (JS `setKerfPreset` class swap).
enum KerfChipState { idle, selected }

@immutable
class KerfChipStyle {
  const KerfChipStyle({
    required this.foreground,
    required this.background,
    required this.borderColor,
    required this.shadows,
    required this.weight,
  });

  final Color foreground;
  final Color? background;
  final Color? borderColor;
  final List<BoxShadow> shadows;
  final FontWeight weight;

  static KerfChipStyle resolve(KerfChipState state) {
    switch (state) {
      case KerfChipState.idle:
        return const KerfChipStyle(
          foreground: AppPalette.outline,
          background: null,
          borderColor: null,
          shadows: [],
          weight: FontWeight.w400,
        );
      case KerfChipState.selected:
        return const KerfChipStyle(
          foreground: AppPalette.primary,
          background: Color(0x3300F0FF), // primary-container/20
          borderColor: Color(0x6600F0FF), // primary-container/40
          shadows: [], // cyan8 filled by widget
          weight: FontWeight.w700,
        );
    }
  }
}

/// State of the CAD-mode segmented control (setCadMode class swap).
enum SegmentedState { active, inactive }

@immutable
class SegmentedStyle {
  const SegmentedStyle({
    required this.foreground,
    required this.background,
    required this.shadows,
    required this.weight,
  });

  final Color foreground;
  final Color? background;
  final List<BoxShadow> shadows;
  final FontWeight weight;

  static SegmentedStyle resolve(SegmentedState state) {
    switch (state) {
      case SegmentedState.active:
        return const SegmentedStyle(
          foreground: AppPalette.onCyan,
          background: AppPalette.primaryContainer,
          shadows: [], // sm elevation filled by widget
          weight: FontWeight.w700,
        );
      case SegmentedState.inactive:
        return const SegmentedStyle(
          foreground: AppPalette.outline,
          background: null,
          shadows: [],
          weight: FontWeight.w400,
        );
    }
  }
}
