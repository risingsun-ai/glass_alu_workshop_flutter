import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:glass_alu_workshop_flutter/theme/app_icon_spec.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

import 'controls.dart';
import 'glass_panel.dart';
import 'status_dot.dart';

/// Telemetry KPI tile — `p-2.5 rounded-lg bg-[#121216] border border-glass-stroke
/// shadow-sm` with a 10px outline label + icon, bold value, and unit.
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    this.unit = '',
    this.icon,
    this.tone = StatusTone.cyan,
    this.valueColor,
  });

  final String label;
  final String value;
  final String unit;
  final IconData? icon;
  final StatusTone tone;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final accent = valueColor ?? tone.color;

    return GlassPanel(
      type: GlassPanelType.flat,
      padding: const EdgeInsets.all(10), // p-2.5
      shadows: context.shadows.sm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: type.sans10Medium.copyWith(color: AppPalette.outline),
                ),
              ),
              if (icon != null)
                Icon(
                  icon,
                  size: 13,
                  color: tone.color,
                  fill: context.icons.fill,
                  weight: context.icons.weight,
                  grade: context.icons.grade,
                  opticalSize: context.icons.opticalSize,
                ),
            ],
          ),
          const SizedBox(height: 4), // mt-1
          RichText(
            text: TextSpan(
              text: value,
              style: type.sans14Bold.copyWith(color: AppPalette.onSurface),
              children: [
                TextSpan(
                  text: ' $unit',
                  style: type.mono10.copyWith(color: accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Label + value + hairline row used in stat lists
/// (`flex items-center justify-between text-[11px]`).
class StatRow extends StatelessWidget {
  const StatRow({
    super.key,
    required this.label,
    required this.value,
    this.labelColor,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? labelColor;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: (bold ? type.sans11Bold : type.sans11).copyWith(
              color: labelColor ?? AppPalette.outline,
            ),
          ),
          Text(
            value,
            style: (bold ? type.mono11Bold : type.mono11).copyWith(
              color: valueColor ?? AppPalette.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// The G-code FIFO terminal block —
/// `rounded-lg border border-glass-stroke bg-[#08080a] p-2.5 shadow-inner`.
class TerminalBlock extends StatelessWidget {
  const TerminalBlock({
    super.key,
    required this.header,
    required this.statusLabel,
    required this.lines,
    this.live = true,
  });

  final String header;
  final String statusLabel;
  final List<TerminalLineData> lines;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return Container(
      padding: const EdgeInsets.all(10), // p-2.5
      decoration: BoxDecoration(
        color: AppPalette.terminalBg,
        borderRadius: BorderRadius.circular(context.radii.lg),
        border: Border.all(color: AppPalette.glassStroke),
        boxShadow: context.shadows.inner,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Container(
            padding: const EdgeInsets.only(bottom: 6), // pb-1.5
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppPalette.glassStroke)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    children: [
                      Icon(
                        Symbols.code,
                        size: 13,
                        color: AppPalette.primaryContainer,
                        fill: context.icons.fill,
                        weight: context.icons.weight,
                        grade: context.icons.grade,
                        opticalSize: context.icons.opticalSize,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          header,
                          overflow: TextOverflow.ellipsis,
                          style: type.mono10BoldWider.copyWith(
                            color: AppPalette.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (live) ...[
                      StatusDot(
                        tone: StatusTone.available,
                        size: 6,
                        pulse: true,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      statusLabel,
                      style: type.mono9Bold.copyWith(
                        color: AppPalette.statusAvailable,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final line in lines) TerminalLine(data: line),
        ],
      ),
    );
  }
}

/// One G-code line (`text-[9px] font-mono` with command + params + comment),
/// left-aligned and wrapping cleanly without horizontal overflow.
class TerminalLine extends StatelessWidget {
  const TerminalLine({super.key, required this.data});

  final TerminalLineData data;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final activeBg = data.isActive
        ? AppPalette.a(AppPalette.primaryContainer, 0.16)
        : Colors.transparent;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 2),
      padding: EdgeInsets.symmetric(
        horizontal: data.isActive ? 6 : 0,
        vertical: data.isActive ? 3 : 1,
      ),
      decoration: BoxDecoration(
        color: activeBg,
        borderRadius: BorderRadius.circular(2),
        border: data.isActive
            ? const Border(
                left: BorderSide(color: AppPalette.primaryContainer, width: 2),
              )
            : null,
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: data.command,
              style: type.mono9Bold.copyWith(
                color: data.isActive
                    ? AppPalette.primaryContainer
                    : (data.commandColor ?? AppPalette.onSurface),
              ),
            ),
            if (data.params.isNotEmpty)
              TextSpan(
                text: ' ${data.params}',
                style: type.mono9.copyWith(
                  color: data.isActive
                      ? AppPalette.onSurface
                      : AppPalette.onSurfaceVariant,
                ),
              ),
            if (data.comment != null && data.comment!.isNotEmpty)
              TextSpan(
                text: ' ${data.comment!}',
                style: type.mono9.copyWith(
                  color: data.isActive
                      ? AppPalette.primaryContainer
                      : AppPalette.outline,
                ),
              ),
          ],
        ),
        textAlign: TextAlign.left,
        softWrap: true,
      ),
    );
  }
}

/// Data for a [TerminalLine].
class TerminalLineData {
  const TerminalLineData({
    required this.command,
    required this.params,
    this.comment,
    this.commandColor,
    this.isActive = false,
  });

  final String command;
  final String params;
  final String? comment;
  final Color? commandColor;
  final bool isActive;
}

/// Gauge-style horizontal meter with label + value + track
/// (Diamond Wheel Wear card).
class WearMeter extends StatelessWidget {
  const WearMeter({
    super.key,
    required this.label,
    required this.valueText,
    required this.fraction,
    this.tint,
  });

  final String label;
  final String valueText;
  final double fraction;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final color = tint ?? AppPalette.statusWarning;

    return GlassPanel(
      type: GlassPanelType.flat,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: type.sans11.copyWith(color: AppPalette.outline),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  valueText,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: type.mono11Bold.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          NeonProgressBar(value: fraction, tint: color, height: 6),
        ],
      ),
    );
  }
}
