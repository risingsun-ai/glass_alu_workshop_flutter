import 'package:flutter/material.dart';

import 'package:glass_alu_workshop_flutter/theme/app_icon_spec.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/theme/tool_button_style.dart';

/// The left tool-palette button — `tool-btn w-9 h-9 rounded` with the
/// full state machine from the source CSS (`.tool-btn-active`,
/// `.tool-btn-kerf-on`, `.tool-btn-osnap-on`, `.tool-btn-ortho-on`,
/// `.tool-btn-stage-N`) resolved through [ToolButtonState].
class IconButtonTool extends StatefulWidget {
  const IconButtonTool({
    super.key,
    required this.icon,
    required this.state,
    this.onPressed,
    this.tooltip,
    this.size = 36, // w-9 h-9
    this.iconSize = 19, // text-[19px]
    this.badge,
  });

  final IconData icon;
  final ToolButtonState state;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;

  /// Optional tiny label under the icon (source uses tooltips only, but the
  /// stage buttons show numbers).
  final String? badge;

  @override
  State<IconButtonTool> createState() => _IconButtonToolState();
}

class _IconButtonToolState extends State<IconButtonTool> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final spec = context.icons;
    final type = context.type;
    final style = ToolButtonStyle.resolve(widget.state);
    final glow = ToolButtonStyle.glowFor(widget.state);

    Color fg = style.foreground;
    Color? bg = style.background;

    if (_hovered) {
      final hoverBg = ToolButtonStyle.hoverBackground(widget.state);
      if (hoverBg != null) bg = hoverBg;
      if (widget.state == ToolButtonState.idle) {
        fg = AppPalette.primaryContainer; // hover:text-primary-container
      } else if (widget.state == ToolButtonState.activeSurface ||
          widget.state == ToolButtonState.activeWarningSurface ||
          widget.state == ToolButtonState.accentCyan) {
        fg = AppPalette.onSurface; // hover:text-white
      }
    }

    final button = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150), // transition
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: bg ?? Colors.transparent,
            borderRadius: BorderRadius.circular(2), // rounded
            boxShadow: glow,
          ),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Icon(
                widget.icon,
                size: widget.iconSize,
                color: fg,
                fill: spec.fill,
                weight: widget.state == ToolButtonState.idle
                    ? spec.weight
                    : 700, // font-bold on lit states
                grade: spec.grade,
                opticalSize: spec.opticalSize,
              ),
              if (widget.badge != null)
                Positioned(
                  right: 2,
                  bottom: 1,
                  child: Text(
                    widget.badge!,
                    style: type.mono8Bold.copyWith(color: fg),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return widget.tooltip == null
        ? button
        : Tooltip(message: widget.tooltip!, child: button);
  }
}

/// Text-labeled tool button variant used inside the top toolbar pills
/// (`px-2 py-1 rounded text-[10px] font-mono`).
class ToolPillButton extends StatelessWidget {
  const ToolPillButton({
    super.key,
    required this.label,
    this.icon,
    this.active = false,
    this.tone = ToolPillTone.cyan,
    this.onPressed,
    this.tooltip,
  });

  final String label;
  final IconData? icon;
  final bool active;
  final ToolPillTone tone;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final spec = context.icons;
    final type = context.type;

    final accent = switch (tone) {
      ToolPillTone.cyan => AppPalette.primaryContainer,
      ToolPillTone.amber => AppPalette.statusWarning,
      ToolPillTone.green => AppPalette.statusAvailable,
      ToolPillTone.neutral => AppPalette.outline,
    };

    final fg = active ? accent : AppPalette.outline;
    final bg = active ? AppPalette.a(accent, 0.12) : Colors.transparent;

    final button = InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6), // rounded-lg
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
          border: active ? Border.all(color: AppPalette.a(accent, 0.4)) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: fg,
                fill: spec.fill,
                weight: spec.weight,
                grade: spec.grade,
                opticalSize: spec.opticalSize,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: active
                  ? type.mono10Bold.copyWith(color: fg)
                  : type.mono10.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// Accent tone for [ToolPillButton].
enum ToolPillTone { cyan, amber, green, neutral }
