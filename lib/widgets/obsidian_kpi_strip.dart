import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/metric_card.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

export 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/metric_card.dart';

/// Responsive top KPI bento strip used across Sales, Orders, Invoices,
/// Inventory, Procurement, and Reports cockpits.
class ObsidianKpiStrip extends StatelessWidget {
  const ObsidianKpiStrip({
    super.key,
    this.cards = const [],
    this.tiles = const [],
  });

  final List<MetricCard> cards;
  final List<ObsidianKpiTile> tiles;

  @override
  Widget build(BuildContext context) {
    final items = tiles.isNotEmpty ? tiles : cards;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 1100
            ? items.length.clamp(1, 5)
            : (w >= 700 ? 2 : 1);
        final cardWidth = ((w - (cols - 1) * 10) / cols).clamp(160.0, 460.0);

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in items) SizedBox(width: cardWidth, child: item),
          ],
        );
      },
    );
  }
}

/// Stitch-aligned Hero KPI card matching screen `795f7f310cfc482cbb3322389b376a61`
/// (mono eyebrow + icon/pill, bold tabular figure, micro metadata row & optional floor bar).
class ObsidianKpiTile extends StatelessWidget {
  const ObsidianKpiTile({
    super.key,
    required this.eyebrow,
    required this.value,
    this.subtitle,
    this.metaRight,
    this.badge,
    this.accentColor = AppPalette.primaryContainer,
    this.valueColor,
    this.progress,
    this.icon,
    this.highlighted = false,
  });

  final String eyebrow;
  final String value;
  final String? subtitle;
  final String? metaRight;
  final String? badge;
  final Color accentColor;
  final Color? valueColor;
  final double? progress;
  final IconData? icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlighted
            ? AppPalette.a(accentColor, 0.08)
            : AppPalette.glassFill,
        borderRadius: radii.defaultBorder,
        border: Border.all(
          color: highlighted
              ? AppPalette.a(accentColor, 0.55)
              : AppPalette.glassStroke,
        ),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: AppPalette.a(accentColor, 0.16),
                  blurRadius: 12,
                ),
              ]
            : const [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  eyebrow.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: type.mono9Bold.copyWith(
                    color: highlighted ? accentColor : AppPalette.outline,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              if (badge != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppPalette.a(accentColor, 0.14),
                    borderRadius: radii.smBorder,
                    border: Border.all(
                      color: AppPalette.a(accentColor, 0.4),
                    ),
                  ),
                  child: Text(
                    badge!,
                    style: type.mono8Bold.copyWith(color: accentColor),
                  ),
                )
              else if (icon != null)
                Icon(icon, size: 15, color: accentColor),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: ObsidianNeonTextStyles.displaySmall.copyWith(
              color: valueColor ?? AppPalette.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: radii.fullBorder,
              child: LinearProgressIndicator(
                value: progress!.clamp(0.0, 1.0),
                minHeight: 3,
                color: accentColor,
                backgroundColor: AppPalette.trackBg,
              ),
            ),
          ],
          if (subtitle != null || metaRight != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (subtitle != null)
                  Flexible(
                    child: Text(
                      subtitle!,
                      overflow: TextOverflow.ellipsis,
                      style: type.mono9.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (metaRight != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    metaRight!,
                    style: type.mono9Bold.copyWith(color: accentColor),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Reusable Stitch-aligned glass section container with optional title & badge.
class ObsidianSectionCard extends StatelessWidget {
  const ObsidianSectionCard({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.all(14),
    this.borderColor,
  });

  final Widget child;
  final String? title;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppPalette.glassFill,
        borderRadius: radii.defaultBorder,
        border: Border.all(color: borderColor ?? AppPalette.glassStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null || trailing != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (title != null)
                  Text(
                    title!.toUpperCase(),
                    style: type.mono10Bold.copyWith(
                      color: AppPalette.outline,
                      letterSpacing: 0.9,
                    ),
                  ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 10),
          ],
          child,
        ],
      ),
    );
  }
}
