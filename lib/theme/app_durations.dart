import 'package:flutter/material.dart';

/// ---------------------------------------------------------------------------
/// AppDurations — every transition/animation duration from the source:
///   `transition` = 150ms · `duration-75` = 75ms · `duration-300` = 300ms
///   plus the CSS keyframe periods (pulseLaser 1.5s, selectionGlow 2.2s…).
/// ---------------------------------------------------------------------------
@immutable
class AppDurations extends ThemeExtension<AppDurations> {
  const AppDurations();

  /// `transition` / `transition-colors` default (150ms ease).
  Duration get fast => const Duration(milliseconds: 150);

  /// `duration-75` — scene transform.
  Duration get scene => const Duration(milliseconds: 75);

  /// `duration-200` — panel width transitions.
  Duration get base => const Duration(milliseconds: 200);

  /// `duration-300` — stress canvas opacity, solver bar.
  Duration get slow => const Duration(milliseconds: 300);

  /// `duration-500` — generic slow.
  Duration get slower => const Duration(milliseconds: 500);

  // ── Keyframe periods (CSS animation durations) ────────────────────────────
  /// `pulseLaser 1.5s ease-in-out infinite`
  Duration get pulseLaser => const Duration(milliseconds: 1500);

  /// `selectionGlow 2.2s ease-in-out infinite`
  Duration get selectionGlow => const Duration(milliseconds: 2200);

  /// `osnapPulse 1.8s ease-in-out infinite`
  Duration get osnapPulse => const Duration(milliseconds: 1800);

  /// Tailwind `animate-pulse 2s`
  Duration get pulse => const Duration(seconds: 2);

  /// Tailwind `animate-ping 1s`
  Duration get ping => const Duration(seconds: 1);

  /// Tailwind `animate-bounce 2s`
  Duration get bounce => const Duration(seconds: 2);

  /// Solver progress tick (`setInterval(..., 110)`).
  Duration get solverTick => const Duration(milliseconds: 110);

  @override
  AppDurations copyWith() => const AppDurations();

  @override
  AppDurations lerp(AppDurations? other, double t) => const AppDurations();
}

extension AppDurationsX on BuildContext {
  AppDurations get durations => Theme.of(this).extension<AppDurations>()!;
}
