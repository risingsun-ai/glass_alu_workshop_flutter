import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';

// ============================================================================
// 2. GLASSMORPHISM DECORATIONS & STYLES EXTENSION
// ============================================================================

enum GlassElevation {
  /// Base background card: 8px blur, subtle fill
  subtle,
  /// Standard telemetry card, KDS panel: 12px blur, 1px stroke
  standard,
  /// Active/selected or floating drawer: 20px blur, glowing rim
  elevated,
  /// Overlays, emergency modals: 40px blur, deep backdrop isolation
  modal,
}

/// Custom ThemeExtension providing reusable industrial glass decorations
class ObsidianGlassTheme extends ThemeExtension<ObsidianGlassTheme> {
  final BoxDecoration standardCard;
  final BoxDecoration elevatedCard;
  final BoxDecoration glowingPrimaryCard;
  final BoxDecoration glowingAlertCard;
  final BoxDecoration glowingOptimalCard;

  const ObsidianGlassTheme({
    required this.standardCard,
    required this.elevatedCard,
    required this.glowingPrimaryCard,
    required this.glowingAlertCard,
    required this.glowingOptimalCard,
  });

  factory ObsidianGlassTheme.standard() {
    return ObsidianGlassTheme(
      // Standard 12px blur card decoration (0.25rem = 4px radius)
      standardCard: BoxDecoration(
        color: AppPalette.glassFill,
        borderRadius: BorderRadius.circular(4.0),
        border: Border.all(
          color: AppPalette.glassStroke,
          width: 1.0,
        ),
      ),
      // Elevated card decoration
      elevatedCard: BoxDecoration(
        color: AppPalette.glassFillElevated,
        borderRadius: BorderRadius.circular(4.0),
        border: Border.all(
          color: AppPalette.surfaceBright.withValues(alpha: 0.5),
          width: 1.0,
        ),
      ),
      // Active / Selected card with Cyan neon luminescent rim & calibrated bloom
      glowingPrimaryCard: BoxDecoration(
        color: const Color(0x1F00F0FF), // 12% Cyan tint fill
        borderRadius: BorderRadius.circular(4.0),
        border: Border.all(
          color: AppPalette.primaryContainer,
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x5900F0FF), // rgba(0, 240, 255, 0.35)
            blurRadius: 12.0,
            spreadRadius: 0.0,
          ),
          BoxShadow(
            color: Color(0x2600F0FF), // inset rgba(0, 240, 255, 0.15)
            blurRadius: 6.0,
            spreadRadius: 0.0,
            blurStyle: BlurStyle.inner,
          ),
        ],
      ),
      // Critical Alert / E-Stop Card with Red neon rim & bloom
      glowingAlertCard: BoxDecoration(
        color: const Color(0x1FEF4444),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: AppPalette.statusCritical,
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33EF4444),
            blurRadius: 10.0,
            spreadRadius: 0.5,
          ),
        ],
      ),
      // Optimal / Certified status card with Green bloom
      glowingOptimalCard: BoxDecoration(
        color: const Color(0x1F10B981),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: AppPalette.statusOptimal,
          width: 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2810B981),
            blurRadius: 8.0,
            spreadRadius: 0.0,
          ),
        ],
      ),
    );
  }

  @override
  ThemeExtension<ObsidianGlassTheme> copyWith({
    BoxDecoration? standardCard,
    BoxDecoration? elevatedCard,
    BoxDecoration? glowingPrimaryCard,
    BoxDecoration? glowingAlertCard,
    BoxDecoration? glowingOptimalCard,
  }) {
    return ObsidianGlassTheme(
      standardCard: standardCard ?? this.standardCard,
      elevatedCard: elevatedCard ?? this.elevatedCard,
      glowingPrimaryCard: glowingPrimaryCard ?? this.glowingPrimaryCard,
      glowingAlertCard: glowingAlertCard ?? this.glowingAlertCard,
      glowingOptimalCard: glowingOptimalCard ?? this.glowingOptimalCard,
    );
  }

  @override
  ThemeExtension<ObsidianGlassTheme> lerp(
    covariant ThemeExtension<ObsidianGlassTheme>? other,
    double t,
  ) {
    if (other is! ObsidianGlassTheme) return this;
    return ObsidianGlassTheme(
      standardCard: BoxDecoration.lerp(standardCard, other.standardCard, t)!,
      elevatedCard: BoxDecoration.lerp(elevatedCard, other.elevatedCard, t)!,
      glowingPrimaryCard: BoxDecoration.lerp(glowingPrimaryCard, other.glowingPrimaryCard, t)!,
      glowingAlertCard: BoxDecoration.lerp(glowingAlertCard, other.glowingAlertCard, t)!,
      glowingOptimalCard: BoxDecoration.lerp(glowingOptimalCard, other.glowingOptimalCard, t)!,
    );
  }
}