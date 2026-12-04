import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:go_router/go_router.dart';

class _ProcNavItem {
  const _ProcNavItem({
    required this.route,
    required this.label,
    required this.icon,
  });
  final String route;
  final String label;
  final IconData icon;
}

/// Stitch-exact sub-navigation pill bar (`stitch_procurement.html` / `stitch_cash_carry.html`).
class ProcurementSubnavBar extends StatelessWidget {
  const ProcurementSubnavBar({super.key, required this.currentRoute});

  final String currentRoute;

  List<_ProcNavItem> _items(AppLocalizations l10n) => [
        _ProcNavItem(
          route: '/procurement',
          label: l10n.procTabPurchaseOrders,
          icon: Icons.description_outlined,
        ),
        _ProcNavItem(
          route: '/procurement/grn/receive',
          label: l10n.procTabGrnDock,
          icon: Icons.local_shipping_outlined,
        ),
        _ProcNavItem(
          route: '/procurement/cash-and-carry',
          label: l10n.procTabCashCarry,
          icon: Icons.bolt,
        ),
        _ProcNavItem(
          route: '/procurement/suppliers',
          label: l10n.procTabSuppliers,
          icon: Icons.storefront_outlined,
        ),
        _ProcNavItem(
          route: '/procurement/invoices',
          label: l10n.procTabApInvoices,
          icon: Icons.account_balance_wallet_outlined,
        ),
      ];

  bool _isActive(String itemRoute) {
    if (itemRoute == '/procurement') {
      return currentRoute == '/procurement' ||
          currentRoute.startsWith('/procurement/orders');
    }
    return currentRoute.startsWith(itemRoute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
          children: _items(l10n).map((item) {
            final active = _isActive(item.route);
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
