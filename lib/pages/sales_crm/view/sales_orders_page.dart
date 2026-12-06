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
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:go_router/go_router.dart';

/// Screen 2.2: Sales Orders & Production Commitments (`/sales/orders` & `/sales/orders/:id`).
class SalesOrdersPage extends StatelessWidget {
  const SalesOrdersPage({
    super.key,
    required this.client,
    this.initialOrderId,
    this.initialCustomerId,
    this.initialQuoteId,
    this.initialStatus,
  });

  final GlassAluApiClient client;
  final String? initialOrderId;
  final String? initialCustomerId;
  final String? initialQuoteId;
  final String? initialStatus;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SalesOrdersCubit(
        client,
        initialCustomerId: initialCustomerId,
        initialStatus: initialStatus,
      )..load(),
      child: _SalesOrdersView(
        initialOrderId: initialOrderId,
        initialQuoteId: initialQuoteId,
        initialStatus: initialStatus,
      ),
    );
  }
}

class _SalesOrdersView extends StatefulWidget {
  const _SalesOrdersView({
    this.initialOrderId,
    this.initialQuoteId,
    this.initialStatus,
  });
  final String? initialOrderId;
  final String? initialQuoteId;
  final String? initialStatus;

  @override
  State<_SalesOrdersView> createState() => _SalesOrdersViewState();
}

class _SalesOrdersViewState extends State<_SalesOrdersView> {
  SalesOrderDto? _selected;
  bool _loadingDetail = false;
  bool _loadingRelations = false;
  List<CustomerInvoiceDto> _linkedInvoices = const [];
  List<CuttingJobSummaryDto> _linkedJobs = const [];
  late String _statusFilter = widget.initialStatus ?? 'ALL';
  bool _initialHandled = false;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialOrderId != null && widget.initialOrderId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _loadOrderById(
          context.read<SalesOrdersCubit>(),
          widget.initialOrderId!,
        );
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadOrderById(SalesOrdersCubit cubit, String orderId) async {
    setState(() => _loadingDetail = true);
    final detail = await cubit.getOrderDetail(orderId);
    if (!mounted) return;
    if (detail != null) {
      setState(() {
        _selected = detail;
        _loadingDetail = false;
      });
      await _loadRelations(cubit, detail.id);
    } else {
      setState(() => _loadingDetail = false);
    }
  }

  Future<void> _loadRelations(SalesOrdersCubit cubit, String orderId) async {
    setState(() {
      _loadingRelations = true;
      _linkedInvoices = const [];
      _linkedJobs = const [];
    });
    final res = await Future.wait([
      cubit.listOrderInvoices(orderId),
      cubit.listOrderCuttingJobs(orderId),
    ]);
    if (!mounted || _selected?.id != orderId) return;
    setState(() {
      _linkedInvoices = res[0] as List<CustomerInvoiceDto>;
      _linkedJobs = res[1] as List<CuttingJobSummaryDto>;
      _loadingRelations = false;
    });
  }

  Future<void> _selectOrder(SalesOrdersCubit cubit, SalesOrderDto order) async {
    setState(() {
      _selected = order;
      _loadingDetail = true;
    });
    final detail = await cubit.getOrderDetail(order.id);
    if (!mounted) return;
    final resolved = detail ?? order;
    setState(() {
      _selected = resolved;
      _loadingDetail = false;
    });
    await _loadRelations(cubit, resolved.id);
  }

  Future<void> _pickDateRange(
    SalesOrdersCubit cubit,
    PaginatedState<SalesOrderDto> state,
  ) async {
    final now = DateTime.now();
    final initialStart = state.query.startDate != null
        ? DateTime.tryParse(state.query.startDate!)
        : now.subtract(const Duration(days: 30));
    final initialEnd = state.query.endDate != null
        ? DateTime.tryParse(state.query.endDate!)
        : now;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: initialStart != null && initialEnd != null
          ? DateTimeRange(start: initialStart, end: initialEnd)
          : null,
    );
    if (picked != null && mounted) {
      cubit.setDateRange(
        picked.start.toIso8601String().split('T').first,
        picked.end.toIso8601String().split('T').first,
      );
    }
  }

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
      case 'DELIVERED':
      case 'INVOICED':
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
      case 'INVOICED':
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
    final type = context.type;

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
          SalesOrderDto? target;
          if (widget.initialOrderId != null) {
            target = items
                .where((o) => o.id == widget.initialOrderId)
                .firstOrNull;
          } else if (widget.initialQuoteId != null) {
            target = items
                .where((o) => o.quoteId == widget.initialQuoteId)
                .firstOrNull;
          }
          if (target != null || widget.initialOrderId == null) {
            final resolved = target ?? items.first;
            _selected ??= resolved;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _selectOrder(cubit, resolved);
            });
          }
        }

        final totalRevenue =
            items.fold<double>(0, (s, o) => s + o.totalAmount);
        final avgGm = items.isEmpty
            ? 0.0
            : items.fold<double>(0, (s, o) => s + o.grossMarginPct) /
                items.length;
        final inProd =
            items.where((o) => o.status == 'IN_PRODUCTION').length;
        final totalJobs = items.fold<int>(
          0,
          (s, o) => s + o.spawnedCuttingJobs.length,
        );

        final pagination = state.meta;
        final currentPage = pagination?.page ?? state.query.page ?? 1;
        final totalPages = pagination?.totalPages ?? 1;
        final totalEntries = pagination?.total ?? items.length;

        return ObsidianMasterDetail(
          hasSelection: _selected != null,
          onBackToMaster: () => setState(() => _selected = null),
          header: ObsidianPageHeader(
            breadcrumb:
                'SALES & ESTIMATING / SALES ORDERS & PRODUCTION COMMITMENTS',
            title: l10n.navSalesOrders,
            rbacPills: const [
              ObsidianRbacPill(
                label: 'Role::Estimator_Lead',
                color: AppPalette.secondary,
              ),
              ObsidianRbacPill(
                label: 'production:commit [GRANTED]',
                color: AppPalette.statusAvailable,
              ),
              ObsidianRbacPill(
                label: '/api/sales/orders',
                color: AppPalette.primaryContainer,
              ),
            ],
            actions: [
              NeonButton(
                label: l10n.salesQuotesLedger,
                icon: Icons.request_quote_outlined,
                dense: true,
                onPressed: () => context.go('/sales/quotes'),
              ),
              NeonButton(
                label: l10n.salesSyncCncQueue,
                icon: Icons.refresh,
                variant: NeonButtonVariant.primary,
                dense: true,
                onPressed: () => cubit.load(),
              ),
            ],
          ),
          kpiStrip: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianKpiStrip(
                tiles: [
                  ObsidianKpiTile(
                    eyebrow: 'COMMITTED ORDER BOOK',
                    value: '\$${totalRevenue.toStringAsFixed(2)}',
                    badge: '${items.length} ORDERS',
                    valueColor: AppPalette.statusAvailable,
                    accentColor: AppPalette.statusAvailable,
                    subtitle: l10n.salesUsdActiveCommitments,
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'IN PRODUCTION (CNC)',
                    value: '$inProd',
                    badge: 'CNC QUEUE',
                    highlighted: inProd > 0,
                    valueColor: inProd > 0
                        ? AppPalette.primaryContainer
                        : AppPalette.onSurface,
                    accentColor: AppPalette.primaryContainer,
                    subtitle: l10n.salesActiveFabrication,
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'AVG REALIZED GM %',
                    value: '${avgGm.toStringAsFixed(2)}%',
                    badge: avgGm >= 25 ? 'HEALTHY' : 'WATCH',
                    valueColor: avgGm < 20
                        ? AppPalette.statusWarning
                        : AppPalette.statusAvailable,
                    accentColor: avgGm < 20
                        ? AppPalette.statusWarning
                        : AppPalette.statusAvailable,
                    progress: (avgGm / 50).clamp(0.0, 1.0),
                    subtitle: l10n.salesTargetFloorPct,
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'SPAWNED CUTTING JOBS',
                    value: '$totalJobs',
                    badge: '2D NESTING',
                    valueColor: AppPalette.secondary,
                    accentColor: AppPalette.secondary,
                    subtitle: l10n.salesLinkedWorkshopBatches,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Filter & Search Control Bar
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.surfaceContainerLowest, 0.92),
                  borderRadius: context.radii.lgBorder,
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 260,
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: cubit.setSearch,
                        style: type.sans12.copyWith(color: AppPalette.onSurface),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: AppPalette.surfaceContainerLow,
                          prefixIcon: const Icon(Icons.search, size: 17),
                          hintText: l10n.salesFilterOrderHint,
                          suffixIcon: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppPalette.surfaceContainer,
                                borderRadius: context.radii.defaultBorder,
                                border:
                                    Border.all(color: AppPalette.glassStroke),
                              ),
                              child: Text(
                                '⌘K',
                                style: type.mono10.copyWith(
                                  color: AppPalette.outline,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceContainerLow,
                        borderRadius: context.radii.lgBorder,
                        border: Border.all(color: AppPalette.glassStroke),
                      ),
                      child: Wrap(
                        spacing: 4,
                        children: [
                          for (final st in const [
                            'ALL',
                            'CONFIRMED',
                            'IN_PRODUCTION',
                            'READY_FOR_DISPATCH',
                            'DELIVERED',
                            'INVOICED',
                            'CANCELLED',
                          ])
                            InkWell(
                              onTap: () {
                                setState(() => _statusFilter = st);
                                cubit.setFilter(
                                  'status',
                                  st == 'ALL' ? null : st,
                                );
                              },
                              borderRadius: context.radii.defaultBorder,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _statusFilter == st
                                      ? AppPalette.primaryContainer
                                      : Colors.transparent,
                                  borderRadius: context.radii.defaultBorder,
                                ),
                                child: Text(
                                  st,
                                  style: type.mono10.copyWith(
                                    color: _statusFilter == st
                                        ? AppPalette.onPrimaryContainer
                                        : AppPalette.onSurfaceVariant,
                                    fontWeight: _statusFilter == st
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _pickDateRange(cubit, state),
                      icon: const Icon(Icons.date_range_outlined, size: 15),
                      label: Text(
                        state.query.startDate != null
                            ? '${state.query.startDate} → ${state.query.endDate ?? ''}'
                            : 'Date Range',
                        style: type.mono10,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: state.query.startDate != null
                            ? AppPalette.primaryContainer
                            : AppPalette.onSurfaceVariant,
                        side: BorderSide(
                          color: state.query.startDate != null
                              ? AppPalette.primaryContainer
                              : AppPalette.glassStroke,
                        ),
                      ),
                    ),
                    if (state.query.startDate != null)
                      IconButton(
                        tooltip: l10n.salesClearDateFilter,
                        icon: const Icon(Icons.clear, size: 16),
                        onPressed: () => cubit.setDateRange(null, null),
                      ),
                  ],
                ),
              ),
            ],
          ),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ORDERS LEDGER • $totalEntries ENTRIES',
                      style: type.mono10.copyWith(
                        color: AppPalette.outline,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppPalette.statusAvailable,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'MES SYNC',
                          style: type.mono10.copyWith(
                            color: AppPalette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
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
                          final isSelected = _selected?.id == o.id;
                          final accent = _statusAccent(o.status);
                          final gmHealthy = o.grossMarginPct >= 25.0;

                          return InkWell(
                            onTap: () => _selectOrder(cubit, o),
                            borderRadius: context.radii.lgBorder,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppPalette.surfaceContainerLow
                                    : AppPalette.a(
                                        AppPalette.surfaceContainerLowest,
                                        0.85,
                                      ),
                                borderRadius: context.radii.lgBorder,
                                border: Border.all(
                                  color: isSelected
                                      ? AppPalette.a(accent, 0.85)
                                      : AppPalette.glassStroke,
                                ),
                                boxShadow: isSelected
                                    ? AppShadows.glow(
                                        accent,
                                        12,
                                        opacity: 0.18,
                                      )
                                    : null,
                              ),
                              child: IntrinsicHeight(
                                child: Row(
                                  children: [
                                    if (isSelected)
                                      Container(
                                        width: 4,
                                        decoration: BoxDecoration(
                                          color: accent,
                                          borderRadius:
                                              const BorderRadius.horizontal(
                                            left: Radius.circular(4),
                                          ),
                                        ),
                                      ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Wrap(
                                                    spacing: 6,
                                                    crossAxisAlignment:
                                                        WrapCrossAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        o.orderNumber,
                                                        style: type.mono12Bold
                                                            .copyWith(
                                                          color: isSelected
                                                              ? AppPalette
                                                                  .primary
                                                              : AppPalette
                                                                  .onSurface,
                                                        ),
                                                      ),
                                                      StatusBadge(
                                                        label: o.status,
                                                        tone: _statusTone(
                                                            o.status),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Text(
                                                  '\$${o.totalAmount.toStringAsFixed(2)}',
                                                  style: type.mono12Bold
                                                      .copyWith(
                                                    color: AppPalette.onSurface,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              o.customerName ?? o.customerId,
                                              style: type.sans12.copyWith(
                                                color: AppPalette.onSurface,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 8),
                                            Container(
                                              padding: const EdgeInsets.only(
                                                  top: 8),
                                              decoration: const BoxDecoration(
                                                border: Border(
                                                  top: BorderSide(
                                                    color:
                                                        AppPalette.glassStroke,
                                                  ),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 6,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: AppPalette
                                                          .surfaceContainer,
                                                      borderRadius: context
                                                          .radii.defaultBorder,
                                                    ),
                                                    child: Text(
                                                      '${o.grossMarginPct.toStringAsFixed(1)}% GM',
                                                      style:
                                                          type.mono10.copyWith(
                                                        color: gmHealthy
                                                            ? AppPalette
                                                                .statusAvailable
                                                            : AppPalette
                                                                .statusWarning,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  Flexible(
                                                    child: Text(
                                                      '${o.fulfillmentMode} • ${o.spawnedCuttingJobs.length} jobs',
                                                      style:
                                                          type.mono10.copyWith(
                                                        color:
                                                            AppPalette.outline,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 10),
              // Pagination bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerLowest,
                  borderRadius: context.radii.lgBorder,
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Showing ${items.length} of $totalEntries Orders',
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left, size: 18),
                          onPressed: currentPage > 1
                              ? () => cubit.load(page: currentPage - 1)
                              : null,
                        ),
                        Text(
                          'Pg $currentPage / $totalPages',
                          style: type.mono10.copyWith(
                            color: AppPalette.onSurface,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right, size: 18),
                          onPressed: currentPage < totalPages
                              ? () => cubit.load(page: currentPage + 1)
                              : null,
                        ),
                      ],
                    ),
                  ],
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
                  loadingRelations: _loadingRelations,
                  linkedInvoices: _linkedInvoices,
                  linkedJobs: _linkedJobs,
                  onUpdateOrder: () =>
                      _showUpdateOrderDialog(context, cubit, _selected!),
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

  Future<void> _showUpdateOrderDialog(
    BuildContext context,
    SalesOrdersCubit cubit,
    SalesOrderDto order,
  ) async {
    const baseStatuses = [
      'CONFIRMED',
      'IN_PRODUCTION',
      'READY_FOR_DISPATCH',
      'DELIVERED',
      'INVOICED',
    ];
    final currentUpper = order.status.toUpperCase();
    final allowedStatuses = [
      ...baseStatuses,
      if (!baseStatuses.contains(currentUpper)) currentUpper,
    ];
    var status = currentUpper;
    final deliveryCtrl = TextEditingController(
      text: DateTime.now()
          .add(const Duration(days: 4))
          .toIso8601String()
          .split('T')
          .first,
    );
    final notesCtrl = TextEditingController();

    final ok = await showObsidianModal<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          width: 540,
          title: 'Update Sales Order // ${order.orderNumber}',
          subtitle: 'STATUS TRANSITION & DELIVERY SCHEDULE',
          endpointTag: 'PUT /api/sales/orders/${order.id}',
          roleTag: 'ROLE::ESTIMATOR+',
          icon: Icons.edit_calendar_outlined,
          primaryLabel: 'Save Order Update',
          onPrimary: () => Navigator.pop(ctx, true),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianModalSection(
                number: '01',
                title: 'Order Status & Requested Delivery Date',
                tag: 'DISPATCH',
                icon: Icons.local_shipping_outlined,
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: status,
                      dropdownColor: AppPalette.surfaceContainerLow,
                      decoration: InputDecoration(
                        labelText:
                            AppLocalizations.of(ctx).salesOrderStatusLabel,
                      ),
                      items: allowedStatuses
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setModalState(() => status = v ?? status),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: deliveryCtrl,
                      readOnly: true,
                      onTap: () async {
                        final now = DateTime.now();
                        final initial =
                            DateTime.tryParse(deliveryCtrl.text) ?? now;
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: initial,
                          firstDate: DateTime(2020),
                          lastDate: now.add(const Duration(days: 730)),
                        );
                        if (picked != null) {
                          setModalState(() {
                            deliveryCtrl.text =
                                picked.toIso8601String().split('T').first;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        labelText:
                            AppLocalizations.of(ctx).salesRequestedDeliveryDate,
                        suffixIcon: const Icon(Icons.calendar_month, size: 18),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(ctx)
                            .salesDispatchNotesOptional,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true && context.mounted) {
      final body = <String, dynamic>{
        'status': status,
        if (deliveryCtrl.text.trim().isNotEmpty)
          'requested_delivery_date': deliveryCtrl.text.trim(),
        if (notesCtrl.text.trim().isNotEmpty) 'notes': notesCtrl.text.trim(),
      };
      final updated = await cubit.updateOrder(order.id, body);
      if (updated && context.mounted) {
        AppSnack.show(
          context,
          'Updated ${order.orderNumber} -> $status',
          AppSnackSeverity.success,
        );
        await _selectOrder(cubit, order);
      }
    }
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

    final unreleasedJobs = order.spawnedCuttingJobs
        .where((j) {
          final st = (j['status'] ?? '').toString().toUpperCase();
          return st != 'RELEASED' && st != 'COMPLETED';
        })
        .length;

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
              if (unreleasedJobs > 0) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppPalette.a(AppPalette.statusWarning, 0.1),
                    borderRadius: ctx.radii.lgBorder,
                    border: Border.all(
                      color: AppPalette.a(AppPalette.statusWarning, 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppPalette.statusWarning,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$unreleasedJobs linked cutting job(s) are not yet RELEASED or COMPLETED. Actual sheet COGS reconciliation only includes RELEASED/COMPLETED jobs.',
                          style: ctx.type.sans11.copyWith(
                            color: AppPalette.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              ObsidianModalSection(
                number: '01',
                title: 'Invoice Document Metadata',
                tag: 'BILLING',
                icon: Icons.description_outlined,
                child: Column(
                  children: [
                    TextField(
                      controller: invCtrl,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(ctx).salesInvoiceNumber,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: invoiceType,
                      dropdownColor: AppPalette.surfaceContainerLow,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(ctx).salesInvoiceType,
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
                title: AppLocalizations.of(ctx).salesInventoryDeductionSection,
                tag: 'STOCK LEDGER',
                icon: Icons.inventory_2_outlined,
                accentColor: AppPalette.secondary,
                child: SwitchListTile(
                  value: deductDirectStock,
                  contentPadding: EdgeInsets.zero,
                  title: Text(AppLocalizations.of(ctx).salesDeductDirectStock),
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
    required this.loadingRelations,
    required this.linkedInvoices,
    required this.linkedJobs,
    required this.onUpdateOrder,
    required this.onIssueInvoice,
    required this.onAdvanceStatus,
    this.onCancelOrder,
  });

  final SalesOrderDto order;
  final bool isLoading;
  final bool loadingRelations;
  final List<CustomerInvoiceDto> linkedInvoices;
  final List<CuttingJobSummaryDto> linkedJobs;
  final VoidCallback onUpdateOrder;
  final VoidCallback onIssueInvoice;
  final void Function(String nextStatus) onAdvanceStatus;
  final VoidCallback? onCancelOrder;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final gmHealthy = order.grossMarginPct >= 25.0;

    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // Order Dossier Header
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppPalette.a(AppPalette.primaryContainer, 0.12),
                      borderRadius: context.radii.lgBorder,
                      border: Border.all(
                        color: AppPalette.a(AppPalette.primaryContainer, 0.35),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.precision_manufacturing_outlined,
                      size: 20,
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${order.orderNumber} // PRODUCTION WORKBENCH',
                            style: type.mono16BoldTight.copyWith(
                              color: AppPalette.onSurface,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.a(
                                AppPalette.primaryContainer,
                                0.16,
                              ),
                              borderRadius: context.radii.defaultBorder,
                            ),
                            child: Text(
                              order.status,
                              style: type.mono10.copyWith(
                                color: AppPalette.primaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'CLIENT: ${order.customerName ?? order.customerId} • MODE: ${order.fulfillmentMode}',
                        style: type.mono10.copyWith(color: AppPalette.outline),
                      ),
                    ],
                  ),
                ],
              ),
              if (order.quoteId != null && order.quoteId!.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () =>
                      context.go('/sales/quotes/${order.quoteId}'),
                  icon: const Icon(Icons.link, size: 15),
                  label: Text(
                    order.quoteNumber != null && order.quoteNumber!.isNotEmpty
                        ? 'Quote: ${order.quoteNumber}'
                        : 'Originating Quote',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppPalette.secondary,
                    side: BorderSide(
                      color: AppPalette.a(AppPalette.secondary, 0.4),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // 4-Stage Production Lifecycle Stepper
          _ProductionPipelineStepper(status: order.status),
          const SizedBox(height: 12),
          // 3-Column Responsive Metadata Cards
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 560;
              final cards = [
                _metaCard(
                  context,
                  eyebrow: 'CLIENT ACCOUNT',
                  title: order.customerName ?? order.customerId,
                  sub: order.customerCode.isNotEmpty
                      ? '${order.customerCode} • View Dossier →'
                      : 'ID: ${order.customerId} • View Dossier →',
                  onTap: () =>
                      context.go('/sales/customers/${order.customerId}'),
                ),
                _metaCard(
                  context,
                  eyebrow: 'FULFILLMENT & BRANCH',
                  title: order.fulfillmentMode,
                  sub:
                      'Branch: ${order.branchName.isNotEmpty ? order.branchName : order.branchId}',
                ),
                _metaCard(
                  context,
                  eyebrow: 'REALIZED MARGIN',
                  title: '\$${order.grossMarginAmount.toStringAsFixed(2)} Profit',
                  sub: '${order.grossMarginPct.toStringAsFixed(2)}% GM',
                ),
              ];
              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    cards[0],
                    const SizedBox(height: 8),
                    cards[1],
                    const SizedBox(height: 8),
                    cards[2],
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 10),
                  Expanded(child: cards[1]),
                  const SizedBox(width: 10),
                  Expanded(child: cards[2]),
                ],
              );
            },
          ),
          // Linked Workshop Cutting Jobs (via GET /api/jobs?sales_order_id=...)
          if (loadingRelations ||
              linkedJobs.isNotEmpty ||
              order.spawnedCuttingJobs.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppPalette.a(AppPalette.primaryContainer, 0.06),
                borderRadius: context.radii.lgBorder,
                border: Border.all(
                  color: AppPalette.a(AppPalette.primaryContainer, 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'LINKED 2D CNC CUTTING JOBS (${linkedJobs.isNotEmpty ? linkedJobs.length : order.spawnedCuttingJobs.length})',
                        style: type.mono10.copyWith(
                          color: AppPalette.primaryContainer,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => context.go(
                          '/cutting/jobs?sales_order_id=${order.id}',
                        ),
                        icon: const Icon(Icons.open_in_new, size: 13),
                        label: const Text('View in Queue'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (loadingRelations && linkedJobs.isEmpty)
                    const LinearProgressIndicator(minHeight: 2)
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (linkedJobs.isNotEmpty)
                          for (final job in linkedJobs)
                            InkWell(
                              onTap: () => context
                                  .go('/cutting/jobs/${job.id}/optimize'),
                              borderRadius: context.radii.lgBorder,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: AppPalette.surfaceContainerLowest,
                                  borderRadius: context.radii.lgBorder,
                                  border: Border.all(
                                    color: AppPalette.a(
                                      AppPalette.primaryContainer,
                                      0.4,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.content_cut,
                                      size: 14,
                                      color: AppPalette.primaryContainer,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      job.jobNumber,
                                      style: type.mono11Bold.copyWith(
                                        color: AppPalette.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${job.overallUtilizationPct.toStringAsFixed(0)}% yield',
                                      style: type.mono10.copyWith(
                                        color: AppPalette.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppPalette.a(
                                          AppPalette.statusAvailable,
                                          0.15,
                                        ),
                                        borderRadius:
                                            context.radii.defaultBorder,
                                      ),
                                      child: Text(
                                        job.status,
                                        style: type.mono9Bold.copyWith(
                                          color: AppPalette.statusAvailable,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                        else
                          for (final job in order.spawnedCuttingJobs)
                            InkWell(
                              onTap: () => context
                                  .go('/cutting/jobs/${job['id']}/optimize'),
                              borderRadius: context.radii.lgBorder,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: AppPalette.surfaceContainerLowest,
                                  borderRadius: context.radii.lgBorder,
                                  border: Border.all(
                                    color: AppPalette.a(
                                      AppPalette.primaryContainer,
                                      0.4,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.content_cut,
                                      size: 14,
                                      color: AppPalette.primaryContainer,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${job['job_number'] ?? job['id']}',
                                      style: type.mono11Bold.copyWith(
                                        color: AppPalette.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppPalette.a(
                                          AppPalette.statusAvailable,
                                          0.15,
                                        ),
                                        borderRadius:
                                            context.radii.defaultBorder,
                                      ),
                                      child: Text(
                                        '${job['status'] ?? 'DRAFT'}',
                                        style: type.mono9Bold.copyWith(
                                          color: AppPalette.statusAvailable,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                      ],
                    ),
                ],
              ),
            ),
          ],
          // Linked Customer Invoices (via GET /api/sales/invoices?sales_order_id=...)
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppPalette.a(AppPalette.secondary, 0.06),
              borderRadius: context.radii.lgBorder,
              border: Border.all(
                color: AppPalette.a(AppPalette.secondary, 0.25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'LINKED CUSTOMER INVOICES (${linkedInvoices.length})',
                      style: type.mono10.copyWith(
                        color: AppPalette.secondary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    if (linkedInvoices.isNotEmpty)
                      TextButton.icon(
                        onPressed: () => context.go(
                          '/sales/invoices?sales_order_id=${order.id}',
                        ),
                        icon: const Icon(Icons.open_in_new, size: 13),
                        label: const Text('View All'),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                if (loadingRelations)
                  const LinearProgressIndicator(minHeight: 2)
                else if (linkedInvoices.isEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'No invoices issued for this order yet.',
                        style: type.sans12.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                      if (order.status != 'CANCELLED' &&
                          order.status != 'INVOICED')
                        NeonButton(
                          label: 'Issue Invoice',
                          icon: Icons.receipt_long,
                          dense: true,
                          onPressed: onIssueInvoice,
                        ),
                    ],
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final inv in linkedInvoices)
                        InkWell(
                          onTap: () =>
                              context.go('/sales/invoices/${inv.id}'),
                          borderRadius: context.radii.lgBorder,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.surfaceContainerLowest,
                              borderRadius: context.radii.lgBorder,
                              border: Border.all(
                                color: AppPalette.a(AppPalette.secondary, 0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 14,
                                  color: AppPalette.secondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  inv.invoiceNumber,
                                  style: type.mono11Bold.copyWith(
                                    color: AppPalette.onSurface,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Bal: \$${inv.balanceDue.toStringAsFixed(2)}',
                                  style: type.mono10.copyWith(
                                    color: inv.balanceDue > 0
                                        ? AppPalette.statusWarning
                                        : AppPalette.statusAvailable,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.a(
                                      AppPalette.secondary,
                                      0.15,
                                    ),
                                    borderRadius: context.radii.defaultBorder,
                                  ),
                                  child: Text(
                                    inv.status,
                                    style: type.mono9Bold.copyWith(
                                      color: AppPalette.secondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Order Lines Header
          Row(
            children: [
              Text(
                'Order Line Items',
                style: type.sans14.copyWith(
                  color: AppPalette.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerHigh,
                  borderRadius: context.radii.defaultBorder,
                ),
                child: Text(
                  '${order.lines.length} LINES',
                  style: type.mono10.copyWith(
                    color: AppPalette.onSurfaceVariant,
                  ),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: AppPalette.a(AppPalette.surfaceContainerLow, 0.7),
              border: const Border(
                top: BorderSide(color: AppPalette.glassStroke),
                bottom: BorderSide(color: AppPalette.glassStroke),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text('#',
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                SizedBox(
                  width: 110,
                  child: Text('TYPE / SKU',
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                Expanded(
                  child: Text('SPECIFICATION',
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                SizedBox(
                  width: 72,
                  child: Text('UNIT COGS',
                      textAlign: TextAlign.right,
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                SizedBox(
                  width: 72,
                  child: Text('UNIT SELL',
                      textAlign: TextAlign.right,
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                SizedBox(
                  width: 82,
                  child: Text('SUBTOTAL',
                      textAlign: TextAlign.right,
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 84,
                  child: Text('CNC',
                      textAlign: TextAlign.center,
                      style: type.mono10.copyWith(color: AppPalette.outline)),
                ),
              ],
            ),
          ),
          order.lines.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No line items attached.',
                      style: type.sans12.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: order.lines.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      color: AppPalette.glassStroke,
                    ),
                    itemBuilder: (_, i) {
                      final line = order.lines[i];
                      final linkedJobId = line.linkedCuttingJobId;
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 30,
                              child: Text(
                                (i + 1).toString().padLeft(2, '0'),
                                style: type.mono11.copyWith(
                                  color: AppPalette.outline,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 110,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    line.itemCode.isNotEmpty
                                        ? line.itemCode
                                        : line.lineType,
                                    style: type.sans12.copyWith(
                                      color: AppPalette.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    line.lineType,
                                    style: type.mono10.copyWith(
                                      color: AppPalette.outline,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    line.description.isNotEmpty
                                        ? line.description
                                        : 'Line ${i + 1}',
                                    style: type.sans12.copyWith(
                                      color: AppPalette.onSurface,
                                    ),
                                  ),
                                  Text(
                                    line.areaM2 > 0
                                        ? '${line.areaM2.toStringAsFixed(2)} m² • Qty ${line.quantity}'
                                        : 'Qty ${line.quantity}',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 72,
                              child: Text(
                                '\$${line.unitCogs.toStringAsFixed(2)}',
                                textAlign: TextAlign.right,
                                style: type.mono11.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 72,
                              child: Text(
                                '\$${line.unitSellPrice.toStringAsFixed(2)}',
                                textAlign: TextAlign.right,
                                style: type.mono11.copyWith(
                                  color: AppPalette.onSurface,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 82,
                              child: Text(
                                '\$${line.lineTotal.toStringAsFixed(2)}',
                                textAlign: TextAlign.right,
                                style: type.mono12.copyWith(
                                  color: AppPalette.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 84,
                              child: linkedJobId != null &&
                                      linkedJobId.isNotEmpty
                                  ? NeonButton(
                                      label: AppLocalizations.of(context).salesOptimize,
                                      icon: Icons.grid_view,
                                      dense: true,
                                      onPressed: () => context.go(
                                        '/cutting/jobs/$linkedJobId/optimize',
                                      ),
                                    )
                                  : Center(
                                      child: Text(
                                        'DIRECT',
                                        style: type.mono9.copyWith(
                                          color: AppPalette.outline,
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          const SizedBox(height: 10),
          // Financial Summary Footer
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppPalette.surfaceContainerLow,
              borderRadius: context.radii.lgBorder,
              border: Border.all(color: AppPalette.glassStroke),
            ),
            child: Wrap(
              spacing: 18,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 20,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ACTUAL COGS',
                          style: type.mono10.copyWith(color: AppPalette.outline),
                        ),
                        Text(
                          '\$${order.actualCogs.toStringAsFixed(2)} USD',
                          style: type.mono12Bold.copyWith(
                            color: AppPalette.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REALIZED GROSS MARGIN',
                          style: type.mono10.copyWith(color: AppPalette.outline),
                        ),
                        Text(
                          '${order.grossMarginPct.toStringAsFixed(2)}% GM',
                          style: type.mono12Bold.copyWith(
                            color: gmHealthy
                                ? AppPalette.statusAvailable
                                : AppPalette.statusWarning,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'COMMITTED ORDER TOTAL:  ',
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                    Text(
                      '\$${order.totalAmount.toStringAsFixed(2)}',
                      style: type.mono16BoldTight.copyWith(
                        color: AppPalette.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Inspector Bottom Action Cockpit
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppPalette.a(AppPalette.surfaceContainerLowest, 0.92),
              borderRadius: context.radii.lgBorder,
              border: Border.all(color: AppPalette.glassStroke),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    NeonButton(
                      label: AppLocalizations.of(context).salesUpdateOrder,
                      icon: Icons.edit_calendar_outlined,
                      dense: true,
                      onPressed: const {'CANCELLED', 'INVOICED'}
                              .contains(order.status.toUpperCase())
                          ? null
                          : onUpdateOrder,
                    ),
                    if (order.status == 'CONFIRMED')
                      NeonButton(
                        label: AppLocalizations.of(context).salesStartProduction,
                        icon: Icons.play_arrow,
                        dense: true,
                        onPressed: () => onAdvanceStatus('IN_PRODUCTION'),
                      )
                    else if (order.status == 'IN_PRODUCTION')
                      NeonButton(
                        label: AppLocalizations.of(context).salesMarkReadyDispatch,
                        icon: Icons.local_shipping_outlined,
                        dense: true,
                        onPressed: () => onAdvanceStatus('READY_FOR_DISPATCH'),
                      )
                    else if (order.status == 'READY_FOR_DISPATCH' ||
                        order.status == 'READY')
                      NeonButton(
                        label: AppLocalizations.of(context).salesMarkDelivered,
                        icon: Icons.done_all,
                        dense: true,
                        onPressed: () => onAdvanceStatus('DELIVERED'),
                      ),
                  ],
                ),
                Wrap(
                  spacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (onCancelOrder != null &&
                        !const {
                          'DELIVERED',
                          'INVOICED',
                          'COMPLETED',
                          'CANCELLED',
                        }.contains(order.status.toUpperCase()))
                      TextButton(
                        onPressed: onCancelOrder,
                        child: Text(
                          'Cancel Order',
                          style: type.sans12.copyWith(
                            color: AppPalette.statusOccupied,
                          ),
                        ),
                      ),
                    NeonButton(
                      label: AppLocalizations.of(context).salesIssueTaxInvoice,
                      icon: Icons.receipt_long,
                      variant: NeonButtonVariant.primary,
                      onPressed: const {'CANCELLED', 'INVOICED'}
                              .contains(order.status.toUpperCase())
                          ? null
                          : onIssueInvoice,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _metaCard(
    BuildContext context, {
    required String eyebrow,
    required String title,
    required String sub,
    VoidCallback? onTap,
  }) {
    final type = context.type;
    final card = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLow,
        borderRadius: context.radii.lgBorder,
        border: Border.all(
          color: onTap != null
              ? AppPalette.a(AppPalette.primaryContainer, 0.35)
              : AppPalette.glassStroke,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: type.mono10.copyWith(color: AppPalette.outline),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: type.sans12.copyWith(
              color: onTap != null
                  ? AppPalette.primaryContainer
                  : AppPalette.onSurface,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
    if (onTap == null) return card;
    return InkWell(
      onTap: onTap,
      borderRadius: context.radii.lgBorder,
      child: card,
    );
  }
}

class _ProductionPipelineStepper extends StatelessWidget {
  const _ProductionPipelineStepper({required this.status});
  final String status;

  static const _stages = [
    ('CONFIRMED', 'Confirmed'),
    ('IN_PRODUCTION', 'In Production'),
    ('READY_FOR_DISPATCH', 'Ready Dispatch'),
    ('DELIVERED', 'Delivered / Invoiced'),
  ];

  int get _activeIndex {
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
        return 0;
      case 'IN_PRODUCTION':
        return 1;
      case 'READY_FOR_DISPATCH':
      case 'READY':
        return 2;
      case 'DELIVERED':
      case 'INVOICED':
      case 'COMPLETED':
        return 3;
      default:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final activeIdx = _activeIndex;
    final cancelled = status.toUpperCase() == 'CANCELLED';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        borderRadius: context.radii.lgBorder,
        border: Border.all(
          color: cancelled
              ? AppPalette.a(AppPalette.statusOccupied, 0.4)
              : AppPalette.glassStroke,
        ),
      ),
      child: cancelled
          ? Row(
              children: [
                const Icon(
                  Icons.cancel_outlined,
                  size: 16,
                  color: AppPalette.statusOccupied,
                ),
                const SizedBox(width: 8),
                Text(
                  'ORDER CANCELLED — PRODUCTION QUEUE RELEASED',
                  style: type.mono10.copyWith(
                    color: AppPalette.statusOccupied,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                for (var i = 0; i < _stages.length; i++) ...[
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: i <= activeIdx
                                ? AppPalette.primaryContainer
                                : AppPalette.surfaceContainerHigh,
                            shape: BoxShape.circle,
                            boxShadow: i == activeIdx
                                ? AppShadows.glow(
                                    AppPalette.primaryContainer,
                                    8,
                                    opacity: 0.5,
                                  )
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            i < activeIdx
                                ? Icons.check
                                : i == activeIdx
                                    ? Icons.bolt
                                    : Icons.circle_outlined,
                            size: 12,
                            color: i <= activeIdx
                                ? AppPalette.onPrimaryContainer
                                : AppPalette.outline,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _stages[i].$2,
                            style: type.mono10.copyWith(
                              color: i <= activeIdx
                                  ? AppPalette.primary
                                  : AppPalette.outline,
                              fontWeight: i == activeIdx
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < _stages.length - 1)
                    Container(
                      width: 18,
                      height: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      color: i < activeIdx
                          ? AppPalette.primaryContainer
                          : AppPalette.surfaceContainerHigh,
                    ),
                ],
              ],
            ),
    );
  }
}
