import 'package:flutter/material.dart';

/// ---------------------------------------------------------------------------
/// AppRadii — Tailwind borderRadius config from the source:
///   DEFAULT 0.125rem (2px) · lg 0.375rem (6px) · xl 0.5rem (8px) · full 9999
/// ---------------------------------------------------------------------------
@immutable
class AppRadii extends ThemeExtension<AppRadii> {
  const AppRadii();

  /// `rounded-sm` — 2px (0.125rem).
  double get sm => 2;
  double get xs => 2;

  /// `rounded-DEFAULT` — 4px (0.25rem) for structural cards & telemetry pods.
  double get def => 4;

  /// `rounded-md` — 6px (0.375rem).
  double get md => 6;

  /// `rounded-lg` — 8px (0.5rem) for flyouts & modals.
  double get lg => 8;

  /// `rounded-xl` — 12px (0.75rem).
  double get xl => 12;

  /// `rounded-full` — pills, dots, avatars.
  double get full => 9999;

  BorderRadius get smBorder => BorderRadius.circular(sm);
  BorderRadius get xsBorder => BorderRadius.circular(xs);
  BorderRadius get defaultBorder => BorderRadius.circular(def);
  BorderRadius get mdBorder => BorderRadius.circular(md);
  BorderRadius get lgBorder => BorderRadius.circular(lg);
  BorderRadius get xlBorder => BorderRadius.circular(xl);
  BorderRadius get fullBorder => BorderRadius.circular(full);

  @override
  AppRadii copyWith() => const AppRadii();

  @override
  AppRadii lerp(AppRadii? other, double t) => const AppRadii();
}

extension AppRadiiX on BuildContext {
  AppRadii get radii => Theme.of(this).extension<AppRadii>()!;
}
