import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Visual indicator style rendered inside [VitreousKpiItem].
enum VitreousKpiVisual { progressBar, donutRing, pieChart }

/// A single weighted slice for [VitreousKpiVisual.donutRing] or [VitreousKpiVisual.pieChart].
class VitreousKpiSlice {
  const VitreousKpiSlice({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

class VitreousKpiItem {
  const VitreousKpiItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.footerLeft,
    required this.footerRight,
    this.unit = '',
    this.progress = 0.72,
    this.footerRightColor,
    this.visual = VitreousKpiVisual.progressBar,
    this.slices,
  });

  final String label;
  final String value;
  final String unit;
  final double progress;
  final IconData icon;
  final Color accentColor;
  final String footerLeft;
  final String footerRight;
  final Color? footerRightColor;
  final VitreousKpiVisual visual;
  final List<VitreousKpiSlice>? slices;
}

/// Exact Stitch KPI Metric Card design from `Sheet Inventory & Offcuts` (`02cbf83160e74e41a0139998c9b7a99f`):
/// `bg-surface-container-low` (`#1C1B1D`), `p-5` (`20px`), `rounded-xl` (`12px`),
/// watermark background icon at bottom-right (`opacity 0.09`), top-right pill badge,
/// `36px` bold metric + unit, subtitle, and `4px` (`h-1`) bottom progress bar
/// or an optional Pie / Donut chart visual.
class VitreousKpiGrid extends StatelessWidget {
  const VitreousKpiGrid({super.key, required this.items});

  final List<VitreousKpiItem> items;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 960
            ? items.length.clamp(1, 4)
            : constraints.maxWidth >= 540
                ? 2
                : 1;
        const gap = 16.0;
        final cardWidth =
            (constraints.maxWidth - gap * (cols - 1)) / cols;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: items.map((item) {
            final hasChart = item.visual != VitreousKpiVisual.progressBar;
            return Container(
              width: cardWidth,
              decoration: BoxDecoration(
                color: AppPalette.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppPalette.glassStroke),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  // Watermark Icon (`-right-4 -bottom-4 opacity-10`)
                  Positioned(
                    right: -12,
                    bottom: -14,
                    child: Icon(
                      item.icon,
                      size: 88,
                      color: AppPalette.a(item.accentColor, 0.09),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.label.toUpperCase(),
                                style: type.mono11Bold.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                  letterSpacing: 1.0,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppPalette.a(
                                  item.footerRightColor ?? item.accentColor,
                                  0.12,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.footerRight,
                                style: type.mono10Bold.copyWith(
                                  color:
                                      item.footerRightColor ?? item.accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          item.value,
                                          style:
                                              type.mono16BoldTight.copyWith(
                                            fontSize: 32,
                                            color: item.accentColor,
                                            height: 1.05,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (item.unit.isNotEmpty) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          item.unit,
                                          style: type.mono11.copyWith(
                                            color: AppPalette.outline,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.footerLeft,
                                    style: type.sans12.copyWith(
                                      color: AppPalette.onSurfaceVariant,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (hasChart) ...[
                              const SizedBox(width: 12),
                              SizedBox(
                                width: 52,
                                height: 52,
                                child: CustomPaint(
                                  painter: _KpiPiePainter(
                                    isDonut:
                                        item.visual == VitreousKpiVisual.donutRing,
                                    progress: item.progress,
                                    accentColor: item.accentColor,
                                    slices: item.slices,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (hasChart &&
                            item.slices != null &&
                            item.slices!.isNotEmpty)
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            children: [
                              for (final s in item.slices!)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: s.color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      s.label,
                                      style: type.mono9.copyWith(
                                        color: AppPalette.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          )
                        else
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: item.progress.clamp(0.0, 1.0),
                              minHeight: 4,
                              backgroundColor:
                                  AppPalette.surfaceContainerHighest,
                              valueColor:
                                  AlwaysStoppedAnimation(item.accentColor),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _KpiPiePainter extends CustomPainter {
  const _KpiPiePainter({
    required this.isDonut,
    required this.progress,
    required this.accentColor,
    this.slices,
  });

  final bool isDonut;
  final double progress;
  final Color accentColor;
  final List<VitreousKpiSlice>? slices;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius - 2);

    final bgPaint = Paint()
      ..color = AppPalette.surfaceContainerHighest
      ..style = isDonut ? PaintingStyle.stroke : PaintingStyle.fill
      ..strokeWidth = 7;

    if (isDonut) {
      canvas.drawCircle(center, radius - 4, bgPaint);
    } else {
      canvas.drawCircle(center, radius - 2, bgPaint);
    }

    final effectiveSlices = (slices != null && slices!.isNotEmpty)
        ? slices!
        : [
            VitreousKpiSlice(
              label: 'Active',
              value: progress.clamp(0.0, 1.0),
              color: accentColor,
            ),
            VitreousKpiSlice(
              label: 'Rest',
              value: (1.0 - progress.clamp(0.0, 1.0)),
              color: Colors.transparent,
            ),
          ];

    final total = effectiveSlices.fold<double>(
      0.0,
      (sum, s) => sum + (s.value > 0 ? s.value : 0.0),
    );
    if (total <= 0) return;

    var startAngle = -math.pi / 2;
    for (final s in effectiveSlices) {
      if (s.value <= 0) continue;
      final sweep = (s.value / total) * math.pi * 2;
      if (s.color != Colors.transparent) {
        final paint = Paint()
          ..color = s.color
          ..style = isDonut ? PaintingStyle.stroke : PaintingStyle.fill
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.butt;

        if (isDonut) {
          final donutRect = Rect.fromCircle(center: center, radius: radius - 4);
          canvas.drawArc(donutRect, startAngle, sweep, false, paint);
        } else {
          canvas.drawArc(rect, startAngle, sweep, true, paint);
        }
      }
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _KpiPiePainter oldDelegate) =>
      oldDelegate.isDonut != isDonut ||
      oldDelegate.progress != progress ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.slices != slices;
}
