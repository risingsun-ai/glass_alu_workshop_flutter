import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

class ObsidianRbacPill {
  const ObsidianRbacPill({
    required this.label,
    this.color = AppPalette.statusAvailable,
    this.showDot = true,
  });

  final String label;
  final Color color;
  final bool showDot;
}

class ObsidianTabItem {
  const ObsidianTabItem({
    required this.label,
    this.count,
    this.icon,
  });

  final String label;
  final int? count;
  final IconData? icon;
}

/// Reusable Stitch-aligned page header with breadcrumb trail, RBAC scope pills,
/// title, action buttons, and optional pill tab switcher.
class ObsidianPageHeader extends StatelessWidget {
  const ObsidianPageHeader({
    super.key,
    required this.breadcrumb,
    required this.title,
    this.subtitle,
    this.rbacPills = const [],
    this.actions = const [],
    this.tabs = const [],
    this.selectedTabIndex = 0,
    this.onTabChanged,
  });

  final String breadcrumb;
  final String title;
  final String? subtitle;
  final List<ObsidianRbacPill> rbacPills;
  final List<Widget> actions;
  final List<ObsidianTabItem> tabs;
  final int selectedTabIndex;
  final ValueChanged<int>? onTabChanged;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 10,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  breadcrumb.toUpperCase(),
                  style: type.mono10BoldWider.copyWith(
                    color: AppPalette.outline,
                    letterSpacing: 1.1,
                  ),
                ),
                if (rbacPills.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final p in rbacPills)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.a(p.color, 0.1),
                            borderRadius: radii.defaultBorder,
                            border: Border.all(
                              color: AppPalette.a(p.color, 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (p.showDot) ...[
                                StatusDot(
                                  tone: p.color == AppPalette.secondary ||
                                          p.color == AppPalette.secondaryViolet
                                      ? StatusTone.warning
                                      : StatusTone.available,
                                  size: 5,
                                ),
                                const SizedBox(width: 5),
                              ],
                              Text(
                                p.label,
                                style: type.mono9Bold.copyWith(color: p.color),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  title,
                  style: ObsidianNeonTextStyles.headingMedium.copyWith(
                    color: AppPalette.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: type.sans12.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
            if (actions.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: actions,
              ),
          ],
        ),
        if (tabs.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppPalette.surfaceContainerLowest,
              borderRadius: radii.defaultBorder,
              border: Border.all(color: AppPalette.glassStroke),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < tabs.length; i++) ...[
                    _TabPill(
                      item: tabs[i],
                      selected: i == selectedTabIndex,
                      onTap: () => onTabChanged?.call(i),
                    ),
                    if (i < tabs.length - 1) const SizedBox(width: 4),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ObsidianTabItem item;
  final bool selected;
  final VoidCallback onTap;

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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? AppPalette.a(AppPalette.primaryContainer, 0.16)
                : Colors.transparent,
            borderRadius: radii.defaultBorder,
            border: Border.all(
              color: selected
                  ? AppPalette.a(AppPalette.primaryContainer, 0.7)
                  : Colors.transparent,
            ),
            boxShadow: selected
                ? AppShadows.glow(AppPalette.primaryContainer, 10, opacity: 0.18)
                : const [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.icon != null) ...[
                Icon(
                  item.icon,
                  size: 14,
                  color: selected
                      ? AppPalette.primaryContainer
                      : AppPalette.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                item.label,
                style: type.mono11Bold.copyWith(
                  color: selected
                      ? AppPalette.primaryContainer
                      : AppPalette.onSurfaceVariant,
                ),
              ),
              if (item.count != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppPalette.primaryContainer
                        : AppPalette.surfaceContainerHigh,
                    borderRadius: radii.smBorder,
                  ),
                  child: Text(
                    '${item.count}',
                    style: type.mono9Bold.copyWith(
                      color: selected
                          ? AppPalette.onPrimary
                          : AppPalette.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
