import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/procurement_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/cash_carry_tender_modal.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/procurement_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_confirm_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:go_router/go_router.dart';

/// Next-Gen Procurement Command Hub (`/procurement`).
class ProcurementHubPage extends StatelessWidget {
  const ProcurementHubPage({
    super.key,
    required this.client,
    this.initialPoId,
    this.initialSupplierId,
  });
  final GlassAluApiClient client;
  final String? initialPoId;
  final String? initialSupplierId;

  @override
  Widget build(BuildContext context) {
    final branchId = context.read<BranchContextCubit>().state.activeBranchId;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = ProcurementCubit(client)..load(branchId: branchId);
            if (initialPoId != null && initialPoId!.isNotEmpty) {
              cubit.loadPurchaseOrderDetail(initialPoId!);
            }
            return cubit;
          },
        ),
        BlocProvider(
          create: (_) {
            final cubit = PurchaseOrderListCubit(client, branchId: branchId);
            if (initialSupplierId != null && initialSupplierId!.isNotEmpty) {
              cubit.setFilter('supplier_id', initialSupplierId);
            } else {
              cubit.load();
            }
            return cubit;
          },
        ),
      ],
      child: _ProcurementHubView(initialPoId: initialPoId),
    );
  }
}

class _ProcurementHubView extends StatefulWidget {
  const _ProcurementHubView({this.initialPoId});
  final String? initialPoId;

  @override
  State<_ProcurementHubView> createState() => _ProcurementHubViewState();
}

class _ProcurementHubViewState extends State<_ProcurementHubView> {
  late String? _selectedPoId = widget.initialPoId;

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'RECEIVED':
      case 'APPROVED':
        return StatusTone.available;
      case 'CANCELLED':
        return StatusTone.occupied;
      case 'PARTIAL':
      case 'PARTIALLY_RECEIVED':
        return StatusTone.warning;
      default:
        return StatusTone.cyan;
    }
  }

  Color _statusAccent(String status) {
    switch (status.toUpperCase()) {
      case 'RECEIVED':
      case 'APPROVED':
        return AppPalette.statusAvailable;
      case 'CANCELLED':
        return AppPalette.statusOccupied;
      case 'PARTIAL':
      case 'PARTIALLY_RECEIVED':
        return AppPalette.statusWarning;
      default:
        return AppPalette.primaryContainer;
    }
  }

  bool _isCashMode(String mode, String? cashTenderRef) {
    final upper = mode.toUpperCase();
    return upper.contains('CASH') ||
        (cashTenderRef != null && cashTenderRef.isNotEmpty);
  }

  String _shortTimestamp(String raw) {
    if (raw.length >= 16) {
      return raw.substring(0, 16).replaceFirst('T', ' ');
    }
    return raw;
  }

  String _isoDate(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  void _selectPo(ProcurementCubit cubit, PurchaseOrderSummaryDto po) {
    setState(() => _selectedPoId = po.id);
    cubit.loadPurchaseOrderDetail(po.id);
  }

  Future<void> _openCashAndCarryModal() async {
    final procCubit = context.read<ProcurementCubit>();
    final poListCubit = context.read<PurchaseOrderListCubit>();

    final receipt = await showObsidianModal<GrnReceiptDto?>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: procCubit,
        child: const CashCarryTenderModal(),
      ),
    );

    if (receipt != null && mounted) {
      AppSnack.show(
        context,
        'Cash & Carry ${receipt.grnNumber} settled (\$${receipt.totalReceivedCost.toStringAsFixed(2)}).',
        AppSnackSeverity.success,
      );
      await poListCubit.load(page: 1);
      if (!mounted) return;
      setState(() => _selectedPoId = receipt.poId);
      await procCubit.loadPurchaseOrderDetail(receipt.poId);
    }
  }

  Future<void> _pickDateRange(
    BuildContext context,
    PurchaseOrderListCubit poCubit,
    PageFilterQuery query,
  ) async {
    final now = DateTime.now();
    final initialStart = query.startDate != null
        ? DateTime.tryParse(query.startDate!)
        : now.subtract(const Duration(days: 30));
    final initialEnd =
        query.endDate != null ? DateTime.tryParse(query.endDate!) : now;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 2),
      initialDateRange: (initialStart != null && initialEnd != null)
          ? DateTimeRange(start: initialStart, end: initialEnd)
          : null,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppPalette.primaryContainer,
            onPrimary: AppPalette.onPrimary,
            surface: AppPalette.surfaceContainer,
            onSurface: AppPalette.onSurface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    poCubit.setDateRange(_isoDate(picked.start), _isoDate(picked.end));
  }

  Future<void> _showEditPoModal(
    BuildContext context,
    ProcurementCubit procCubit,
    PurchaseOrderListCubit poListCubit,
    PurchaseOrderDetailDto detail,
  ) async {
    final notesCtrl = TextEditingController(text: detail.notes ?? '');
    var status = detail.status.toUpperCase();
    final statusOptions = <String>[
      'DRAFT',
      'APPROVED',
      'PARTIALLY_RECEIVED',
      'RECEIVED',
      'CANCELLED',
      if (!{
        'DRAFT',
        'APPROVED',
        'PARTIALLY_RECEIVED',
        'RECEIVED',
        'CANCELLED',
      }.contains(status))
        status,
    ];

    final ok = await showObsidianModal<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Modify Purchase Order',
          subtitle: detail.poNumber,
          icon: Icons.edit_outlined,
          endpointTag: 'PUT /api/procurement/purchase-orders/${detail.id}',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Save Changes',
          onPrimary: () => Navigator.of(ctx).pop(true),
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: status,
                dropdownColor: AppPalette.surfaceContainer,
                decoration: const InputDecoration(labelText: 'Order Status'),
                items: statusOptions
                    .map(
                      (s) => DropdownMenuItem(value: s, child: Text(s)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => status = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Procurement Notes',
                  hintText: 'Delivery instructions, vendor terms, etc.',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true) {
      final updated = await procCubit.updatePurchaseOrder(
        detail.id,
        UpdatePurchaseOrderReq(
          status: status,
          notes: notesCtrl.text.trim(),
        ),
      );
      if (updated) {
        await poListCubit.load();
      }
    }
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final procCubit = context.read<ProcurementCubit>();
    final poListCubit = context.read<PurchaseOrderListCubit>();

    return MultiBlocListener(
      listeners: [
        BlocListener<BranchContextCubit, BranchContextState>(
          listenWhen: (p, c) => p.activeBranchId != c.activeBranchId,
          listener: (_, bState) {
            procCubit.load(branchId: bState.activeBranchId);
            poListCubit.setFilter('branch_id', bState.activeBranchId);
          },
        ),
        BlocListener<ProcurementCubit, ProcurementState>(
          listener: (context, state) {
            if (state.feedbackMessage != null) {
              AppSnack.show(
                context,
                state.feedbackMessage!,
                state.feedbackSeverity ?? AppSnackSeverity.info,
              );
              procCubit.clearFeedback();
            }
          },
        ),
        BlocListener<PurchaseOrderListCubit,
            PaginatedState<PurchaseOrderSummaryDto>>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnack.show(
                context,
                state.errorMessage!,
                state.errorSeverity ?? AppSnackSeverity.error,
              );
              poListCubit.clearError();
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openCashAndCarryModal,
          backgroundColor: AppPalette.statusWarning,
          foregroundColor: AppPalette.onPrimary,
          icon: const Icon(Icons.bolt),
          label: Text(
            l10n.procCashAndCarry,
            style: type.mono12Bold.copyWith(color: AppPalette.onPrimary),
          ),
        ),
        body: BlocBuilder<ProcurementCubit, ProcurementState>(
          builder: (context, procState) {
            return BlocBuilder<PurchaseOrderListCubit,
                PaginatedState<PurchaseOrderSummaryDto>>(
              builder: (context, poState) {
                final totalValue = procState.purchaseOrders
                    .fold<double>(0, (s, p) => s + p.totalAmount);
                final openCount = procState.purchaseOrders
                    .where((p) =>
                        p.status == 'DRAFT' ||
                        p.status == 'APPROVED' ||
                        p.status == 'PARTIALLY_RECEIVED' ||
                        p.status == 'PARTIAL')
                    .length;
                final pendingAp = procState.supplierInvoices
                    .where((i) => i.status != 'PAID' && i.status != 'VOID')
                    .fold<double>(0, (s, i) => s + (i.totalAmount - i.paidAmount));

                return ObsidianMasterDetail(
                  hasSelection: _selectedPoId != null,
                  onBackToMaster: () => setState(() => _selectedPoId = null),
                  masterWidth: 520,
                  header: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ProcurementSubnavBar(currentRoute: '/procurement'),
                      const SizedBox(height: 10),
                      ObsidianPageHeader(
                        breadcrumb:
                            'PROCUREMENT & AP / PURCHASE ORDER COMMAND HUB',
                        title: l10n.navProcurement,
                        rbacPills: const [
                          ObsidianRbacPill(
                            label: 'ROLE::SUPERVISOR+',
                            color: AppPalette.secondary,
                          ),
                          ObsidianRbacPill(
                            label: 'ACID PO → GRN → AP',
                            color: AppPalette.statusAvailable,
                          ),
                        ],
                        actions: [
                          NeonButton(
                            label: l10n.procNewPoTitle,
                            icon: Icons.add,
                            variant: NeonButtonVariant.primary,
                            dense: true,
                            onPressed: () =>
                                context.go('/procurement/orders/new'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  kpiStrip: VitreousKpiGrid(
                    items: [
                      VitreousKpiItem(
                        label: l10n.procOpenPos,
                        value: '$openCount',
                        icon: Icons.inventory_2_outlined,
                        accentColor: AppPalette.primary,
                        footerLeft:
                            '${procState.purchaseOrders.length} total POs',
                        footerRight: 'ACTIVE PIPELINE',
                        footerRightColor: AppPalette.primaryContainer,
                      ),
                      VitreousKpiItem(
                        label: l10n.procGrnReceipts,
                        value: '${procState.grns.length}',
                        icon: Icons.local_shipping_outlined,
                        accentColor: AppPalette.statusWarning,
                        footerLeft: 'Dock unloading logs',
                        footerRight: 'BAY SYNCED',
                      ),
                      VitreousKpiItem(
                        label: l10n.procTotalPoVolume,
                        value: '\$${totalValue.toStringAsFixed(0)}',
                        icon: Icons.fact_check_outlined,
                        accentColor: AppPalette.secondary,
                        footerLeft: 'Cumulative committed',
                        footerRight: '3-WAY MATCH',
                      ),
                      VitreousKpiItem(
                        label: l10n.procOpenApBalance,
                        value: '\$${pendingAp.toStringAsFixed(0)}',
                        icon: Icons.verified_outlined,
                        accentColor: pendingAp > 0
                            ? AppPalette.statusWarning
                            : AppPalette.statusAvailable,
                        footerLeft:
                            '${procState.supplierInvoices.length} supplier bills',
                        footerRight: pendingAp > 0 ? 'DUE' : 'SETTLED',
                      ),
                    ],
                  ),
                  master: _buildMasterPanel(
                    context,
                    procState,
                    poState,
                    procCubit,
                    poListCubit,
                  ),
                  detail: _buildDetailPanel(
                    context,
                    procState,
                    procCubit,
                    poListCubit,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildMasterPanel(
    BuildContext context,
    ProcurementState procState,
    PaginatedState<PurchaseOrderSummaryDto> poState,
    ProcurementCubit procCubit,
    PurchaseOrderListCubit poListCubit,
  ) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final meta = poState.meta;
    final activeStatus = (poState.filters['status'] as String?) ?? 'ALL';
    final activeBranch = poState.filters['branch_id'] as String?;
    final activeSupplier = poState.filters['supplier_id'] as String?;
    final hasDateRange =
        poState.query.startDate != null || poState.query.endDate != null;
    final sortKey =
        '${poState.query.sortBy ?? 'created_at'}:${poState.query.sortOrder ?? 'desc'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ObsidianFilterBar(
          searchHint: l10n.procSearchPoHint,
          onSearchChanged: poListCubit.setSearch,
          onRefresh: () => poListCubit.load(),
          filterChips: [
            for (final st in const [
              'ALL',
              'DRAFT',
              'APPROVED',
              'PARTIALLY_RECEIVED',
              'RECEIVED',
              'CANCELLED',
            ])
              ChipBadge(
                label: st == 'PARTIALLY_RECEIVED' ? 'PARTIAL' : st,
                tone: st == 'ALL' ? StatusTone.cyan : _statusTone(st),
                selected: activeStatus == st,
                onTap: () => poListCubit.setFilter(
                  'status',
                  st == 'ALL' ? null : st,
                ),
              ),
            _compactDropdownFilter(
              context,
              label: 'Branch',
              value: activeBranch,
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All Branches'),
                ),
                ...procState.branches.map(
                  (b) => DropdownMenuItem<String?>(
                    value: b.id,
                    child: Text('${b.code} — ${b.name}'),
                  ),
                ),
              ],
              onChanged: (v) => poListCubit.setFilter('branch_id', v),
            ),
            _compactDropdownFilter(
              context,
              label: 'Supplier',
              value: activeSupplier,
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All Suppliers'),
                ),
                ...procState.suppliers.map(
                  (s) => DropdownMenuItem<String?>(
                    value: s.id,
                    child: Text('${s.code} — ${s.name}'),
                  ),
                ),
              ],
              onChanged: (v) => poListCubit.setFilter('supplier_id', v),
            ),
            _compactDropdownFilter(
              context,
              label: 'Sort',
              value: sortKey,
              items: const [
                DropdownMenuItem(
                  value: 'created_at:desc',
                  child: Text('Sort: Newest'),
                ),
                DropdownMenuItem(
                  value: 'created_at:asc',
                  child: Text('Sort: Oldest'),
                ),
                DropdownMenuItem(
                  value: 'total_amount:desc',
                  child: Text('Sort: Highest Value'),
                ),
                DropdownMenuItem(
                  value: 'po_number:asc',
                  child: Text('Sort: PO # A-Z'),
                ),
              ],
              onChanged: (v) {
                if (v == null) return;
                final parts = v.split(':');
                poListCubit.setSort(parts[0], parts[1]);
              },
            ),
            ActionChip(
              avatar: Icon(
                hasDateRange ? Icons.event_available : Icons.date_range,
                size: 14,
                color: hasDateRange
                    ? AppPalette.primaryContainer
                    : AppPalette.onSurfaceVariant,
              ),
              label: Text(
                hasDateRange
                    ? '${poState.query.startDate ?? ''} → ${poState.query.endDate ?? ''}'
                    : 'Date Range',
                style: type.mono10.copyWith(
                  color: hasDateRange
                      ? AppPalette.primaryContainer
                      : AppPalette.onSurfaceVariant,
                ),
              ),
              backgroundColor: hasDateRange
                  ? AppPalette.a(AppPalette.primaryContainer, 0.14)
                  : AppPalette.surfaceContainerLowest,
              side: BorderSide(
                color: hasDateRange
                    ? AppPalette.primaryContainer
                    : AppPalette.glassStroke,
              ),
              onPressed: () =>
                  _pickDateRange(context, poListCubit, poState.query),
            ),
            if (hasDateRange)
              ActionChip(
                label: Text(
                  'Clear Dates',
                  style: type.mono10.copyWith(color: AppPalette.statusWarning),
                ),
                backgroundColor: AppPalette.surfaceContainerLowest,
                side: const BorderSide(color: AppPalette.glassStroke),
                onPressed: () => poListCubit.setDateRange(null, null),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: poState.isLoading && poState.items.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : poState.items.isEmpty
                  ? GlassPanel(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No Purchase Orders match the active filters.',
                          textAlign: TextAlign.center,
                          style: type.sans13.copyWith(
                            color: AppPalette.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: poState.items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final po = poState.items[idx];
                        final supName = po.supplierName.isNotEmpty
                            ? po.supplierName
                            : procState.suppliers
                                    .where((s) => s.id == po.supplierId)
                                    .map((s) => s.name)
                                    .firstOrNull ??
                                po.supplierId;
                        final branchLabel = po.branchName.isNotEmpty
                            ? po.branchName
                            : procState.branches
                                    .where((b) => b.id == po.branchId)
                                    .map((b) => b.code)
                                    .firstOrNull ??
                                po.branchId;
                        final isCash =
                            _isCashMode(po.procurementMode, po.cashTenderRef);

                        return _PoListCard(
                          selected: _selectedPoId == po.id,
                          poNumber: po.poNumber,
                          status: po.status,
                          statusTone: _statusTone(po.status),
                          accentColor: _statusAccent(po.status),
                          isCashAndCarry: isCash,
                          supplierLabel: supName,
                          supplierCode: po.supplierCode,
                          branchLabel: branchLabel,
                          cashTenderRef: po.cashTenderRef,
                          createdByName: po.createdByName.isNotEmpty
                              ? po.createdByName
                              : po.createdBy,
                          timestamp: _shortTimestamp(po.createdAt),
                          totalAmount: po.totalAmount,
                          onTap: () => _selectPo(procCubit, po),
                        );
                      },
                    ),
        ),
        if (meta != null) ...[
          const SizedBox(height: 8),
          _buildPaginationFooter(context, meta, poListCubit),
        ],
      ],
    );
  }

  Widget _compactDropdownFilter(
    BuildContext context, {
    required String label,
    required String? value,
    required List<DropdownMenuItem<String?>> items,
    required ValueChanged<String?> onChanged,
  }) {
    final type = context.type;
    final hasValue = value != null && value.isNotEmpty;
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: hasValue
            ? AppPalette.a(AppPalette.primaryContainer, 0.14)
            : AppPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasValue
              ? AppPalette.primaryContainer
              : AppPalette.glassStroke,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: items.any((i) => i.value == value) ? value : null,
          dropdownColor: AppPalette.surfaceContainer,
          icon: Icon(
            Icons.keyboard_arrow_down,
            size: 16,
            color: hasValue
                ? AppPalette.primaryContainer
                : AppPalette.onSurfaceVariant,
          ),
          style: type.mono10.copyWith(
            color: hasValue
                ? AppPalette.primaryContainer
                : AppPalette.onSurfaceVariant,
          ),
          hint: Text(label, style: type.mono10),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildPaginationFooter(
    BuildContext context,
    PaginationMeta meta,
    PurchaseOrderListCubit poListCubit,
  ) {
    final type = context.type;
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'PAGE ${meta.page} OF ${meta.totalPages} • ${meta.total} TOTAL',
            style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
          ),
          Row(
            children: [
              IconButton(
                tooltip: 'Previous page',
                visualDensity: VisualDensity.compact,
                onPressed: meta.page > 1
                    ? () => poListCubit.load(page: meta.page - 1)
                    : null,
                icon: const Icon(Icons.chevron_left, size: 18),
              ),
              IconButton(
                tooltip: 'Next page',
                visualDensity: VisualDensity.compact,
                onPressed: meta.page < meta.totalPages
                    ? () => poListCubit.load(page: meta.page + 1)
                    : null,
                icon: const Icon(Icons.chevron_right, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailPanel(
    BuildContext context,
    ProcurementState procState,
    ProcurementCubit procCubit,
    PurchaseOrderListCubit poListCubit,
  ) {
    final type = context.type;
    final radii = context.radii;

    if (_selectedPoId == null) {
      return GlassPanel(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppPalette.a(AppPalette.primaryContainer, 0.12),
                    border: Border.all(
                      color: AppPalette.a(AppPalette.primaryContainer, 0.35),
                    ),
                  ),
                  child: const Icon(
                    Icons.assignment_outlined,
                    size: 28,
                    color: AppPalette.primaryContainer,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'SELECT A PURCHASE ORDER',
                  style: type.mono12Bold.copyWith(
                    color: AppPalette.onSurface,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose a Purchase Order from the left ledger to inspect line-item fulfillment, dimensions, and lifecycle actions.',
                  textAlign: TextAlign.center,
                  style: type.sans12.copyWith(
                    color: AppPalette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final detail = procState.selectedPoDetail?.id == _selectedPoId
        ? procState.selectedPoDetail
        : null;

    if (procState.isDetailLoading && detail == null) {
      return const GlassPanel(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (detail == null) {
      return GlassPanel(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            'Unable to load Purchase Order detail.',
            style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
          ),
        ),
      );
    }

    final isCash = _isCashMode(detail.procurementMode, detail.cashTenderRef);
    final accent = _statusAccent(detail.status);
    final totalOrdered =
        detail.lines.fold<int>(0, (s, l) => s + l.orderedQty);
    final totalReceived =
        detail.lines.fold<int>(0, (s, l) => s + l.receivedQty);
    final fulfillmentPct = totalOrdered > 0
        ? (totalReceived / totalOrdered * 100.0).clamp(0.0, 100.0)
        : 0.0;

    final canApprove = detail.status == 'DRAFT';
    final canReceive = detail.status == 'APPROVED' ||
        detail.status == 'PARTIAL' ||
        detail.status == 'PARTIALLY_RECEIVED';
    final canCancel = detail.status == 'DRAFT' || detail.status == 'APPROVED';

    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppPalette.a(accent, 0.14),
                    AppPalette.surfaceContainerLowest,
                  ],
                ),
                borderRadius: radii.defaultBorder,
                border: Border.all(color: AppPalette.a(accent, 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            StatusBadge(
                              label: isCash ? 'CASH & CARRY' : 'STANDARD PO',
                              tone: isCash
                                  ? StatusTone.warning
                                  : StatusTone.cyan,
                            ),
                            StatusBadge(
                              label: detail.status,
                              tone: _statusTone(detail.status),
                            ),
                            StatusBadge(
                              label: detail.branchName.isNotEmpty
                                  ? detail.branchName
                                  : detail.branchId,
                              tone: StatusTone.neutral,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '\$${detail.totalAmount.toStringAsFixed(2)}',
                        style: type.mono16BoldTight.copyWith(
                          fontSize: 20,
                          color: AppPalette.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    detail.poNumber,
                    style: type.sans18.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      _metaPill(
                        context,
                        Icons.storefront_outlined,
                        detail.supplierName.isNotEmpty
                            ? '${detail.supplierName}${detail.supplierCode.isNotEmpty ? ' (${detail.supplierCode})' : ''}'
                            : detail.supplierId,
                      ),
                      _metaPill(
                        context,
                        Icons.person_outline,
                        'By: ${detail.createdByName.isNotEmpty ? detail.createdByName : detail.createdBy}',
                      ),
                      _metaPill(
                        context,
                        Icons.schedule,
                        _shortTimestamp(detail.createdAt),
                      ),
                      if (detail.approvedAt != null &&
                          detail.approvedAt!.isNotEmpty)
                        _metaPill(
                          context,
                          Icons.verified_outlined,
                          'Approved: ${_shortTimestamp(detail.approvedAt!)}',
                        ),
                      if (detail.cashTenderRef != null &&
                          detail.cashTenderRef!.isNotEmpty)
                        _metaPill(
                          context,
                          Icons.flash_on_outlined,
                          'Ref: ${detail.cashTenderRef}',
                        ),
                    ],
                  ),
                  if (detail.notes != null && detail.notes!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.a(AppPalette.surfaceContainer, 0.7),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppPalette.glassStroke),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.notes_outlined,
                            size: 14,
                            color: AppPalette.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              detail.notes!,
                              style: type.sans12.copyWith(
                                color: AppPalette.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Lifecycle Stepper
            _LifecycleStepper(status: detail.status),
            const SizedBox(height: 12),
            // Telemetry KPI Strip
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final cols = w >= 460 ? 3 : (w >= 300 ? 2 : 1);
                final cardWidth =
                    ((w - (cols - 1) * 8) / cols).clamp(130.0, 420.0);
                final tiles = [
                  ObsidianKpiTile(
                    eyebrow: 'LINE ITEMS',
                    value: '${detail.lines.length}',
                    accentColor: AppPalette.primaryContainer,
                    subtitle: detail.procurementMode,
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'UNITS RECEIVED',
                    value: '$totalReceived / $totalOrdered',
                    accentColor: AppPalette.statusAvailable,
                    valueColor: AppPalette.statusAvailable,
                    subtitle: '${(totalOrdered - totalReceived).clamp(0, totalOrdered)} remaining',
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'FULFILLMENT',
                    value: '${fulfillmentPct.toStringAsFixed(0)}%',
                    accentColor: fulfillmentPct >= 100
                        ? AppPalette.statusAvailable
                        : AppPalette.statusWarning,
                    subtitle: detail.status,
                  ),
                ];
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tile in tiles)
                      SizedBox(width: cardWidth, child: tile),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            // Actions Bar
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                NeonButton(
                  label: 'Modify PO',
                  icon: Icons.edit_outlined,
                  variant: NeonButtonVariant.ghost,
                  dense: true,
                  onPressed: () => _showEditPoModal(
                    context,
                    procCubit,
                    poListCubit,
                    detail,
                  ),
                ),
                if (canApprove)
                  NeonButton(
                    label: AppLocalizations.of(context).procApprovePo,
                    icon: Icons.verified_outlined,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () async {
                      await procCubit.approvePo(detail.id);
                      await poListCubit.load();
                    },
                  ),
                if (canReceive)
                  NeonButton(
                    label: AppLocalizations.of(context).procReceiveAtGrn,
                    icon: Icons.local_shipping_outlined,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () =>
                        context.go('/procurement/grn/receive?po_id=${detail.id}'),
                  ),
                NeonButton(
                  label: 'View Invoices',
                  icon: Icons.receipt_long_outlined,
                  dense: true,
                  onPressed: () =>
                      context.go('/procurement/invoices?po_id=${detail.id}'),
                ),
                if (canCancel)
                  NeonButton(
                    label: AppLocalizations.of(context).procCancelPo,
                    icon: Icons.delete_outline,
                    variant: NeonButtonVariant.danger,
                    dense: true,
                    onPressed: () async {
                      final ok = await ObsidianConfirmModal.show(
                        context,
                        title: 'Cancel Purchase Order?',
                        message:
                            'Cancel ${detail.poNumber}? This marks the PO as CANCELLED.',
                        confirmLabel: 'Cancel PO',
                        isDanger: true,
                      );
                      if (ok) {
                        await procCubit.cancelPo(detail.id);
                        await poListCubit.load();
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ORDER LINE ITEMS (${detail.lines.length})',
                  style: type.mono11.copyWith(
                    color: AppPalette.primaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (procState.isDetailLoading)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (detail.lines.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No line items on this Purchase Order.',
                    style: type.sans12.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: detail.lines.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, idx) {
                  final line = detail.lines[idx];
                  final matName = line.materialCode.isNotEmpty
                      ? '${line.materialCode}${line.materialName.isNotEmpty ? ' — ${line.materialName}' : ''}'
                      : procState.materials
                              .where((m) => m.id == line.materialId)
                              .map((m) => '${m.code} — ${m.name}')
                              .firstOrNull ??
                          line.skuOrQr;
                  final pct = line.orderedQty > 0
                      ? (line.receivedQty / line.orderedQty).clamp(0.0, 1.0)
                      : 0.0;
                  final remaining =
                      (line.orderedQty - line.receivedQty).clamp(0, line.orderedQty);
                  final lineTotal = line.orderedQty * line.unitCost;

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceContainerLowest,
                      borderRadius: radii.defaultBorder,
                      border: Border.all(color: AppPalette.glassStroke),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    matName,
                                    style: type.sans13.copyWith(
                                      color: AppPalette.onSurface,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: [
                                      Text(
                                        'SKU: ${line.skuOrQr}',
                                        style: type.mono10.copyWith(
                                          color: AppPalette.primaryContainer,
                                        ),
                                      ),
                                      if (line.widthMm > 0 || line.heightMm > 0)
                                        Text(
                                          '${line.widthMm.toStringAsFixed(0)}×${line.heightMm.toStringAsFixed(0)} mm',
                                          style: type.mono10.copyWith(
                                            color: AppPalette.onSurfaceVariant,
                                          ),
                                        ),
                                      if (line.lengthMm > 0)
                                        Text(
                                          'Len: ${line.lengthMm.toStringAsFixed(0)} mm',
                                          style: type.mono10.copyWith(
                                            color: AppPalette.onSurfaceVariant,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '\$${lineTotal.toStringAsFixed(2)}',
                                  style: type.mono12Bold.copyWith(
                                    color: AppPalette.primary,
                                  ),
                                ),
                                Text(
                                  '@ \$${line.unitCost.toStringAsFixed(2)} / unit',
                                  style: type.mono10.copyWith(
                                    color: AppPalette.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: radii.fullBorder,
                          child: LinearProgressIndicator(
                            value: pct,
                            minHeight: 5,
                            backgroundColor: AppPalette.trackBg,
                            valueColor: AlwaysStoppedAnimation(
                              pct >= 1.0
                                  ? AppPalette.statusAvailable
                                  : AppPalette.primaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'ORDERED: ${line.orderedQty}',
                              style: type.mono10.copyWith(
                                color: AppPalette.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              'RECEIVED: ${line.receivedQty}',
                              style: type.mono10.copyWith(
                                color: AppPalette.statusAvailable,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'REMAINING: $remaining',
                              style: type.mono10.copyWith(
                                color: remaining > 0
                                    ? AppPalette.statusWarning
                                    : AppPalette.outline,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _metaPill(BuildContext context, IconData icon, String text) {
    final type = context.type;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppPalette.onSurfaceVariant),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _PoListCard extends StatelessWidget {
  const _PoListCard({
    required this.selected,
    required this.poNumber,
    required this.status,
    required this.statusTone,
    required this.accentColor,
    required this.isCashAndCarry,
    required this.supplierLabel,
    required this.supplierCode,
    required this.branchLabel,
    this.cashTenderRef,
    required this.createdByName,
    required this.timestamp,
    required this.totalAmount,
    required this.onTap,
  });

  final bool selected;
  final String poNumber;
  final String status;
  final StatusTone statusTone;
  final Color accentColor;
  final bool isCashAndCarry;
  final String supplierLabel;
  final String supplierCode;
  final String branchLabel;
  final String? cashTenderRef;
  final String createdByName;
  final String timestamp;
  final double totalAmount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: selected
                ? AppPalette.surfaceContainerHigh
                : AppPalette.surfaceContainer,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppPalette.a(accentColor, 0.7)
                  : AppPalette.glassStroke,
              width: selected ? 1.4 : 1.0,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppPalette.a(accentColor, 0.20),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Line 1: PO Number + PO Type Badge + Status Badge
              Row(
                children: [
                  Expanded(
                    child: Text(
                      poNumber,
                      overflow: TextOverflow.ellipsis,
                      style: type.mono16BoldTight.copyWith(
                        color: selected
                            ? AppPalette.primaryContainer
                            : AppPalette.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  StatusBadge(
                    label: isCashAndCarry ? 'CASH & CARRY' : 'STANDARD PO',
                    tone:
                        isCashAndCarry ? StatusTone.warning : StatusTone.cyan,
                  ),
                  const SizedBox(width: 6),
                  StatusBadge(label: status, tone: statusTone),
                ],
              ),
              const SizedBox(height: 12),
              // Card Body: Supplier + Total Amount
              Row(
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    size: 16,
                    color: AppPalette.primaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      supplierCode.isNotEmpty
                          ? '$supplierLabel ($supplierCode)'
                          : supplierLabel,
                      overflow: TextOverflow.ellipsis,
                      style: type.sans14.copyWith(
                        color: AppPalette.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '\$${totalAmount.toStringAsFixed(2)}',
                    style: type.mono16BoldTight.copyWith(
                      color: AppPalette.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Card Body: Branch Pill + Cash Tender Ref
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        branchLabel,
                        overflow: TextOverflow.ellipsis,
                        style: type.mono10Bold.copyWith(
                          color: AppPalette.primaryFixed,
                        ),
                      ),
                    ),
                  ),
                  if (cashTenderRef != null && cashTenderRef!.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'Ref: $cashTenderRef',
                        overflow: TextOverflow.ellipsis,
                        style: type.mono10.copyWith(
                          color: AppPalette.statusWarning,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              // Footer: Created By + Timestamp
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'By: $createdByName',
                      overflow: TextOverflow.ellipsis,
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      timestamp,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: type.mono10Bold.copyWith(color: accentColor),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LifecycleStepper extends StatelessWidget {
  const _LifecycleStepper({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final stages = ['DRAFT', 'APPROVED', 'PARTIAL', 'RECEIVED'];
    final norm = status.toUpperCase() == 'PARTIALLY_RECEIVED'
        ? 'PARTIAL'
        : status.toUpperCase();
    final activeIdx = stages.indexOf(norm);

    return Row(
      children: List.generate(stages.length, (i) {
        final done = activeIdx >= i;
        final color = norm == 'CANCELLED'
            ? AppPalette.statusOccupied
            : done
                ? AppPalette.statusAvailable
                : AppPalette.outlineVariant;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: AppPalette.a(color, 0.14),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppPalette.a(color, 0.5)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    stages[i],
                    style: type.mono10.copyWith(
                      color: done ? AppPalette.onSurface : AppPalette.outline,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (i < stages.length - 1) const SizedBox(width: 4),
            ],
          ),
        );
      }),
    );
  }
}
