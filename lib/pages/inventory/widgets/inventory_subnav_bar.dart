import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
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

/// Stitch-exact sub-navigation pill bar (`stitch_stock.html`).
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

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _items.map((item) {
            final active = currentRoute.startsWith(item.route);
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: active ? null : () => context.go(item.route),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: active
                        ? AppPalette.primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: AppPalette.a(
                                AppPalette.primaryContainer,
                                0.38,
                              ),
                              blurRadius: 14,
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.icon,
                        size: 17,
                        color: active
                            ? AppPalette.onPrimaryContainer
                            : AppPalette.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.label,
                        style: type.mono12.copyWith(
                          color: active
                              ? AppPalette.onPrimaryFixed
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
