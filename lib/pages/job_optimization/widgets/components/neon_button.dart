import 'package:flutter/material.dart';

import 'package:glass_alu_workshop_flutter/theme/app_borders.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Visual variants of the workbench's action buttons, mirroring the source:
///  * [NeonButtonVariant.primary]  — `bg-primary-container text-[#002a2d] …
///                                    shadow-[0_0_15px_rgba(0,240,255,0.45)]`
///  * [NeonButtonVariant.ghost]    — `border border-glass-stroke text-outline
///                                    hover:bg-surface-container`
///  * [NeonButtonVariant.amber]    — amber glow action (stage / warning)
///  * [NeonButtonVariant.green]    — green glow action (commit / success)
///  * [NeonButtonVariant.danger]   — red outline action (delete / abort)
enum NeonButtonVariant { primary, ghost, amber, green, danger }

/// The workbench's signature glowing button (`Run Optimization`,
/// `Export DXF`, `Store Datum`…).
class NeonButton extends StatelessWidget {
  const NeonButton({
    super.key,
    required this.label,
    this.icon,
    this.variant = NeonButtonVariant.ghost,
    this.onPressed,
    this.dense = false,
    this.expanded = false,
    this.selected = false,
    this.tooltip,
    this.fontStyle,
  });

  final String label;
  final IconData? icon;
  final NeonButtonVariant variant;
  final VoidCallback? onPressed;
  final bool dense;
  final bool expanded;
  final bool selected;
  final String? tooltip;
  final TextStyle? fontStyle;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    final style = _resolve(context);
    final textStyle =
        fontStyle ??
        switch (variant) {
          NeonButtonVariant.primary => type.mono12Bold,
          _ => type.mono10Bold,
        };

    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(radii.xs),
        hoverColor: style.hoverOverlay,
        highlightColor: style.hoverOverlay,
        child: Ink(
          decoration: BoxDecoration(
            color: style.background,
            borderRadius: BorderRadius.circular(radii.xs),
            border: style.border,
            boxShadow: style.shadows,
          ),
          padding: dense
              ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: style.foreground),
                const SizedBox(width: 6), // space-x-1.5
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle.copyWith(color: style.foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final wrapped = expanded
        ? SizedBox(width: double.infinity, child: button)
        : button;

    return tooltip == null
        ? wrapped
        : Tooltip(message: tooltip!, child: wrapped);
  }

  _NeonButtonStyle _resolve(BuildContext context) {
    final shadows = context.shadows;
    final borders = context.borders;

    switch (variant) {
      case NeonButtonVariant.primary:
        return _NeonButtonStyle(
          background: selected
              ? AppPalette.primaryFixedDim
              : AppPalette.primaryContainer,
          foreground: AppPalette.onCyan,
          border: null,
          shadows: shadows.cyanBtn,
          hoverOverlay: AppPalette.a(AppPalette.primaryFixedDim, 0.85),
        );
      case NeonButtonVariant.ghost:
        return _NeonButtonStyle(
          background: selected ? AppPalette.surfaceContainer : null,
          foreground: selected
              ? AppPalette.primaryContainer
              : AppPalette.outline,
          border: selected
              ? borders.status1(AppPalette.primaryContainer, opacity: 0.4)
              : borders.glass,
          shadows: const [],
          hoverOverlay: AppPalette.surfaceContainer,
        );
      case NeonButtonVariant.amber:
        return _NeonButtonStyle(
          background: AppPalette.statusWarning,
          foreground: AppPalette.onCyan,
          border: null,
          shadows: glowAmber,
          hoverOverlay: AppPalette.a(AppPalette.statusWarning, 0.85),
        );
      case NeonButtonVariant.green:
        return _NeonButtonStyle(
          background: AppPalette.statusAvailable,
          foreground: AppPalette.onCyan,
          border: null,
          shadows: glowGreen,
          hoverOverlay: AppPalette.a(AppPalette.statusAvailable, 0.85),
        );
      case NeonButtonVariant.danger:
        return _NeonButtonStyle(
          background: null,
          foreground: AppPalette.statusOccupied,
          border: borders.status1(AppPalette.statusOccupied, opacity: 0.5),
          shadows: const [],
          hoverOverlay: AppPalette.a(AppPalette.statusOccupied, 0.12),
        );
    }
  }

  static final List<BoxShadow> glowAmber = AppShadows.glow(
    AppPalette.statusWarning,
    12,
  );

  static final List<BoxShadow> glowGreen = AppShadows.glow(
    AppPalette.statusAvailable,
    12,
  );
}

class _NeonButtonStyle {
  const _NeonButtonStyle({
    required this.background,
    required this.foreground,
    required this.border,
    required this.shadows,
    required this.hoverOverlay,
  });

  final Color? background;
  final Color foreground;
  final BoxBorder? border;
  final List<BoxShadow> shadows;
  final Color hoverOverlay;
}

/// Small ghost/pill button used for inline actions (`PT A`, chips…).
class TextActionButton extends StatelessWidget {
  const TextActionButton({
    super.key,
    required this.label,
    this.onPressed,
    this.accent = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(radii.xs),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          label,
          style: type.mono10Bold.copyWith(
            color: accent ? AppPalette.primaryContainer : AppPalette.outline,
          ),
        ),
      ),
    );
  }
}
