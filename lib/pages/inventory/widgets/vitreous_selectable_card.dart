import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Stitch-exact selectable master card (`stitch_procurement.html` / `stitch_stock.html`):
/// `p-5` (`18px`), `rounded-xl` (`12px`), `bg-surface-container` unselected,
/// `bg-surface-container-high` + `0 0 18px rgba(0,240,255,0.2)` glow when selected.
class VitreousSelectableCard extends StatelessWidget {
  const VitreousSelectableCard({
    super.key,
    required this.selected,
    required this.accentColor,
    required this.primaryCode,
    required this.title,
    required this.trailingValue,
    required this.statusBadge,
    this.branchPill,
    this.progressRatio,
    this.progressLeft,
    this.progressRight,
    required this.onTap,
  });

  final bool selected;
  final Color accentColor;
  final String primaryCode;
  final String title;
  final String trailingValue;
  final Widget statusBadge;
  final String? branchPill;
  final double? progressRatio;
  final String? progressLeft;
  final String? progressRight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: selected
                ? AppPalette.surfaceContainerHigh
                : AppPalette.surfaceContainer,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppPalette.a(accentColor, 0.7)
                  : AppPalette.glassStroke,
              width: selected ? 1.4 : 1.0,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppPalette.a(accentColor, 0.20),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            primaryCode,
                            style: type.mono16BoldTight.copyWith(
                              color: selected
                                  ? AppPalette.primaryContainer
                                  : AppPalette.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (branchPill != null) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppPalette.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                branchPill!,
                                overflow: TextOverflow.ellipsis,
                                style: type.mono10Bold.copyWith(
                                  color: AppPalette.primaryFixed,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  statusBadge,
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: type.sans14.copyWith(
                        color: AppPalette.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    trailingValue,
                    style: type.mono16BoldTight.copyWith(
                      color: AppPalette.primary,
                    ),
                  ),
                ],
              ),
              if (progressRatio != null || progressLeft != null) ...[
                const SizedBox(height: 12),
                if (progressLeft != null || progressRight != null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          progressLeft ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: type.mono10.copyWith(
                            color: AppPalette.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          progressRight ?? '',
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: type.mono10Bold.copyWith(
                            color: accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                if (progressRatio != null) ...[
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progressRatio!.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: AppPalette.surfaceContainerLowest,
                      valueColor: AlwaysStoppedAnimation(accentColor),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
