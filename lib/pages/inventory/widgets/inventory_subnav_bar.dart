import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:go_router/go_router.dart';

class _SubNavItem {
  const _SubNavItem({
    required this.route,
    required this.label,
    required this.icon,
  });
  final String route;
  final String label;
  final IconData icon;
}

/// Persistent glassmorphic sub-navigation bar for all Inventory & Catalog routes.
class InventorySubnavBar extends StatelessWidget {
  const InventorySubnavBar({super.key, required this.currentRoute});

  final String currentRoute;

  static const _items = [
    _SubNavItem(
      route: '/inventory/stock',
      label: 'Stock & Transfers',
      icon: Icons.inventory_2_outlined,
    ),
    _SubNavItem(
      route: '/inventory/materials',
      label: 'Material Catalog',
      icon: Icons.layers_outlined,
    ),
    _SubNavItem(
      route: '/inventory/branches',
      label: 'Branch Topology',
      icon: Icons.hub_outlined,
    ),
    _SubNavItem(
      route: '/inventory/reorder',
      label: 'Par & Reorder',
      icon: Icons.rule_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppPalette.chromePanel,
        borderRadius: radii.defaultBorder,
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _items.map((item) {
            final active = currentRoute.startsWith(item.route);
            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(radii.sm),
                onTap: active ? null : () => context.go(item.route),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? AppPalette.a(AppPalette.primaryContainer, 0.14)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(radii.sm),
                    border: Border.all(
                      color: active
                          ? AppPalette.a(AppPalette.primaryContainer, 0.6)
                          : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        size: 14,
                        color: active
                            ? AppPalette.primaryContainer
                            : AppPalette.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item.label,
                        style: type.mono11.copyWith(
                          color: active
                              ? AppPalette.primary
                              : AppPalette.onSurfaceVariant,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
