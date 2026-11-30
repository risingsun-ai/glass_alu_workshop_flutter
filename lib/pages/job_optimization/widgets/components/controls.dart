import 'package:flutter/material.dart';

import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Thin neon range slider mirroring the source's native `input[type=range]`
/// with `accent-[#00f0ff]` and `h-1.5 bg-[#202026] rounded-lg` track:
/// `volSlider`, `kerfSlider`, zoom slider.
class NeonSlider extends StatelessWidget {
  const NeonSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.divisions,
    this.tint,
    this.showValue = false,
    this.valueSuffix,
    this.height = 6, // h-1.5
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final Color? tint;
  final bool showValue;
  final String? valueSuffix;
  final double height;

  @override
  Widget build(BuildContext context) {
    final accent = tint ?? AppPalette.primaryContainer;
    final type = context.type;

    final slider = SliderTheme(
      data: SliderThemeData(
        trackHeight: height,
        activeTrackColor: accent,
        inactiveTrackColor: AppPalette.sliderTrackBg,
        thumbColor: accent,
        overlayColor: AppPalette.a(accent, 0.15),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
        trackShape: const RoundedRectSliderTrackShape(),
        rangeTrackShape: const RectangularRangeSliderTrackShape(),
      ),
      child: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
      ),
    );

    if (!showValue) return slider;

    return Row(
      children: [
        Expanded(child: slider),
        const SizedBox(width: 8),
        SizedBox(
          width: 56,
          child: Text(
            '${_fmt(value)}${valueSuffix ?? ''}',
            textAlign: TextAlign.right,
            style: type.mono10Bold.copyWith(color: AppPalette.primary),
          ),
        ),
      ],
    );
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}

/// Horizontal progress/level bar — `bg-[#1e1e24] h-1.5 rounded-full` track
/// with a glowing fill (solver progress, tool wear, fill levels).
class NeonProgressBar extends StatelessWidget {
  const NeonProgressBar({
    super.key,
    required this.value,
    this.height = 6, // h-1.5
    this.tint,
    this.glow = true,
    this.trackColor,
    this.radius = 999,
    this.duration,
  });

  /// 0..1
  final double value;
  final double height;
  final Color? tint;
  final bool glow;
  final Color? trackColor;
  final double radius;
  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    final color = tint ?? AppPalette.primaryContainer;
    final clamped = value.clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite
            ? clamped * constraints.maxWidth
            : 0.0;
        return Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: trackColor ?? AppPalette.trackBg,
            borderRadius: BorderRadius.circular(radius),
          ),
          clipBehavior: Clip.antiAlias,
          child: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedContainer(
              duration: duration ?? const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              width: w,
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(radius),
                boxShadow: glow
                    ? [BoxShadow(color: color, blurRadius: 6)]
                    : const [],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Checkbox with neon glow — `accent-[#00f0ff]` + custom square shape
/// (`rounded` 2px, glass stroke border, cyan fill when checked).
class GlowCheckbox extends StatelessWidget {
  const GlowCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.tristate = false,
    this.size = 14,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final bool tristate;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radii = context.radii;

    return SizedBox(
      width: size,
      height: size,
      child: Checkbox(
        value: value,
        tristate: tristate,
        onChanged: onChanged,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        side: const BorderSide(color: AppPalette.glassStroke, width: 1),
        shape: RoundedRectangleBorder(borderRadius: radii.xsBorder),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppPalette.primaryContainer
              : AppPalette.surfaceContainer,
        ),
        checkColor: AppPalette.onCyan,
      ),
    );
  }
}

/// Labeled checkbox row (`flex items-center gap-1.5 text-[10px] font-mono`).
class GlowCheckTile extends StatelessWidget {
  const GlowCheckTile({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
    this.tone,
  });

  final String label;
  final bool value;
  final ValueChanged<bool?>? onChanged;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final color = tone ?? AppPalette.onSurface;

    return InkWell(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      borderRadius: BorderRadius.circular(2),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlowCheckbox(value: value, onChanged: onChanged),
            const SizedBox(width: 6),
            Text(label, style: type.mono10.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
