import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Horizontal ratio progress bar styled with Obsidian Neon telemetry tokens.
class MetricRatioBar extends StatelessWidget {
  const MetricRatioBar({
    super.key,
    required this.label,
    required this.trailingText,
    required this.ratio,
    required this.barColor,
  });

  final String label;
  final String trailingText;
  final double ratio;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final clamped = ratio.clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: type.sans14.copyWith(
                    color: AppPalette.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                trailingText,
                style: type.mono11Bold.copyWith(color: barColor),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: clamped,
              minHeight: 6,
              backgroundColor: AppPalette.trackBg,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact Obsidian Neon telemetry pod for SLA stage cycle hours & WIP counts.
class StageCycleChip extends StatelessWidget {
  const StageCycleChip({
    super.key,
    required this.label,
    required this.value,
    this.accentColor = AppPalette.primaryContainer,
  });

  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return GlassPanel(
      type: GlassPanelType.flat,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: type.mono10Bold.copyWith(color: AppPalette.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: type.mono16BoldTight.copyWith(color: accentColor),
          ),
        ],
      ),
    );
  }
}

/// Standardized RBAC-locked notice banner for Supervisor+ gated report sections.
class RbacLockedNotice extends StatelessWidget {
  const RbacLockedNotice({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return GlassPanel(
      type: GlassPanelType.flat,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            color: AppPalette.secondary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: type.sans14.copyWith(color: AppPalette.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stitch-aligned leading cell matching `material_catalog_page.dart`:
/// 4px semantic accent bar + mono primary code + inline surface micro-tag pill
/// + sans13 bold title.
class MatrixLeadingCell extends StatelessWidget {
  const MatrixLeadingCell({
    super.key,
    required this.accentColor,
    required this.code,
    required this.tag,
    required this.title,
  });

  final Color accentColor;
  final String code;
  final String tag;
  final String title;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 4,
          height: 40,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    code,
                    style: type.mono12Bold.copyWith(color: AppPalette.primary),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      tag,
                      style: type.mono9Bold.copyWith(color: accentColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                title,
                style: type.sans13.copyWith(
                  color: AppPalette.onSurface,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Stitch-aligned 2-line telemetry cell matching `material_catalog_page.dart`.
class MatrixMetricCell extends StatelessWidget {
  const MatrixMetricCell({
    super.key,
    required this.primary,
    required this.secondary,
    this.primaryColor = AppPalette.primary,
  });

  final String primary;
  final String secondary;
  final Color primaryColor;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          primary,
          style: type.mono12Bold.copyWith(color: primaryColor),
        ),
        const SizedBox(height: 2),
        Text(
          secondary,
          style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Adaptive mobile card matching the `material_catalog_page.dart` row design:
/// `surfaceContainerLow` card + `4px` semantic accent bar + inline micro-tag +
/// trailing value column.
class MatrixMobileCard extends StatelessWidget {
  const MatrixMobileCard({
    super.key,
    required this.accentColor,
    required this.code,
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.trailingPrimary,
    required this.trailingSecondary,
    this.trailingColor = AppPalette.statusAvailable,
  });

  final Color accentColor;
  final String code;
  final String tag;
  final String title;
  final String subtitle;
  final String trailingPrimary;
  final String trailingSecondary;
  final Color trailingColor;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 44,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      code,
                      style: type.mono12Bold.copyWith(color: AppPalette.primary),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceContainer,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        tag,
                        style: type.mono9Bold.copyWith(color: accentColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: type.sans13.copyWith(
                    color: AppPalette.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                trailingPrimary,
                style: type.mono12Bold.copyWith(color: trailingColor),
              ),
              const SizedBox(height: 2),
              Text(
                trailingSecondary,
                style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
