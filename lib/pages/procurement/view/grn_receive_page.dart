import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/procurement_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/procurement_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:go_router/go_router.dart';

class _GrnLineDraft {
  _GrnLineDraft({
    required this.line,
    required this.acceptedCtrl,
    required this.rejectedCtrl,
    required this.rackCtrl,
  });

  final PurchaseOrderLineDto line;
  final TextEditingController acceptedCtrl;
  final TextEditingController rejectedCtrl;
  final TextEditingController rackCtrl;

  void dispose() {
    acceptedCtrl.dispose();
    rejectedCtrl.dispose();
    rackCtrl.dispose();
  }
}

/// Multi-Line Receiving Dock (GRN) Master-Detail Console (`/procurement/grn/receive`).
class GrnReceivePage extends StatelessWidget {
  const GrnReceivePage({
    super.key,
    required this.client,
    this.poId,
    this.initialGrnId,
  });

  final GlassAluApiClient client;
  final String? poId;
  final String? initialGrnId;

  @override
  Widget build(BuildContext context) {
    final branchId = context.read<BranchContextCubit>().state.activeBranchId;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = ProcurementCubit(client)..load(branchId: branchId);
            if (poId != null && poId!.isNotEmpty) {
              cubit.loadPurchaseOrderDetail(poId!);
            }
            if (initialGrnId != null && initialGrnId!.isNotEmpty) {
              cubit.loadReceiptDetail(initialGrnId!);
            }
            return cubit;
          },
        ),
        BlocProvider(
          create: (_) => StockReceiptListCubit(client, branchId: branchId)..load(),
        ),
      ],
      child: _GrnReceiveView(
        initialPoId: poId,
        initialGrnId: initialGrnId,
      ),
    );
  }
}

class _GrnReceiveView extends StatefulWidget {
  const _GrnReceiveView({this.initialPoId, this.initialGrnId});
  final String? initialPoId;
  final String? initialGrnId;

  @override
  State<_GrnReceiveView> createState() => _GrnReceiveViewState();
}

class _GrnReceiveViewState extends State<_GrnReceiveView> {
  late String? _selectedGrnId = widget.initialGrnId;
  bool _openedInitialPoModal = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPoId != null && widget.initialPoId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _openedInitialPoModal) return;
        _openedInitialPoModal = true;
        _openReceiveModal(initialPoId: widget.initialPoId);
      });
    }
  }

  void _selectGrn(ProcurementCubit procCubit, StockReceiptSummaryDto grn) {
    setState(() => _selectedGrnId = grn.id);
    procCubit.loadReceiptDetail(grn.id);
  }

  Future<void> _openReceiveModal({String? initialPoId}) async {
    final procCubit = context.read<ProcurementCubit>();
    final grnCubit = context.read<StockReceiptListCubit>();

    final receipt = await showObsidianModal<StockReceiptCreatedDto?>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: procCubit,
        child: _ReceiveGrnModal(initialPoId: initialPoId),
      ),
    );

    if (receipt != null && mounted) {
      AppSnack.show(
        context,
        'Receipt ${receipt.receiptNumber} posted • PO: ${receipt.poStatus ?? 'N/A'} • Received: \$${receipt.totalReceivedCost.toStringAsFixed(2)}',
        AppSnackSeverity.success,
      );
      await grnCubit.load(page: 1);
      if (!mounted) return;
      setState(() => _selectedGrnId = receipt.receiptId);
      await procCubit.loadReceiptDetail(receipt.receiptId);
    }
  }

  Future<void> _pickDateRange(
    BuildContext context,
    StockReceiptListCubit grnCubit,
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
    grnCubit.setDateRange(
      _isoDate(picked.start),
      _isoDate(picked.end),
    );
  }

  String _isoDate(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  String _shortTimestamp(String raw) {
    if (raw.length >= 16) {
      return raw.substring(0, 16).replaceFirst('T', ' ');
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l10n = AppLocalizations.of(context);
    final procCubit = context.read<ProcurementCubit>();
    final grnCubit = context.read<StockReceiptListCubit>();

    return MultiBlocListener(
      listeners: [
        BlocListener<BranchContextCubit, BranchContextState>(
          listenWhen: (p, c) => p.activeBranchId != c.activeBranchId,
          listener: (_, bState) {
            procCubit.load(branchId: bState.activeBranchId);
            grnCubit.setFilter('branch_id', bState.activeBranchId);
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
        BlocListener<StockReceiptListCubit,
            PaginatedState<StockReceiptSummaryDto>>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnack.show(
                context,
                state.errorMessage!,
                state.errorSeverity ?? AppSnackSeverity.error,
              );
              grnCubit.clearError();
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openReceiveModal(),
          backgroundColor: AppPalette.primaryContainer,
          foregroundColor: AppPalette.onPrimary,
          icon: const Icon(Icons.local_shipping_outlined),
          label: Text(
            l10n.procReceiveDelivery,
            style: type.mono12Bold.copyWith(color: AppPalette.onPrimary),
          ),
        ),
        body: BlocBuilder<ProcurementCubit, ProcurementState>(
          builder: (context, procState) {
            return BlocBuilder<StockReceiptListCubit,
                PaginatedState<StockReceiptSummaryDto>>(
              builder: (context, grnState) {
                return ObsidianMasterDetail(
                  hasSelection: _selectedGrnId != null,
                  onBackToMaster: () => setState(() => _selectedGrnId = null),
                  masterWidth: 520,
                  header: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ProcurementSubnavBar(
                        currentRoute: '/procurement/receipts',
                      ),
                      const SizedBox(height: 10),
                      ObsidianPageHeader(
                        breadcrumb: 'PROCUREMENT / TRUCK UNLOADING & GRN DOCK',
                        title: l10n.procGrnTitle,
                        rbacPills: const [
                          ObsidianRbacPill(
                            label: 'MOVING WAC + LEDGER ATOMIC',
                            color: AppPalette.statusAvailable,
                          ),
                        ],
                      ),
                    ],
                  ),
                  master: _buildMasterPanel(
                    context,
                    procState,
                    grnState,
                    procCubit,
                    grnCubit,
                  ),
                  detail: _buildDetailPanel(
                    context,
                    procState,
                    grnState,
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
    PaginatedState<StockReceiptSummaryDto> grnState,
    ProcurementCubit procCubit,
    StockReceiptListCubit grnCubit,
  ) {
    final type = context.type;
    final meta = grnState.meta;
    final activeBranch = grnState.filters['branch_id'] as String?;
    final activeSupplier = grnState.filters['supplier_id'] as String?;
    final activePo = grnState.filters['po_id'] as String?;
    final hasDateRange =
        grnState.query.startDate != null || grnState.query.endDate != null;
    final sortKey =
        '${grnState.query.sortBy ?? 'received_at'}:${grnState.query.sortOrder ?? 'desc'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ObsidianFilterBar(
          searchHint: 'Search GRN #, PO #, delivery ref...',
          onSearchChanged: grnCubit.setSearch,
          onRefresh: () => grnCubit.load(),
          filterChips: [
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
              onChanged: (v) => grnCubit.setFilter('branch_id', v),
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
              onChanged: (v) => grnCubit.setFilter('supplier_id', v),
            ),
            _compactDropdownFilter(
              context,
              label: 'Purchase Order',
              value: activePo,
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All POs'),
                ),
                ...procState.purchaseOrders.map(
                  (p) => DropdownMenuItem<String?>(
                    value: p.id,
                    child: Text(p.poNumber),
                  ),
                ),
              ],
              onChanged: (v) => grnCubit.setFilter('po_id', v),
            ),
            _compactDropdownFilter(
              context,
              label: 'Sort',
              value: sortKey,
              items: const [
                DropdownMenuItem(
                  value: 'received_at:desc',
                  child: Text('Sort: Newest'),
                ),
                DropdownMenuItem(
                  value: 'received_at:asc',
                  child: Text('Sort: Oldest'),
                ),
                DropdownMenuItem(
                  value: 'total_received_cost:desc',
                  child: Text('Sort: Highest Value'),
                ),
                DropdownMenuItem(
                  value: 'receipt_number:asc',
                  child: Text('Sort: Receipt # A-Z'),
                ),
              ],
              onChanged: (v) {
                if (v == null) return;
                final parts = v.split(':');
                grnCubit.setSort(parts[0], parts[1]);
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
                    ? '${grnState.query.startDate ?? ''} → ${grnState.query.endDate ?? ''}'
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
                  _pickDateRange(context, grnCubit, grnState.query),
            ),
            if (hasDateRange)
              ActionChip(
                label: Text(
                  'Clear Dates',
                  style: type.mono10.copyWith(color: AppPalette.statusWarning),
                ),
                backgroundColor: AppPalette.surfaceContainerLowest,
                side: const BorderSide(color: AppPalette.glassStroke),
                onPressed: () => grnCubit.setDateRange(null, null),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: grnState.isLoading && grnState.items.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : grnState.items.isEmpty
                  ? GlassPanel(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.inventory_2_outlined,
                              size: 36,
                              color: AppPalette.outline,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No Goods Received Notes match the active filters.',
                              textAlign: TextAlign.center,
                              style: type.sans13.copyWith(
                                color: AppPalette.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                            NeonButton(
                              label: 'Receive Delivery',
                              icon: Icons.add,
                              variant: NeonButtonVariant.primary,
                              dense: true,
                              onPressed: () => _openReceiveModal(),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: grnState.items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final g = grnState.items[idx];
                        final selected = _selectedGrnId == g.id;
                        final branchLabel = g.branchName.isNotEmpty
                            ? g.branchName
                            : g.branchId;
                        final supLabel = (g.supplierName != null &&
                                g.supplierName!.isNotEmpty)
                            ? g.supplierName!
                            : (g.supplierId ?? 'DIRECT');
                        final poLabel = (g.poNumber != null &&
                                g.poNumber!.isNotEmpty)
                            ? g.poNumber!
                            : (g.poId ?? 'N/A');
                        final receiver = g.receivedByName.isNotEmpty
                            ? g.receivedByName
                            : g.receivedBy;

                        return _GrnListCard(
                          selected: selected,
                          grnNumber: g.receiptNumber,
                          supplierLabel: supLabel,
                          branchLabel: branchLabel,
                          poLabel: poLabel,
                          receiver: receiver,
                          timestamp: _shortTimestamp(g.receivedAt),
                          totalCost: g.totalReceivedCost,
                          isCashAndCarry: g.isCashAndCarry,
                          onTap: () => _selectGrn(procCubit, g),
                        );
                      },
                    ),
        ),
        if (meta != null) ...[
          const SizedBox(height: 8),
          _buildPaginationFooter(context, meta, grnCubit),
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
    StockReceiptListCubit grnCubit,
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
                    ? () => grnCubit.load(page: meta.page - 1)
                    : null,
                icon: const Icon(Icons.chevron_left, size: 18),
              ),
              IconButton(
                tooltip: 'Next page',
                visualDensity: VisualDensity.compact,
                onPressed: meta.page < meta.totalPages
                    ? () => grnCubit.load(page: meta.page + 1)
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
    PaginatedState<StockReceiptSummaryDto> grnState,
  ) {
    final type = context.type;
    final radii = context.radii;

    if (_selectedGrnId == null) {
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
                    Icons.receipt_long_outlined,
                    size: 28,
                    color: AppPalette.primaryContainer,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'SELECT A GRN RECORD',
                  style: type.mono12Bold.copyWith(
                    color: AppPalette.onSurface,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Click any Goods Received Note on the left to inspect its unloading manifest, accepted/rejected telemetry, and rack bay allocations.',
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

    final detail = procState.selectedReceiptDetail?.id == _selectedGrnId
        ? procState.selectedReceiptDetail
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
            'Unable to load GRN detail.',
            style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
          ),
        ),
      );
    }

    final totalAccepted = detail.lines.fold<int>(0, (s, l) => s + l.acceptedQty);
    final totalRejected = detail.lines.fold<int>(0, (s, l) => s + l.rejectedQty);
    final totalProcessed = totalAccepted + totalRejected;
    final acceptanceRate =
        totalProcessed > 0 ? (totalAccepted / totalProcessed) * 100.0 : 100.0;

    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Creative Hero Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppPalette.a(
                      detail.isCashAndCarry
                          ? AppPalette.statusWarning
                          : AppPalette.primaryContainer,
                      0.14,
                    ),
                    AppPalette.surfaceContainerLowest,
                  ],
                ),
                borderRadius: radii.defaultBorder,
                border: Border.all(
                  color: AppPalette.a(
                    detail.isCashAndCarry
                        ? AppPalette.statusWarning
                        : AppPalette.primaryContainer,
                    0.35,
                  ),
                ),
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
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            StatusBadge(
                              label: detail.isCashAndCarry
                                  ? 'CASH & CARRY'
                                  : 'PO RECEIPT',
                              tone: detail.isCashAndCarry
                                  ? StatusTone.warning
                                  : StatusTone.available,
                            ),
                            StatusBadge(
                              label: detail.branchName.isNotEmpty
                                  ? detail.branchName
                                  : detail.branchId,
                              tone: StatusTone.cyan,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '\$${detail.totalReceivedCost.toStringAsFixed(2)}',
                        style: type.mono16BoldTight.copyWith(
                          fontSize: 20,
                          color: AppPalette.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    detail.receiptNumber,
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
                      if ((detail.supplierName != null &&
                              detail.supplierName!.isNotEmpty) ||
                          detail.supplierId != null)
                        _metaPill(
                          context,
                          Icons.storefront_outlined,
                          (detail.supplierName != null &&
                                  detail.supplierName!.isNotEmpty)
                              ? detail.supplierName!
                              : (detail.supplierId ?? ''),
                        ),
                      if (detail.poId != null ||
                          (detail.poNumber != null &&
                              detail.poNumber!.isNotEmpty))
                        _metaPill(
                          context,
                          Icons.assignment_outlined,
                          'PO: ${(detail.poNumber != null && detail.poNumber!.isNotEmpty) ? detail.poNumber : detail.poId}',
                        ),
                      _metaPill(
                        context,
                        Icons.person_outline,
                        'By: ${detail.receivedByName.isNotEmpty ? detail.receivedByName : detail.receivedBy}',
                      ),
                      _metaPill(
                        context,
                        Icons.schedule,
                        _shortTimestamp(detail.receivedAt),
                      ),
                      if (detail.deliveryNoteRef != null &&
                          detail.deliveryNoteRef!.isNotEmpty)
                        _metaPill(
                          context,
                          Icons.description_outlined,
                          'DN: ${detail.deliveryNoteRef}',
                        ),
                      if (detail.poId != null)
                        InkWell(
                          onTap: () => context.go(
                            '/procurement?po_id=${detail.poId}',
                          ),
                          child: _metaPill(
                            context,
                            Icons.open_in_new,
                            'Open PO →',
                          ),
                        ),
                      InkWell(
                        onTap: () => context.go(
                          '/procurement/invoices?receipt_id=${detail.id}',
                        ),
                        child: _metaPill(
                          context,
                          Icons.receipt_long_outlined,
                          'Supplier Invoice →',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Telemetry KPI Strip (3-across when width >= 460)
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final cols = w >= 460 ? 3 : (w >= 300 ? 2 : 1);
                final cardWidth = ((w - (cols - 1) * 8) / cols).clamp(130.0, 420.0);
                final tiles = [
                  ObsidianKpiTile(
                    eyebrow: 'ACCEPTED UNITS',
                    value: '$totalAccepted',
                    accentColor: AppPalette.statusAvailable,
                    valueColor: AppPalette.statusAvailable,
                    subtitle: '${detail.lines.length} manifest lines',
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'REJECTED UNITS',
                    value: '$totalRejected',
                    accentColor: totalRejected > 0
                        ? AppPalette.statusOccupied
                        : AppPalette.outline,
                    valueColor: totalRejected > 0
                        ? AppPalette.statusOccupied
                        : AppPalette.onSurfaceVariant,
                    subtitle: totalRejected > 0
                        ? 'QC variance flagged'
                        : 'Zero defects',
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'ACCEPTANCE RATE',
                    value: '${acceptanceRate.toStringAsFixed(1)}%',
                    accentColor: AppPalette.primaryContainer,
                    subtitle: '$totalProcessed total inspected',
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'UNLOADING MANIFEST (${detail.lines.length} LINES)',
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
                    'No line items recorded on this GRN.',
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
                  final lineTotal = line.acceptedQty + line.rejectedQty;
                  final lineAcceptRatio = lineTotal > 0
                      ? (line.acceptedQty / lineTotal).clamp(0.0, 1.0)
                      : 1.0;
                  final lineCost = line.acceptedQty * line.actualUnitCost;
                  final matTitle = line.catalogItemName.isNotEmpty
                      ? line.catalogItemName
                      : (line.materialCode.isNotEmpty
                          ? '${line.materialCode}${line.materialName.isNotEmpty ? ' — ${line.materialName}' : ''}'
                          : (line.sku.isNotEmpty
                              ? line.sku
                              : line.catalogItemId));

                  return Container(
                    padding: const EdgeInsets.all(12),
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
                                    matTitle,
                                    style: type.sans13.copyWith(
                                      color: AppPalette.onSurface,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: [
                                      if (line.sku.isNotEmpty)
                                        Text(
                                          'SKU: ${line.sku} (${line.receivedUom})',
                                          style: type.mono10.copyWith(
                                            color: AppPalette.primaryContainer,
                                          ),
                                        ),
                                      Text(
                                        'Rack: ${line.rackLocation ?? 'UNASSIGNED'}',
                                        style: type.mono10.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '\$${lineCost.toStringAsFixed(2)}',
                                  style: type.mono12Bold.copyWith(
                                    color: AppPalette.primary,
                                  ),
                                ),
                                Text(
                                  '@ \$${line.actualUnitCost.toStringAsFixed(2)} / ${line.receivedUom}',
                                  style: type.mono10.copyWith(
                                    color: AppPalette.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: radii.fullBorder,
                          child: LinearProgressIndicator(
                            value: lineAcceptRatio,
                            minHeight: 5,
                            color: line.rejectedQty > 0
                                ? AppPalette.statusWarning
                                : AppPalette.statusAvailable,
                            backgroundColor: AppPalette.trackBg,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'ACCEPTED: ${line.acceptedQty}',
                              style: type.mono10.copyWith(
                                color: AppPalette.statusAvailable,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'REJECTED: ${line.rejectedQty}',
                              style: type.mono10.copyWith(
                                color: line.rejectedQty > 0
                                    ? AppPalette.statusOccupied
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

class _GrnListCard extends StatelessWidget {
  const _GrnListCard({
    required this.selected,
    required this.grnNumber,
    required this.supplierLabel,
    required this.branchLabel,
    required this.poLabel,
    required this.receiver,
    required this.timestamp,
    required this.totalCost,
    required this.isCashAndCarry,
    required this.onTap,
  });

  final bool selected;
  final String grnNumber;
  final String supplierLabel;
  final String branchLabel;
  final String poLabel;
  final String receiver;
  final String timestamp;
  final double totalCost;
  final bool isCashAndCarry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final accentColor =
        isCashAndCarry ? AppPalette.statusWarning : AppPalette.statusAvailable;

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
              // First line: GRN # + Type Badge
              Row(
                children: [
                  Expanded(
                    child: Text(
                      grnNumber,
                      overflow: TextOverflow.ellipsis,
                      style: type.mono16BoldTight.copyWith(
                        color: selected
                            ? AppPalette.primaryContainer
                            : AppPalette.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    label: isCashAndCarry ? 'CASH & CARRY' : 'PO GRN',
                    tone: isCashAndCarry
                        ? StatusTone.warning
                        : StatusTone.available,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Card Body: Supplier + Total Cost
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.storefront_outlined,
                    size: 16,
                    color: AppPalette.primaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      supplierLabel,
                      overflow: TextOverflow.ellipsis,
                      style: type.sans14.copyWith(
                        color: AppPalette.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '\$${totalCost.toStringAsFixed(2)}',
                    style: type.mono16BoldTight.copyWith(
                      color: AppPalette.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Card Body: Branch + PO Reference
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
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      'PO: $poLabel',
                      overflow: TextOverflow.ellipsis,
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Footer: Receiver & Timestamp
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'By: $receiver',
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

class _ReceiveGrnModal extends StatefulWidget {
  const _ReceiveGrnModal({this.initialPoId});
  final String? initialPoId;

  @override
  State<_ReceiveGrnModal> createState() => _ReceiveGrnModalState();
}

class _ReceiveGrnModalState extends State<_ReceiveGrnModal> {
  String? _selectedPoId;
  final _deliveryRefCtrl = TextEditingController();
  late final TextEditingController _invoiceCtrl;
  final _taxCtrl = TextEditingController(text: '15.0');
  bool _autoInvoice = true;
  bool _submitting = false;
  List<_GrnLineDraft> _lineDrafts = [];
  String? _loadedDetailPoId;

  @override
  void initState() {
    super.initState();
    final ts = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    _invoiceCtrl = TextEditingController(text: 'SINV-$ts');
    _selectedPoId = widget.initialPoId;
  }

  @override
  void dispose() {
    _deliveryRefCtrl.dispose();
    _invoiceCtrl.dispose();
    _taxCtrl.dispose();
    for (final d in _lineDrafts) {
      d.dispose();
    }
    super.dispose();
  }

  void _syncDrafts(PurchaseOrderDetailDto detail) {
    if (_loadedDetailPoId == detail.id) return;
    _loadedDetailPoId = detail.id;
    for (final d in _lineDrafts) {
      d.dispose();
    }
    _lineDrafts = detail.lines.map((l) {
      final remaining = (l.orderedQty - l.receivedQty).clamp(0, l.orderedQty);
      return _GrnLineDraft(
        line: l,
        acceptedCtrl: TextEditingController(text: '$remaining'),
        rejectedCtrl: TextEditingController(text: '0'),
        rackCtrl: TextEditingController(text: 'BAY-A1'),
      );
    }).toList();
  }

  Future<void> _submit(ProcurementCubit cubit) async {
    if (_selectedPoId == null || _lineDrafts.isEmpty) {
      AppSnack.show(
        context,
        'Select an approved PO with receivable lines.',
        AppSnackSeverity.warning,
      );
      return;
    }
    final inputs = _lineDrafts
        .map(
          (d) => StockReceiptLineInput(
            poLineId: d.line.id,
            acceptedQty: int.tryParse(d.acceptedCtrl.text) ?? 0,
            rejectedQty: int.tryParse(d.rejectedCtrl.text) ?? 0,
            rackLocation:
                d.rackCtrl.text.trim().isEmpty ? null : d.rackCtrl.text.trim(),
          ),
        )
        .where((i) => i.acceptedQty > 0 || (i.rejectedQty ?? 0) > 0)
        .toList();

    if (inputs.isEmpty) {
      AppSnack.show(
        context,
        'Enter accepted or rejected quantity on at least one line.',
        AppSnackSeverity.warning,
      );
      return;
    }

    setState(() => _submitting = true);
    final receipt = await cubit.receiveStockReceipt(
      ReceiveStockReceiptReq(
        receiptType: 'PO_GRN',
        poId: _selectedPoId!,
        deliveryNoteRef: _deliveryRefCtrl.text.trim().isEmpty
            ? null
            : _deliveryRefCtrl.text.trim(),
        autoGenerateInvoice: _autoInvoice,
        supplierInvoiceNumber:
            _autoInvoice ? _invoiceCtrl.text.trim() : null,
        taxRatePct: _autoInvoice ? double.tryParse(_taxCtrl.text) : null,
        lines: inputs,
      ),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (receipt != null) {
      Navigator.of(context).pop(receipt);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<ProcurementCubit>();

    return BlocBuilder<ProcurementCubit, ProcurementState>(
      builder: (context, state) {
        final openPos = state.purchaseOrders
            .where((p) =>
                p.status == 'APPROVED' ||
                p.status == 'PARTIAL' ||
                p.status == 'PARTIALLY_RECEIVED')
            .toList();

        if (_selectedPoId == null && openPos.isNotEmpty) {
          _selectedPoId = openPos.first.id;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _selectedPoId != null) {
              cubit.loadPurchaseOrderDetail(_selectedPoId!);
            }
          });
        }

        if (state.selectedPoDetail != null &&
            state.selectedPoDetail!.id == _selectedPoId) {
          _syncDrafts(state.selectedPoDetail!);
        }

        return ObsidianModal(
          title: l10n.procReceiveDelivery,
          subtitle: 'Atomic stock intake, moving WAC & optional AP invoice',
          icon: Icons.local_shipping_outlined,
          endpointTag: 'POST /api/procurement/receipts',
          roleTag: 'SUPERVISOR+',
          primaryLabel: _submitting
              ? 'Posting Receipt...'
              : 'Commit Stock Receipt & Update WAC',
          onPrimary:
              _submitting || openPos.isEmpty ? null : () => _submit(cubit),
          body: openPos.isEmpty && !state.isLoading
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'No APPROVED or PARTIALLY_RECEIVED Purchase Orders awaiting unloading.',
                    style: type.sans13.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: 280,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: openPos.any((p) => p.id == _selectedPoId)
                                ? _selectedPoId
                                : null,
                            dropdownColor: AppPalette.surfaceContainer,
                            decoration: InputDecoration(
                              labelText: l10n.procPurchaseOrder,
                            ),
                            items: openPos
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p.id,
                                    child: Text(
                                      '${p.poNumber}${p.supplierName.isNotEmpty ? ' • ${p.supplierName}' : ''} (${p.status})',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() {
                                _selectedPoId = v;
                                _loadedDetailPoId = null;
                                for (final d in _lineDrafts) {
                                  d.dispose();
                                }
                                _lineDrafts = [];
                              });
                              cubit.loadPurchaseOrderDetail(v);
                            },
                          ),
                        ),
                        SizedBox(
                          width: 220,
                          child: TextFormField(
                            controller: _deliveryRefCtrl,
                            decoration: InputDecoration(
                              labelText: l10n.procDeliveryNoteRef,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 290,
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.procAutoGenerateAp),
                            value: _autoInvoice,
                            onChanged: (v) => setState(() => _autoInvoice = v),
                          ),
                        ),
                        if (_autoInvoice) ...[
                          SizedBox(
                            width: 190,
                            child: TextFormField(
                              controller: _invoiceCtrl,
                              decoration: InputDecoration(
                                labelText: l10n.procSupplierInvoiceHash,
                                isDense: true,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 100,
                            child: TextFormField(
                              controller: _taxCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.procTaxPct,
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'TRUCK UNLOADING MANIFEST (${_lineDrafts.length} LINES)',
                      style: type.mono11.copyWith(
                        color: AppPalette.primaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (state.isDetailLoading)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else
                      for (final d in _lineDrafts) ...[
                        _buildGrnLineCard(d, state.materials, type),
                        const SizedBox(height: 8),
                      ],
                  ],
                ),
        );
      },
    );
  }

  Widget _buildGrnLineCard(
    _GrnLineDraft d,
    List<MaterialDto> materials,
    AppTypography type,
  ) {
    final matName = d.line.materialCode.isNotEmpty
        ? '${d.line.materialCode}${d.line.materialName.isNotEmpty ? ' — ${d.line.materialName}' : ''}'
        : materials
                .where((m) => m.id == d.line.materialId)
                .map((m) => '${m.code} — ${m.name}')
                .firstOrNull ??
            (d.line.sku.isNotEmpty
                ? '${d.line.sku} — ${d.line.catalogItemName}'
                : d.line.catalogItemName);
    final remaining =
        (d.line.orderedQty - d.line.receivedQty).clamp(0, d.line.orderedQty);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 230,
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
                Text(
                  'Ordered: ${d.line.orderedQty} • Prev Recv: ${d.line.receivedQty} • Remaining: $remaining',
                  style: type.mono10.copyWith(
                    color: AppPalette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 100,
            child: TextFormField(
              controller: d.acceptedCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).procAcceptedQty,
                isDense: true,
              ),
            ),
          ),
          SizedBox(
            width: 100,
            child: TextFormField(
              controller: d.rejectedCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).procRejectedQty,
                isDense: true,
              ),
            ),
          ),
          SizedBox(
            width: 120,
            child: TextFormField(
              controller: d.rackCtrl,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).invRackBay,
                isDense: true,
              ),
            ),
          ),
          Text(
            '@ \$${d.line.unitCost.toStringAsFixed(2)}',
            style: type.mono12.copyWith(color: AppPalette.primary),
          ),
        ],
      ),
    );
  }
}
