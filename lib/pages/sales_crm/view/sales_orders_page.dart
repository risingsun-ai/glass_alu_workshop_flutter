import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/cubit/sales_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_selectable_card.dart';
import 'package:go_router/go_router.dart';

/// Screen 2.2: Sales Orders & Production Commitments (`/sales/orders` & `/sales/orders/:id`).
class SalesOrdersPage extends StatelessWidget {
  const SalesOrdersPage({
    super.key,
    required this.client,
    this.initialOrderId,
  });

  final GlassAluApiClient client;
  final String? initialOrderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SalesOrdersCubit(client)..load(),
      child: _SalesOrdersView(initialOrderId: initialOrderId),
    );
  }
}

class _SalesOrdersView extends StatefulWidget {
  const _SalesOrdersView({this.initialOrderId});
  final String? initialOrderId;

  @override
  State<_SalesOrdersView> createState() => _SalesOrdersViewState();
}

class _SalesOrdersViewState extends State<_SalesOrdersView> {
  SalesOrderDto? _selected;
  bool _loadingDetail = false;
  String _statusFilter = 'ALL';
  bool _initialHandled = false;

  Future<void> _selectOrder(SalesOrdersCubit cubit, SalesOrderDto order) async {
    setState(() {
      _selected = order;
      _loadingDetail = true;
    });
    final detail = await cubit.getOrderDetail(order.id);
    if (!mounted) return;
    setState(() {
      if (detail != null) _selected = detail;
      _loadingDetail = false;
    });
  }

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
      case 'DELIVERED':
        return StatusTone.available;
      case 'CANCELLED':
        return StatusTone.occupied;
      case 'IN_PRODUCTION':
      case 'CONFIRMED':
        return StatusTone.cyan;
      default:
        return StatusTone.warning;
    }
  }

  Color _statusAccent(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
      case 'DELIVERED':
        return AppPalette.statusAvailable;
      case 'CANCELLED':
        return AppPalette.statusOccupied;
      case 'IN_PRODUCTION':
      case 'CONFIRMED':
        return AppPalette.primaryContainer;
      default:
        return AppPalette.statusWarning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SalesOrdersCubit>();

    return BlocConsumer<SalesOrdersCubit, PaginatedState<SalesOrderDto>>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppSnack.show(
            context,
            state.errorMessage!,
            state.errorSeverity ?? AppSnackSeverity.error,
          );
          cubit.clearError();
        }
      },
      builder: (context, state) {
        final items = state.items;
        if (!_initialHandled && items.isNotEmpty) {
          _initialHandled = true;
          if (widget.initialOrderId != null) {
            final match =
                items.where((o) => o.id == widget.initialOrderId).firstOrNull;
            if (match != null) {
              _selected = match;
            }
          }
          _selected ??= items.first;
        }

        final totalRevenue =
            items.fold<double>(0, (s, o) => s + o.totalAmount);
        final avgGm = items.isEmpty
            ? 0.0
            : items.fold<double>(0, (s, o) => s + o.grossMarginPct) /
                items.length;
        final inProd =
            items.where((o) => o.status == 'IN_PRODUCTION').length;

        return ObsidianMasterDetail(
          hasSelection: _selected != null,
          onBackToMaster: () => setState(() => _selected = null),
          header: ObsidianPageHeader(
            breadcrumb: 'SALES & ESTIMATING / SALES ORDERS',
            title: l10n.navSalesOrders,
            rbacPills: const [
              ObsidianRbacPill(
                label: 'ROLE::ESTIMATOR+',
                color: AppPalette.secondary,
              ),
              ObsidianRbacPill(
                label: 'production:commit [GRANTED]',
                color: AppPalette.statusAvailable,
              ),
            ],
            actions: [
              NeonButton(
                label: 'Sync CNC Queue',
                icon: Icons.refresh,
                dense: true,
                onPressed: () => cubit.load(),
              ),
            ],
          ),
          kpiStrip: ObsidianKpiStrip(
            tiles: [
              ObsidianKpiTile(
                eyebrow: 'Committed Orders',
                value: '${items.length}',
                badge: 'ACTIVE',
                accentColor: AppPalette.primaryContainer,
                subtitle: 'Order Ledger',
              ),
              ObsidianKpiTile(
                eyebrow: 'In Production',
                value: '$inProd',
                badge: 'CNC QUEUE',
                valueColor: inProd > 0
                    ? AppPalette.primaryContainer
                    : AppPalette.onSurface,
                accentColor: AppPalette.statusWarning,
                subtitle: 'Active Fabrication',
              ),
              ObsidianKpiTile(
                eyebrow: 'Total Order Book',
                value: '\$${totalRevenue.toStringAsFixed(0)}',
                badge: 'REVENUE',
                valueColor: AppPalette.statusAvailable,
                accentColor: AppPalette.statusAvailable,
                subtitle: 'Committed Value',
              ),
              ObsidianKpiTile(
                eyebrow: 'Avg Actual GM',
                value: '${avgGm.toStringAsFixed(1)}%',
                badge: avgGm >= 25 ? 'HEALTHY' : 'WATCH',
                valueColor: avgGm < 20
                    ? AppPalette.statusWarning
                    : AppPalette.statusAvailable,
                accentColor: avgGm < 20
                    ? AppPalette.statusWarning
                    : AppPalette.statusAvailable,
                progress: (avgGm / 50).clamp(0.0, 1.0),
                subtitle: 'Realized Margin',
              ),
            ],
          ),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final st in const [
                      'ALL',
                      'CONFIRMED',
                      'IN_PRODUCTION',
                      'READY',
                      'COMPLETED',
                      'CANCELLED',
                    ]) ...[
                      ChipBadge(
                        label: st,
                        tone: st == 'ALL' ? StatusTone.cyan : _statusTone(st),
                        selected: _statusFilter == st,
                        onTap: () {
                          setState(() => _statusFilter = st);
                          cubit.setFilter('status', st == 'ALL' ? null : st);
                        },
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: state.isLoading && items.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final o = items[i];
                          return ObsidianSelectableCard(
                            title: o.orderNumber,
                            subtitle: o.customerName ?? o.customerId,
                            badge: StatusBadge(
                              label: o.status,
                              tone: _statusTone(o.status),
                            ),
                            trailingPrimary:
                                '\$${o.totalAmount.toStringAsFixed(2)}',
                            trailingSecondary:
                                'GM ${o.grossMarginPct.toStringAsFixed(1)}%',
                            footerLeft: o.fulfillmentMode,
                            footerRight:
                                '${o.spawnedCuttingJobs.length} cutting jobs',
                            accentColor: _statusAccent(o.status),
                            selected: _selected?.id == o.id,
                            onTap: () => _selectOrder(cubit, o),
                          );
                        },
                      ),
              ),
            ],
          ),
          detail: _selected == null
              ? const GlassPanel(
                  child: Center(child: Text('Select a sales order')),
                )
              : _OrderDetailPane(
                  order: _selected!,
                  isLoading: _loadingDetail,
                  onIssueInvoice: () =>
                      _showIssueInvoiceDialog(context, cubit, _selected!),
                  onAdvanceStatus: (nextStatus) async {
                    final ok = await cubit.updateOrder(
                      _selected!.id,
                      {'status': nextStatus},
                    );
                    if (ok) {
                      await _selectOrder(cubit, _selected!);
                    }
                  },
                  onCancelOrder: _selected!.status != 'CANCELLED'
                      ? () async {
                          final ok = await cubit.cancelOrder(_selected!.id);
                          if (ok) {
                            await _selectOrder(cubit, _selected!);
                          }
                        }
                      : null,
                ),
        );
      },
    );
  }

  Future<void> _showIssueInvoiceDialog(
    BuildContext context,
    SalesOrdersCubit cubit,
    SalesOrderDto order,
  ) async {
    final invCtrl = TextEditingController(
      text: 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );
    var invoiceType = 'TAX_INVOICE';
    var deductDirectStock = true;

    final ok = await showObsidianModal<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: 'Issue Customer Invoice',
          subtitle: 'ORDER: ${order.orderNumber} // A/R BILLING & DIRECT STOCK',
          endpointTag: 'POST /api/sales/orders/${order.id}/invoice',
          roleTag: 'ROLE::ESTIMATOR+',
          icon: Icons.receipt_long_outlined,
          primaryLabel: 'Issue Tax Invoice',
          onPrimary: () => Navigator.pop(ctx, true),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianModalSection(
                number: '01',
                title: 'Invoice Document Metadata',
                tag: 'BILLING',
                icon: Icons.description_outlined,
                child: Column(
                  children: [
                    TextField(
                      controller: invCtrl,
                      decoration: const InputDecoration(
                        labelText: 'INVOICE NUMBER',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: invoiceType,
                      dropdownColor: AppPalette.surfaceContainerLow,
                      decoration: const InputDecoration(
                        labelText: 'INVOICE TYPE',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'TAX_INVOICE',
                          child: Text('TAX_INVOICE'),
                        ),
                        DropdownMenuItem(
                          value: 'PROFORMA',
                          child: Text('PROFORMA'),
                        ),
                      ],
                      onChanged: (v) =>
                          setState(() => invoiceType = v ?? invoiceType),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ObsidianModalSection(
                number: '02',
                title: 'Inventory Deduction',
                tag: 'STOCK LEDGER',
                icon: Icons.inventory_2_outlined,
                accentColor: AppPalette.secondary,
                child: SwitchListTile(
                  value: deductDirectStock,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Deduct Direct Stock Items'),
                  activeThumbColor: AppPalette.primaryContainer,
                  onChanged: (v) => setState(() => deductDirectStock = v),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true) {
      final inv = await cubit.issueInvoice(
        order.id,
        invoiceNumber: invCtrl.text.trim(),
        invoiceType: invoiceType,
        deductDirectStock: deductDirectStock,
      );
      if (inv != null && context.mounted) {
        AppSnack.show(
          context,
          'Issued ${inv.invoiceNumber}',
          AppSnackSeverity.success,
        );
        context.go('/sales/invoices/${inv.id}');
      }
    }
  }
}

class _OrderDetailPane extends StatelessWidget {
  const _OrderDetailPane({
    required this.order,
    required this.isLoading,
    required this.onIssueInvoice,
    required this.onAdvanceStatus,
    this.onCancelOrder,
  });

  final SalesOrderDto order;
  final bool isLoading;
  final VoidCallback onIssueInvoice;
  final void Function(String nextStatus) onAdvanceStatus;
  final VoidCallback? onCancelOrder;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.orderNumber,
                    style: type.mono16BoldTight.copyWith(
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${order.customerName ?? order.customerId} • ${order.fulfillmentMode}',
                    style: type.sans12.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (order.status == 'CONFIRMED')
                    NeonButton(
                      label: 'Start Production',
                      icon: Icons.play_arrow,
                      dense: true,
                      onPressed: () => onAdvanceStatus('IN_PRODUCTION'),
                    ),
                  if (order.status != 'CANCELLED')
                    NeonButton(
                      label: 'Issue Invoice',
                      icon: Icons.receipt_long,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: onIssueInvoice,
                    ),
                  if (onCancelOrder != null)
                    NeonButton(
                      label: 'Cancel',
                      icon: Icons.cancel_outlined,
                      variant: NeonButtonVariant.danger,
                      dense: true,
                      onPressed: onCancelOrder,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              MetricCard(
                label: 'Order Total',
                value: '\$${order.totalAmount.toStringAsFixed(2)}',
                tone: StatusTone.cyan,
              ),
              MetricCard(
                label: 'Actual COGS',
                value: '\$${order.actualCogs.toStringAsFixed(2)}',
                tone: StatusTone.neutral,
              ),
              MetricCard(
                label: 'Gross Margin',
                value: '\$${order.grossMarginAmount.toStringAsFixed(2)}',
                tone: StatusTone.available,
              ),
              MetricCard(
                label: 'GM %',
                value: '${order.grossMarginPct.toStringAsFixed(1)}%',
                tone: order.grossMarginPct < 20
                    ? StatusTone.warning
                    : StatusTone.available,
              ),
            ],
          ),
          if (order.spawnedCuttingJobs.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'LINKED WORKSHOP CUTTING JOBS',
              style: type.mono10.copyWith(
                color: AppPalette.primaryContainer,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final job in order.spawnedCuttingJobs)
                  NeonButton(
                    label:
                        '${job['job_number'] ?? job['id']} (${job['status'] ?? 'DRAFT'})',
                    icon: Icons.content_cut,
                    dense: true,
                    onPressed: () =>
                        context.go('/cutting/jobs/${job['id']}/optimize'),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'ORDER LINE ITEMS (${order.lines.length})',
                style: type.mono10.copyWith(
                  color: AppPalette.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
              if (isLoading) ...[
                const SizedBox(width: 8),
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: order.lines.isEmpty
                ? Center(
                    child: Text(
                      'No line items attached.',
                      style: type.sans12.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: order.lines.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      color: AppPalette.glassStroke,
                    ),
                    itemBuilder: (_, i) {
                      final line = order.lines[i];
                      final linkedJobId = line.linkedCuttingJobId;
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          line.description.isNotEmpty
                              ? line.description
                              : 'Line ${i + 1}',
                          style: type.sans12.copyWith(
                            color: AppPalette.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          'Qty ${line.quantity} • ${line.lineType}',
                          style: type.mono10.copyWith(
                            color: AppPalette.onSurfaceVariant,
                          ),
                        ),
                        trailing: Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (linkedJobId != null && linkedJobId.isNotEmpty)
                              NeonButton(
                                label: 'Optimize',
                                icon: Icons.grid_view,
                                dense: true,
                                onPressed: () => context.go(
                                  '/cutting/jobs/$linkedJobId/optimize',
                                ),
                              ),
                            Text(
                              '\$${line.lineTotal.toStringAsFixed(2)}',
                              style: type.mono12.copyWith(
                                color: AppPalette.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
