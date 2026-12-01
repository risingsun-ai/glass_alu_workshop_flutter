import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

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
}

/// Exact Stitch KPI Metric Card design from `Sheet Inventory & Offcuts` (`02cbf83160e74e41a0139998c9b7a99f`):
/// `bg-surface-container-low` (`#1C1B1D`), `p-5` (`20px`), `rounded-xl` (`12px`),
/// watermark background icon at bottom-right (`opacity 0.09`), top-right pill badge,
/// `36px` bold metric + unit, subtitle, and `4px` (`h-1`) bottom progress bar.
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
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Flexible(
                              child: Text(
                                item.value,
                                style: type.mono16BoldTight.copyWith(
                                  fontSize: 36,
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
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: item.progress.clamp(0.0, 1.0),
                            minHeight: 4,
                            backgroundColor: AppPalette.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation(item.accentColor),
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
