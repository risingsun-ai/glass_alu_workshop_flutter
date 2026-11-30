import 'package:flutter/material.dart';

/// ---------------------------------------------------------------------------
/// AppRadii — Tailwind borderRadius config from the source:
///   DEFAULT 0.125rem (2px) · lg 0.375rem (6px) · xl 0.5rem (8px) · full 9999
/// ---------------------------------------------------------------------------
@immutable
class AppRadii extends ThemeExtension<AppRadii> {
  const AppRadii();

  /// `rounded` / `rounded-sm` — default 2px.
  double get xs => 2;

  /// `rounded-lg` — 6px.
  double get lg => 6;

  /// `rounded-xl` — 8px.
  double get xl => 8;

  /// `rounded-full` — pills, dots, avatars.
  double get full => 9999;

  BorderRadius get xsBorder => BorderRadius.circular(xs);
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
