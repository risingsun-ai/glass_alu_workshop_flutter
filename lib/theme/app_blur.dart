import 'dart:ui';

import 'package:flutter/material.dart';

/// ---------------------------------------------------------------------------
/// AppBlur — Tailwind backdrop-blur tokens from the source:
///   `backdrop-blur-md` = 12px · `backdrop-blur-xl` = 20px · `backdrop-blur-2xl` = 40px
/// CSS blur radius maps 1:1 to Gaussian sigma for `ImageFilter.blur`.
/// ---------------------------------------------------------------------------
@immutable
class AppBlur extends ThemeExtension<AppBlur> {
  const AppBlur();

  /// `backdrop-blur-md` — sub-header.
  ImageFilter get md => ImageFilter.blur(sigmaX: 12, sigmaY: 12);

  /// `backdrop-blur-xl` — header, toolbar, pills, right panel.
  ImageFilter get xl => ImageFilter.blur(sigmaX: 20, sigmaY: 20);

  /// `backdrop-blur-2xl` — layers dropdown menu.
  ImageFilter get xl2 => ImageFilter.blur(sigmaX: 40, sigmaY: 40);

  /// `backdrop-blur-sm` — dialog scrim.
  ImageFilter get sm => ImageFilter.blur(sigmaX: 4, sigmaY: 4);

  /// `backdrop-blur-md` for the tape HUD pill.
  ImageFilter get pill => ImageFilter.blur(sigmaX: 12, sigmaY: 12);

  /// `backdrop-blur(28px)` — modals & critical overlays (DESIGN.md).
  ImageFilter get modal => ImageFilter.blur(sigmaX: 28, sigmaY: 28);

  @override
  AppBlur copyWith() => const AppBlur();

  @override
  AppBlur lerp(AppBlur? other, double t) => const AppBlur();
}

extension AppBlurX on BuildContext {
  AppBlur get blur => Theme.of(this).extension<AppBlur>()!;
}
