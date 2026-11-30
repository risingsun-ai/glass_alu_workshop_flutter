import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
import 'package:go_router/go_router.dart';

class _NavDest {
  const _NavDest({
    required this.route,
    required this.icon,
    required this.label,
    required this.minRole,
  });
  final String route;
  final IconData icon;
  final String label;
  final WorkshopRole minRole;
}

/// Role-adaptive Enterprise App Shell with persistent Branch Selector,
/// EN/AM Locale Switcher, Sync Status, and responsive NavigationRail / BottomBar.
class ObsidianScaffold extends StatelessWidget {
  const ObsidianScaffold({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  List<_NavDest> _destinationsFor(
    AppLocalizations l10n,
    AuthAuthenticated? auth,
  ) {
    final all = [
      _NavDest(
        route: '/reports/sales',
        icon: Icons.analytics_outlined,
        label: l10n.navSalesDashboard,
        minRole: WorkshopRole.viewer,
      ),
      _NavDest(
        route: '/sales/quotes',
        icon: Icons.request_quote_outlined,
        label: l10n.navSalesQuotes,
        minRole: WorkshopRole.viewer,
      ),
      _NavDest(
        route: '/sales/orders',
        icon: Icons.receipt_long_outlined,
        label: l10n.navSalesOrders,
        minRole: WorkshopRole.viewer,
      ),
      _NavDest(
        route: '/sales/invoices',
        icon: Icons.payments_outlined,
        label: l10n.navSalesInvoices,
        minRole: WorkshopRole.viewer,
      ),
      _NavDest(
        route: '/cutting/jobs',
        icon: Icons.content_cut,
        label: l10n.navCuttingJobs,
        minRole: WorkshopRole.viewer,
      ),
      _NavDest(
        route: '/floor/scanner',
        icon: Icons.qr_code_scanner,
        label: l10n.navFloorScanner,
        minRole: WorkshopRole.operator,
      ),
      _NavDest(
        route: '/inventory/stock',
        icon: Icons.inventory_2_outlined,
        label: l10n.navInventoryStock,
        minRole: WorkshopRole.viewer,
      ),
      _NavDest(
        route: '/procurement',
        icon: Icons.local_shipping_outlined,
        label: l10n.navProcurement,
        minRole: WorkshopRole.supervisor,
      ),
      _NavDest(
        route: '/admin/users',
        icon: Icons.admin_panel_settings_outlined,
        label: l10n.navAdminUsers,
        minRole: WorkshopRole.admin,
      ),
    ];
    if (auth == null) return all;
    return all.where((d) => auth.hasRole(d.minRole)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final authState = context.watch<AuthBloc>().state;
    final auth = authState is AuthAuthenticated ? authState : null;
    final destinations = _destinationsFor(l10n, auth);
    final selectedIdx = destinations.indexWhere(
      (d) => currentLocation.startsWith(d.route),
    );

    return ResponsiveLayout(
      builder: (context, sizeClass) {
        final isCompact = sizeClass == ScreenSizeClass.phone ||
            sizeClass == ScreenSizeClass.tabletNarrow;

        return Scaffold(
          backgroundColor: AppPalette.background,
          appBar: _buildAppBar(context, l10n, type, auth),
          drawer: isCompact
              ? Drawer(
                  backgroundColor: AppPalette.chromePanel,
                  child: SafeArea(
                    child: ListView(
                      padding: const EdgeInsets.all(8),
                      children: [
                        for (final d in destinations)
                          ListTile(
                            leading: Icon(
                              d.icon,
                              color: currentLocation.startsWith(d.route)
                                  ? AppPalette.primaryContainer
                                  : AppPalette.outline,
                            ),
                            title: Text(
                              d.label,
                              style: type.mono12.copyWith(
                                color: currentLocation.startsWith(d.route)
                                    ? AppPalette.primaryContainer
                                    : AppPalette.onSurface,
                              ),
                            ),
                            selected: currentLocation.startsWith(d.route),
                            onTap: () {
                              Navigator.of(context).pop();
                              context.go(d.route);
                            },
                          ),
                      ],
                    ),
                  ),
                )
              : null,
          bottomNavigationBar: isCompact && destinations.length >= 2
              ? NavigationBar(
                  backgroundColor: AppPalette.chromeHeader,
                  indicatorColor:
                      AppPalette.a(AppPalette.primaryContainer, 0.2),
                  selectedIndex:
                      selectedIdx >= 0 && selectedIdx < 4 ? selectedIdx : 0,
                  onDestinationSelected: (idx) =>
                      context.go(destinations[idx].route),
                  destinations: [
                    for (final d in destinations.take(4))
                      NavigationDestination(
                        icon: Icon(d.icon, color: AppPalette.outline),
                        selectedIcon: Icon(
                          d.icon,
                          color: AppPalette.primaryContainer,
                        ),
                        label: d.label,
                      ),
                  ],
                )
              : null,
          body: Row(
            children: [
              if (!isCompact)
                NavigationRail(
                  backgroundColor: AppPalette.chromeHeader,
                  extended: sizeClass == ScreenSizeClass.desktop,
                  minExtendedWidth: 200,
                  indicatorColor:
                      AppPalette.a(AppPalette.primaryContainer, 0.16),
                  selectedIndex: selectedIdx >= 0 ? selectedIdx : 0,
                  onDestinationSelected: (idx) =>
                      context.go(destinations[idx].route),
                  destinations: [
                    for (final d in destinations)
                      NavigationRailDestination(
                        icon: Icon(d.icon, color: AppPalette.outline),
                        selectedIcon: Icon(
                          d.icon,
                          color: AppPalette.primaryContainer,
                        ),
                        label: Text(
                          d.label,
                          style: type.mono11.copyWith(
                            color: AppPalette.onSurface,
                          ),
                        ),
                      ),
                  ],
                ),
              const VerticalDivider(width: 1, color: AppPalette.glassStroke),
              Expanded(child: child),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AppLocalizations l10n,
    AppTypography type,
    AuthAuthenticated? auth,
  ) {
    final branchState = context.watch<BranchContextCubit>().state;
    final locale = context.watch<LocaleCubit>().state;
    final radii = context.radii;

    return AppBar(
      backgroundColor: AppPalette.chromeHeader,
      titleSpacing: 12,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppPalette.chromeInset,
              borderRadius: radii.xsBorder,
              border: Border.all(
                color: AppPalette.a(AppPalette.primaryContainer, 0.4),
              ),
            ),
            child: Text(
              '2D',
              style: type.mono11Bold.copyWith(color: AppPalette.primaryContainer),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              l10n.appTitle,
              overflow: TextOverflow.ellipsis,
              style: type.sans14Bold.copyWith(color: AppPalette.onSurface),
            ),
          ),
        ],
      ),
      actions: [
        if (!context.isPhone && branchState.branches.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: branchState.activeBranchId,
                dropdownColor: AppPalette.chromePanel,
                style: type.mono10.copyWith(color: AppPalette.onSurface),
                hint: Text(
                  l10n.allBranchesLabel,
                  style: type.mono10.copyWith(color: AppPalette.primaryContainer),
                ),
                items: [
                  if (!branchState.isLockedToUserBranch)
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(l10n.allBranchesLabel),
                    ),
                  for (final b in branchState.branches)
                    DropdownMenuItem<String?>(
                      value: b.id,
                      child: Text(b.name),
                    ),
                ],
                onChanged: branchState.isLockedToUserBranch
                    ? null
                    : (v) => context.read<BranchContextCubit>().selectBranch(v),
              ),
            ),
          ),
        const SizedBox(width: 8),
        TextButton(
          onPressed: () => context.read<LocaleCubit>().toggle(),
          child: Text(
            locale.languageCode == 'en' ? 'EN' : 'አማ',
            style: type.mono11Bold.copyWith(color: AppPalette.primaryContainer),
          ),
        ),
        if (auth != null) ...[
          if (!context.isPhone)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const StatusDot(tone: StatusTone.available, size: 6),
                  const SizedBox(width: 6),
                  Text(
                    '${auth.user.username} (${auth.primaryRole.value})',
                    style: type.mono10.copyWith(color: AppPalette.outline),
                  ),
                ],
              ),
            ),
          IconButton(
            tooltip: l10n.actionLogout,
            icon: const Icon(Icons.logout, size: 18, color: AppPalette.outline),
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
          ),
        ],
      ],
    );
  }
}
