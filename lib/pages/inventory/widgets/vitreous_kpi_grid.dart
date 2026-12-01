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
    this.footerRightColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final String footerLeft;
  final String footerRight;
  final Color? footerRightColor;
}

/// Stitch-exact 4-column KPI strip (`stitch_stock.html` / `stitch_procurement.html`):
/// `p-5` (`20px`), `bg-surface-container/90` (`#201F21`), `34px` bold mono metric,
/// `36x36` `surfaceContainerHigh` (`#2A2A2C`) icon badge, and footer telemetry row.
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
        const gap = 18.0;
        final cardWidth =
            (constraints.maxWidth - gap * (cols - 1)) / cols;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: items.map((item) {
            return Container(
              width: cardWidth,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppPalette.a(AppPalette.surfaceContainer, 0.92),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppPalette.a(item.accentColor, 0.18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.32),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.label.toUpperCase(),
                              style: type.mono11.copyWith(
                                color: AppPalette.onSurfaceVariant,
                                letterSpacing: 1.0,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.value,
                              style: type.mono16BoldTight.copyWith(
                                fontSize: 34,
                                color: item.accentColor,
                                height: 1.05,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppPalette.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppPalette.a(item.accentColor, 0.25),
                          ),
                        ),
                        child: Icon(
                          item.icon,
                          size: 20,
                          color: item.accentColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.only(top: 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: AppPalette.glassStroke),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.footerLeft,
                            style: type.sans12.copyWith(
                              color: AppPalette.onSurfaceVariant,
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
                            color: AppPalette.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.footerRight,
                            style: type.mono10Bold.copyWith(
                              color: item.footerRightColor ?? item.accentColor,
                            ),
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
