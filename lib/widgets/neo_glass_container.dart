import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_glass.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart' show AppPalette;
///
///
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

// ============================================================================
// 3. REUSABLE GLASS CONTAINER COMPONENT (With BackdropFilter)
// ============================================================================



class ObsidianGlassContainer extends StatelessWidget {
  final Widget child;
  final GlassElevation elevation;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry padding;
  final bool isInteractive;
  final bool isSelected;
  final Color? glowColor;
  final VoidCallback? onTap;

  const ObsidianGlassContainer({
    super.key,
    required this.child,
    this.elevation = GlassElevation.standard,
    this.borderRadius,
    this.padding = const EdgeInsets.all(16.0),
    this.isInteractive = false,
    this.isSelected = false,
    this.glowColor,
    this.onTap,
  });

  double get _blurSigma {
    switch (elevation) {
      case GlassElevation.subtle:
        return 8.0;
      case GlassElevation.standard:
        return 12.0;
      case GlassElevation.elevated:
        return 20.0;
      case GlassElevation.modal:
        return 40.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius ?? BorderRadius.circular(8.0);
    final glassTheme = Theme.of(context).extension<ObsidianGlassTheme>()!;

    BoxDecoration decoration;
    if (isSelected) {
      decoration = glassTheme.glowingPrimaryCard.copyWith(borderRadius: effectiveRadius);
    } else if (glowColor != null) {
      decoration = BoxDecoration(
        color: AppPalette.a(glowColor!, 0.12),
        borderRadius: effectiveRadius,
        border: Border.all(color: glowColor!, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppPalette.a(glowColor!, 0.25),
            blurRadius: 10.0,
            spreadRadius: 0.5,
          ),
        ],
      );
    } else if (elevation == GlassElevation.elevated) {
      decoration = glassTheme.elevatedCard.copyWith(borderRadius: effectiveRadius);
    } else {
      decoration = glassTheme.standardCard.copyWith(borderRadius: effectiveRadius);
    }

    Widget content = ClipRRect(
      borderRadius: effectiveRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
        child: Container(
          padding: padding,
          decoration: decoration,
          child: child,
        ),
      ),
    );

    if (isInteractive || onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: effectiveRadius,
          splashColor: AppPalette.primaryContainer.withValues(alpha: 0.15),
          highlightColor: Colors.white.withValues(alpha: 0.05),
          onTap: onTap,
          child: content,
        ),
      );
    }

    return content;
  }
}