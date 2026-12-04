import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
import 'package:glass_alu_workshop_flutter/widgets/vitreous_depth_background.dart';
import 'package:go_router/go_router.dart';

class _NavDest {
  const _NavDest({
    required this.route,
    required this.icon,
    required this.label,
    required this.minRole,
    required this.section,
  });
  final String route;
  final IconData icon;
  final String label;
  final WorkshopRole minRole;
  final String section;
}

/// VITREOUS OS // FAB-SPEC Desktop ERP App Shell.
/// Features categorized obsidian sidebar, top telemetry bar with Branch Scope,
/// Synced status pill, EN/AM locale toggle, and responsive compact navigation.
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
        route: '/reports/owner',
        icon: Icons.dashboard_customize_outlined,
        label: l10n.navOwnerCommandCenter,
        minRole: WorkshopRole.viewer,
        section: l10n.navSectionReports,
      ),
      _NavDest(
        route: '/reports/sales',
        icon: Icons.analytics_outlined,
        label: l10n.navSalesDashboard,
        minRole: WorkshopRole.viewer,
        section: l10n.navSectionReports,
      ),
      _NavDest(
        route: '/reports/inventory',
        icon: Icons.assessment_outlined,
        label: l10n.navReportsInventory,
        minRole: WorkshopRole.supervisor,
        section: l10n.navSectionReports,
      ),
      _NavDest(
        route: '/sales/quotes',
        icon: Icons.request_quote_outlined,
        label: l10n.navSalesQuotes,
        minRole: WorkshopRole.viewer,
        section: l10n.navSectionSales,
      ),
      _NavDest(
        route: '/sales/orders',
        icon: Icons.receipt_long_outlined,
        label: l10n.navSalesOrders,
        minRole: WorkshopRole.viewer,
        section: l10n.navSectionSales,
      ),
      _NavDest(
        route: '/sales/customers',
        icon: Icons.groups_outlined,
        label: l10n.navSalesCustomers,
        minRole: WorkshopRole.viewer,
        section: l10n.navSectionSales,
      ),
      _NavDest(
        route: '/sales/invoices',
        icon: Icons.payments_outlined,
        label: l10n.navSalesInvoices,
        minRole: WorkshopRole.viewer,
        section: l10n.navSectionSales,
      ),
      _NavDest(
        route: '/sales/settings',
        icon: Icons.tune_outlined,
        label: l10n.navSalesSettings,
        minRole: WorkshopRole.supervisor,
        section: l10n.navSectionSales,
      ),
      _NavDest(
        route: '/cutting/jobs',
        icon: Icons.content_cut,
        label: l10n.navCuttingJobs,
        minRole: WorkshopRole.viewer,
        section: l10n.navSectionManufacturing,
      ),
      _NavDest(
        route: '/floor/scanner',
        icon: Icons.qr_code_scanner,
        label: l10n.navFloorScanner,
        minRole: WorkshopRole.operator,
        section: l10n.navSectionManufacturing,
      ),
      _NavDest(
        route: '/inventory/stock',
        icon: Icons.inventory_2_outlined,
        label: l10n.navInventoryStock,
        minRole: WorkshopRole.viewer,
        section: l10n.navSectionProcurementStock,
      ),
      _NavDest(
        route: '/inventory/reorder',
        icon: Icons.rule_outlined,
        label: l10n.navInventoryReorder,
        minRole: WorkshopRole.viewer,
        section: l10n.navSectionProcurementStock,
      ),
      _NavDest(
        route: '/procurement',
        icon: Icons.local_shipping_outlined,
        label: l10n.navProcurement,
        minRole: WorkshopRole.supervisor,
        section: l10n.navSectionProcurementStock,
      ),
      _NavDest(
        route: '/admin/users',
        icon: Icons.admin_panel_settings_outlined,
        label: l10n.navAdminUsers,
        minRole: WorkshopRole.admin,
        section: l10n.navSectionAdmin,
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
    final selectedIdx = destinations.indexWhere((d) {
      if (d.route == '/inventory/stock') {
        return currentLocation.startsWith('/inventory/stock') ||
            currentLocation.startsWith('/inventory/materials') ||
            currentLocation.startsWith('/inventory/branches');
      }
      return currentLocation.startsWith(d.route);
    });

    return ResponsiveLayout(
      builder: (context, sizeClass) {
        final isCompact = sizeClass == ScreenSizeClass.phone ||
            sizeClass == ScreenSizeClass.tabletNarrow;
        final isDesktop = sizeClass == ScreenSizeClass.desktop;

        return Scaffold(
          backgroundColor: AppPalette.obsidianBase,
          appBar: isCompact ? _buildTopBar(context, l10n, type, auth, isCompact) : null,
          drawer: isCompact
              ? Drawer(
                  backgroundColor: AppPalette.surfaceContainerLowest,
                  child: SafeArea(
                    child: _SidebarContent(
                      destinations: destinations,
                      currentLocation: currentLocation,
                      extended: true,
                      onNavigate: (route) {
                        Navigator.of(context).pop();
                        context.go(route);
                      },
                    ),
                  ),
                )
              : null,
          bottomNavigationBar: isCompact && destinations.length >= 2
              ? NavigationBar(
                  backgroundColor: AppPalette.surfaceContainerLowest,
                  indicatorColor:
                      AppPalette.a(AppPalette.primaryContainer, 0.16),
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
                Container(
                  width: isDesktop ? 236 : 72,
                  decoration: const BoxDecoration(
                    color: AppPalette.surfaceContainerLowest,
                    border: Border(
                      right: BorderSide(color: AppPalette.glassStroke),
                    ),
                  ),
                  child: _SidebarContent(
                    destinations: destinations,
                    currentLocation: currentLocation,
                    extended: isDesktop,
                    onNavigate: (route) => context.go(route),
                  ),
                ),
              Expanded(
                child: Column(
                  children: [
                    if (!isCompact)
                      _buildTopBar(context, l10n, type, auth, isCompact),
                    Expanded(
                      child: VitreousDepthBackground(child: child),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildTopBar(
    BuildContext context,
    AppLocalizations l10n,
    AppTypography type,
    AuthAuthenticated? auth,
    bool isCompact,
  ) {
    final branchState = context.watch<BranchContextCubit>().state;
    final locale = context.watch<LocaleCubit>().state;
    final radii = context.radii;

    return AppBar(
      toolbarHeight: 54,
      backgroundColor: AppPalette.surfaceContainerLowest,
      shape: const Border(bottom: BorderSide(color: AppPalette.glassStroke)),
      titleSpacing: 14,
      title: Row(
        children: [
          if (isCompact) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppPalette.a(AppPalette.primaryContainer, 0.14),
                borderRadius: radii.defaultBorder,
                border: Border.all(
                  color: AppPalette.a(AppPalette.primaryContainer, 0.5),
                ),
              ),
              child: Text(
                'V-OS',
                style: type.mono10Bold.copyWith(color: AppPalette.primaryContainer),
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
          ] else ...[
            if (branchState.branches.isNotEmpty)
              Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppPalette.glassFill,
                  borderRadius: radii.defaultBorder,
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    value: branchState.activeBranchId,
                    dropdownColor: AppPalette.surfaceContainerLow,
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      size: 16,
                      color: AppPalette.outline,
                    ),
                    style: type.mono10.copyWith(color: AppPalette.onSurface),
                    hint: Text(
                      l10n.branchScopePrefix(l10n.allBranchesLabel),
                      style: type.mono10.copyWith(
                        color: AppPalette.primaryContainer,
                      ),
                    ),
                    items: [
                      if (!branchState.isLockedToUserBranch)
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.branchScopePrefix(l10n.allBranchesLabel)),
                        ),
                      for (final b in branchState.branches)
                        DropdownMenuItem<String?>(
                          value: b.id,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 200),
                            child: Text(
                              l10n.branchScopePrefix(b.name),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                    ],
                    onChanged: branchState.isLockedToUserBranch
                        ? null
                        : (v) =>
                            context.read<BranchContextCubit>().selectBranch(v),
                  ),
                ),
              ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppPalette.a(AppPalette.statusAvailable, 0.08),
                borderRadius: radii.defaultBorder,
                border: Border.all(
                  color: AppPalette.a(AppPalette.statusAvailable, 0.25),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const StatusDot(tone: StatusTone.available, size: 6),
                  const SizedBox(width: 6),
                  Text(
                    'WS SYNCED',
                    style: type.mono9Bold.copyWith(
                      color: AppPalette.statusAvailable,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppPalette.glassFill,
            borderRadius: radii.defaultBorder,
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: TextButton(
            onPressed: () => context.read<LocaleCubit>().toggle(),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(44, 32),
            ),
            child: Text(
              locale.languageCode == 'en' ? 'EN' : 'አማ',
              style: type.mono10Bold.copyWith(color: AppPalette.primaryContainer),
            ),
          ),
        ),
        if (auth != null) ...[
          const SizedBox(width: 8),
          if (!context.isPhone)
            Container(
              margin: const EdgeInsets.symmetric(vertical: 9),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppPalette.glassFill,
                borderRadius: radii.defaultBorder,
                border: Border.all(color: AppPalette.glassStroke),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    auth.user.username,
                    style: type.mono10Bold.copyWith(color: AppPalette.onSurface),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppPalette.a(AppPalette.secondaryViolet, 0.2),
                      borderRadius: radii.smBorder,
                      border: Border.all(
                        color: AppPalette.a(AppPalette.secondaryViolet, 0.5),
                      ),
                    ),
                    child: Text(
                      auth.primaryRole.value,
                      style: type.mono8Bold.copyWith(
                        color: AppPalette.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: l10n.actionLogout,
            icon: const Icon(Icons.logout, size: 18, color: AppPalette.outline),
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
          ),
          const SizedBox(width: 6),
        ],
      ],
    );
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({
    required this.destinations,
    required this.currentLocation,
    required this.extended,
    required this.onNavigate,
  });

  final List<_NavDest> destinations;
  final String currentLocation;
  final bool extended;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    final sections = <String, List<_NavDest>>{};
    for (final d in destinations) {
      sections.putIfAbsent(d.section, () => []).add(d);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Brand Header
        Container(
          height: 54,
          padding: EdgeInsets.symmetric(horizontal: extended ? 14 : 12),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppPalette.glassStroke)),
          ),
          child: Row(
            mainAxisAlignment:
                extended ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.primaryContainer, 0.14),
                  borderRadius: radii.defaultBorder,
                  border: Border.all(color: AppPalette.primaryContainer),
                  boxShadow: AppShadows.glow(
                    AppPalette.primaryContainer,
                    10,
                    opacity: 0.25,
                  ),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.layers_outlined,
                  size: 16,
                  color: AppPalette.primaryContainer,
                ),
              ),
              if (extended) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'VITREOUS OS',
                        style: type.mono11Bold.copyWith(
                          color: AppPalette.onSurface,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        'FAB-SPEC ERP',
                        style: type.mono8.copyWith(
                          color: AppPalette.primaryContainer,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ],
                  ),
                ),
                const StatusDot(tone: StatusTone.available, size: 6),
              ],
            ],
          ),
        ),
        // Nav List
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            children: [
              for (final entry in sections.entries) ...[
                if (extended)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: type.mono8Bold.copyWith(
                              color: AppPalette.outline,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        if (entry.key == AppLocalizations.of(context).navSectionAdmin)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  AppPalette.a(AppPalette.secondaryViolet, 0.18),
                              borderRadius: radii.smBorder,
                            ),
                            child: Text(
                              AppLocalizations.of(context).navRestrictedBadge,
                              style: type.mono8Bold.copyWith(
                                color: AppPalette.secondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                for (final d in entry.value)
                  _SidebarNavItem(
                    dest: d,
                    selected: currentLocation.startsWith(d.route),
                    extended: extended,
                    onTap: () => onNavigate(d.route),
                  ),
                const SizedBox(height: 6),
              ],
            ],
          ),
        ),
        // Footer Cluster Status
        if (extended)
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppPalette.glassFill,
              borderRadius: radii.defaultBorder,
              border: Border.all(color: AppPalette.glassStroke),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context).navClusterStatus,
                      style: type.mono8Bold.copyWith(color: AppPalette.outline),
                    ),
                    Text(
                      'ONLINE',
                      style: type.mono8Bold.copyWith(
                        color: AppPalette.statusAvailable,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: radii.fullBorder,
                  child: const LinearProgressIndicator(
                    value: 0.94,
                    minHeight: 3,
                    color: AppPalette.primaryContainer,
                    backgroundColor: AppPalette.trackBg,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.dest,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final _NavDest dest;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: radii.defaultBorder,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 38,
          padding: EdgeInsets.symmetric(horizontal: extended ? 10 : 0),
          decoration: BoxDecoration(
            color: selected
                ? AppPalette.a(AppPalette.primaryContainer, 0.12)
                : Colors.transparent,
            borderRadius: radii.defaultBorder,
            border: Border.all(
              color: selected
                  ? AppPalette.a(AppPalette.primaryContainer, 0.38)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment:
                extended ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              if (selected && extended)
                Container(
                  width: 3,
                  height: 18,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: AppPalette.primaryContainer,
                    borderRadius: radii.fullBorder,
                    boxShadow: AppShadows.glow(
                      AppPalette.primaryContainer,
                      6,
                      opacity: 0.6,
                    ),
                  ),
                ),
              Icon(
                dest.icon,
                size: 16,
                color: selected
                    ? AppPalette.primaryContainer
                    : AppPalette.onSurfaceVariant,
              ),
              if (extended) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    dest.label,
                    overflow: TextOverflow.ellipsis,
                    style: type.sans12.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      color: selected
                          ? AppPalette.onSurface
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
