import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Selectable ledger card matching `DESIGNS/Sales-Quotes-*.html`,
/// `Sales-Orders-*.html`, and `Customer-Invoices-*.html`:
/// left glowing accent bar, primary monospace ID, badge, subtitle, right metric,
/// and optional footer strip.
class ObsidianSelectableCard extends StatelessWidget {
  const ObsidianSelectableCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.trailingPrimary,
    this.trailingSecondary,
    this.footerLeft,
    this.footerRight,
    this.accentColor = AppPalette.primaryContainer,
    this.selected = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget badge;
  final String trailingPrimary;
  final String? trailingSecondary;
  final String? footerLeft;
  final String? footerRight;
  final Color accentColor;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            color: selected
                ? AppPalette.a(AppPalette.surfaceContainerHigh, 0.9)
                : AppPalette.glassFill,
            borderRadius: radii.defaultBorder,
            border: Border.all(
              color: selected
                  ? AppPalette.a(accentColor, 0.85)
                  : AppPalette.glassStroke,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppPalette.a(accentColor, 0.35),
                      blurRadius: 12,
                    ),
                    BoxShadow(
                      color: AppPalette.a(accentColor, 0.15),
                      blurRadius: 6,
                      blurStyle: BlurStyle.inner,
                    ),
                  ]
                : const [],
          ),
          clipBehavior: Clip.antiAlias,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 3.5,
                  color: selected ? accentColor : Colors.transparent,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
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
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          title,
                                          overflow: TextOverflow.ellipsis,
                                          style: type.mono12Bold.copyWith(
                                            color: selected
                                                ? accentColor
                                                : AppPalette.onSurface,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      badge,
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    subtitle,
                                    overflow: TextOverflow.ellipsis,
                                    style: type.sans12.copyWith(
                                      color: AppPalette.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  trailingPrimary,
                                  style: type.mono12Bold.copyWith(
                                    color: AppPalette.onSurface,
                                  ),
                                ),
                                if (trailingSecondary != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    trailingSecondary!,
                                    style: type.mono10.copyWith(
                                      color: AppPalette.outline,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                        if (footerLeft != null || footerRight != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.a(
                                AppPalette.surfaceContainer,
                                0.65,
                              ),
                              borderRadius: radii.xsBorder,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (footerLeft != null)
                                  Flexible(
                                    child: Text(
                                      footerLeft!,
                                      overflow: TextOverflow.ellipsis,
                                      style: type.mono9.copyWith(
                                        color: AppPalette.outline,
                                      ),
                                    ),
                                  ),
                                if (footerRight != null)
                                  Text(
                                    footerRight!,
                                    style: type.mono9Bold.copyWith(
                                      color: accentColor,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
