import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/procurement_cubit.dart';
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

/// Next-Gen Supplier Invoices & Accounts Payable 3-Way Match (`/procurement/invoices`).
class SupplierInvoicesPage extends StatelessWidget {
  const SupplierInvoicesPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.read<BranchContextCubit>().state.activeBranchId;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProcurementCubit(client)..load(branchId: branchId),
        ),
        BlocProvider(
          create: (_) =>
              SupplierInvoiceListCubit(client, branchId: branchId)..load(),
        ),
      ],
      child: const _SupplierInvoicesView(),
    );
  }
}

class _SupplierInvoicesView extends StatefulWidget {
  const _SupplierInvoicesView();

  @override
  State<_SupplierInvoicesView> createState() => _SupplierInvoicesViewState();
}

class _SupplierInvoicesViewState extends State<_SupplierInvoicesView> {
  String? _selectedInvoiceId;

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return StatusTone.available;
      case 'APPROVED':
        return StatusTone.cyan;
      case 'VOID':
        return StatusTone.occupied;
      default:
        return StatusTone.warning;
    }
  }

  Color _statusAccent(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return AppPalette.statusAvailable;
      case 'APPROVED':
        return AppPalette.primaryContainer;
      case 'VOID':
        return AppPalette.statusOccupied;
      default:
        return AppPalette.statusWarning;
    }
  }

  String _shortTimestamp(String raw) {
    if (raw.length >= 16) {
      return raw.substring(0, 16).replaceFirst('T', ' ');
    }
    return raw;
  }

  String _isoDate(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  void _selectInvoice(ProcurementCubit procCubit, InvoiceDto inv) {
    setState(() => _selectedInvoiceId = inv.id);
    procCubit.loadSupplierInvoiceDetail(inv.id);
  }

  Future<void> _pickDateRange(
    BuildContext context,
    SupplierInvoiceListCubit invListCubit,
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
    invListCubit.setDateRange(_isoDate(picked.start), _isoDate(picked.end));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final procCubit = context.read<ProcurementCubit>();
    final invListCubit = context.read<SupplierInvoiceListCubit>();

    return MultiBlocListener(
      listeners: [
        BlocListener<BranchContextCubit, BranchContextState>(
          listenWhen: (p, c) => p.activeBranchId != c.activeBranchId,
          listener: (_, bState) {
            procCubit.load(branchId: bState.activeBranchId);
            invListCubit.setFilter('branch_id', bState.activeBranchId);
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
        BlocListener<SupplierInvoiceListCubit, PaginatedState<InvoiceDto>>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnack.show(
                context,
                state.errorMessage!,
                state.errorSeverity ?? AppSnackSeverity.error,
              );
              invListCubit.clearError();
            }
          },
        ),
      ],
      child: BlocBuilder<ProcurementCubit, ProcurementState>(
        builder: (context, procState) {
          return BlocBuilder<SupplierInvoiceListCubit,
              PaginatedState<InvoiceDto>>(
            builder: (context, invState) {
              final totalAp = procState.supplierInvoices
                  .fold<double>(0, (s, i) => s + i.totalAmount);
              final totalPaid = procState.supplierInvoices
                  .fold<double>(0, (s, i) => s + i.paidAmount);
              final outstanding =
                  (totalAp - totalPaid).clamp(0.0, double.infinity);

              return ObsidianMasterDetail(
                hasSelection: _selectedInvoiceId != null,
                onBackToMaster: () =>
                    setState(() => _selectedInvoiceId = null),
                masterWidth: 520,
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ProcurementSubnavBar(
                      currentRoute: '/procurement/invoices',
                    ),
                    const SizedBox(height: 10),
                    ObsidianPageHeader(
                      breadcrumb:
                          'PROCUREMENT & AP / 3-WAY MATCH & SETTLEMENT',
                      title: l10n.navProcurementInvoices,
                      rbacPills: const [
                        ObsidianRbacPill(
                          label: 'APPROVE: SUPERVISOR+ // PAY: ADMIN',
                          color: AppPalette.secondary,
                        ),
                      ],
                      actions: [
                        NeonButton(
                          label: l10n.procLogManualInvoice,
                          icon: Icons.post_add,
                          variant: NeonButtonVariant.primary,
                          dense: true,
                          onPressed: () => _showCreateInvoiceModal(
                            context,
                            procCubit,
                            invListCubit,
                            procState,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                kpiStrip: VitreousKpiGrid(
                  items: [
                    VitreousKpiItem(
                      label: l10n.procTotalApBilled,
                      value: '\$${totalAp.toStringAsFixed(0)}',
                      icon: Icons.receipt_outlined,
                      accentColor: AppPalette.primaryContainer,
                      footerLeft:
                          '${procState.supplierInvoices.length} total bills',
                      footerRight: '3-WAY MATCH',
                    ),
                    VitreousKpiItem(
                      label: l10n.procSettledPaid,
                      value: '\$${totalPaid.toStringAsFixed(0)}',
                      icon: Icons.check_circle_outline,
                      accentColor: AppPalette.statusAvailable,
                      footerLeft: 'Completed disbursements',
                      footerRight: 'VERIFIED',
                    ),
                    VitreousKpiItem(
                      label: l10n.procOutstandingBalance,
                      value: '\$${outstanding.toStringAsFixed(0)}',
                      icon: Icons.pending_actions,
                      accentColor: outstanding > 0
                          ? AppPalette.statusWarning
                          : AppPalette.statusAvailable,
                      footerLeft: 'Pending ADMIN settlement',
                      footerRight: outstanding > 0 ? 'DUE' : 'CLEAR',
                    ),
                  ],
                ),
                master: _buildMasterPanel(
                  context,
                  procState,
                  invState,
                  procCubit,
                  invListCubit,
                ),
                detail: _buildDetailPanel(
                  context,
                  procState,
                  invState,
                  procCubit,
                  invListCubit,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMasterPanel(
    BuildContext context,
    ProcurementState procState,
    PaginatedState<InvoiceDto> invState,
    ProcurementCubit procCubit,
    SupplierInvoiceListCubit invListCubit,
  ) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final meta = invState.meta;
    final activeStatus = (invState.filters['status'] as String?) ?? 'ALL';
    final activeBranch = invState.filters['branch_id'] as String?;
    final activeSupplier = invState.filters['supplier_id'] as String?;
    final hasDateRange =
        invState.query.startDate != null || invState.query.endDate != null;
    final sortKey =
        '${invState.query.sortBy ?? 'created_at'}:${invState.query.sortOrder ?? 'desc'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ObsidianFilterBar(
          searchHint: l10n.procSearchInvoiceHint,
          onSearchChanged: invListCubit.setSearch,
          onRefresh: () => invListCubit.load(),
          filterChips: [
            for (final st in const [
              'ALL',
              'PENDING_MATCH',
              'APPROVED',
              'PAID',
              'VOID',
            ])
              ChipBadge(
                label: st,
                tone: st == 'ALL' ? StatusTone.cyan : _statusTone(st),
                selected: activeStatus == st,
                onTap: () => invListCubit.setFilter(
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
              onChanged: (v) => invListCubit.setFilter('branch_id', v),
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
              onChanged: (v) => invListCubit.setFilter('supplier_id', v),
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
                  child: Text('Sort: Highest Amount'),
                ),
                DropdownMenuItem(
                  value: 'due_date:asc',
                  child: Text('Sort: Due Date'),
                ),
                DropdownMenuItem(
                  value: 'invoice_number:asc',
                  child: Text('Sort: Invoice # A-Z'),
                ),
              ],
              onChanged: (v) {
                if (v == null) return;
                final parts = v.split(':');
                invListCubit.setSort(parts[0], parts[1]);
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
                    ? '${invState.query.startDate ?? ''} → ${invState.query.endDate ?? ''}'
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
                  _pickDateRange(context, invListCubit, invState.query),
            ),
            if (hasDateRange)
              ActionChip(
                label: Text(
                  'Clear Dates',
                  style: type.mono10.copyWith(color: AppPalette.statusWarning),
                ),
                backgroundColor: AppPalette.surfaceContainerLowest,
                side: const BorderSide(color: AppPalette.glassStroke),
                onPressed: () => invListCubit.setDateRange(null, null),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: invState.isLoading && invState.items.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : invState.items.isEmpty
                  ? GlassPanel(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No Supplier Invoices match the active filters.',
                          textAlign: TextAlign.center,
                          style: type.sans13.copyWith(
                            color: AppPalette.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: invState.items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final inv = invState.items[idx];
                        final supName = inv.supplierName.isNotEmpty
                            ? inv.supplierName
                            : procState.suppliers
                                    .where((s) => s.id == inv.supplierId)
                                    .map((s) => s.name)
                                    .firstOrNull ??
                                inv.supplierId;
                        final branchLabel = inv.branchName.isNotEmpty
                            ? inv.branchName
                            : procState.branches
                                    .where((b) => b.id == inv.branchId)
                                    .map((b) => b.code)
                                    .firstOrNull ??
                                inv.branchId;

                        return _InvoiceListCard(
                          selected: _selectedInvoiceId == inv.id,
                          invoiceNumber: inv.invoiceNumber,
                          paymentMethod: inv.paymentMethod,
                          status: inv.status,
                          statusTone: _statusTone(inv.status),
                          accentColor: _statusAccent(inv.status),
                          supplierName: supName,
                          branchLabel: branchLabel,
                          poNumber: inv.poNumber,
                          grnNumber: inv.grnNumber,
                          totalAmount: inv.totalAmount,
                          paidAmount: inv.paidAmount,
                          dueDate: inv.dueDate,
                          timestamp: _shortTimestamp(inv.createdAt),
                          onTap: () => _selectInvoice(procCubit, inv),
                        );
                      },
                    ),
        ),
        if (meta != null) ...[
          const SizedBox(height: 8),
          _buildPaginationFooter(context, meta, invListCubit),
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
    SupplierInvoiceListCubit invListCubit,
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
                    ? () => invListCubit.load(page: meta.page - 1)
                    : null,
                icon: const Icon(Icons.chevron_left, size: 18),
              ),
              IconButton(
                tooltip: 'Next page',
                visualDensity: VisualDensity.compact,
                onPressed: meta.page < meta.totalPages
                    ? () => invListCubit.load(page: meta.page + 1)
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
    PaginatedState<InvoiceDto> invState,
    ProcurementCubit procCubit,
    SupplierInvoiceListCubit invListCubit,
  ) {
    final type = context.type;
    final radii = context.radii;

    if (_selectedInvoiceId == null) {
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
                  'SELECT A SUPPLIER INVOICE',
                  style: type.mono12Bold.copyWith(
                    color: AppPalette.onSurface,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose an invoice on the left to inspect 3-way match references, approval status, and settle payments.',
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

    final detail = procState.selectedInvoiceDetail?.id == _selectedInvoiceId
        ? procState.selectedInvoiceDetail
        : invState.items.where((i) => i.id == _selectedInvoiceId).firstOrNull;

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
            'Unable to load Supplier Invoice detail.',
            style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
          ),
        ),
      );
    }

    final auth = context.watch<AuthBloc>().state;
    final isAdmin =
        auth is AuthAuthenticated && auth.hasRole(WorkshopRole.admin);
    final balance =
        (detail.totalAmount - detail.paidAmount).clamp(0.0, double.infinity);
    final paidRatio = detail.totalAmount > 0
        ? (detail.paidAmount / detail.totalAmount).clamp(0.0, 1.0)
        : 0.0;
    final accent = _statusAccent(detail.status);
    final canApprove = detail.status == 'PENDING_MATCH';
    final canPay = detail.status == 'APPROVED' && balance > 0;
    // Lifecycle guard: Void allowed only if not PAID/VOID and paidAmount == 0
    final canVoid = detail.status != 'PAID' &&
        detail.status != 'VOID' &&
        detail.paidAmount == 0;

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
                              label: detail.status,
                              tone: _statusTone(detail.status),
                            ),
                            StatusBadge(
                              label: detail.paymentMethod,
                              tone: StatusTone.cyan,
                            ),
                            if (detail.branchName.isNotEmpty)
                              StatusBadge(
                                label: detail.branchName,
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
                    detail.invoiceNumber,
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
                            ? detail.supplierName
                            : detail.supplierId,
                      ),
                      if (detail.poNumber != null &&
                          detail.poNumber!.isNotEmpty)
                        _metaPill(
                          context,
                          Icons.assignment_outlined,
                          'PO: ${detail.poNumber}',
                        ),
                      if (detail.grnNumber != null &&
                          detail.grnNumber!.isNotEmpty)
                        _metaPill(
                          context,
                          Icons.local_shipping_outlined,
                          'GRN: ${detail.grnNumber}',
                        ),
                      if (detail.dueDate != null && detail.dueDate!.isNotEmpty)
                        _metaPill(
                          context,
                          Icons.event_outlined,
                          'Due: ${detail.dueDate}',
                        ),
                      if (detail.approvedByName != null &&
                          detail.approvedByName!.isNotEmpty)
                        _metaPill(
                          context,
                          Icons.verified_outlined,
                          'Approved: ${detail.approvedByName}',
                        ),
                      if (detail.paidAt != null && detail.paidAt!.isNotEmpty)
                        _metaPill(
                          context,
                          Icons.check_circle_outline,
                          'Paid: ${_shortTimestamp(detail.paidAt!)}',
                        ),
                      _metaPill(
                        context,
                        Icons.schedule,
                        _shortTimestamp(detail.createdAt),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Payment Progress Bar
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppPalette.surfaceContainerLowest,
                borderRadius: radii.defaultBorder,
                border: Border.all(color: AppPalette.glassStroke),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SETTLEMENT PROGRESS',
                        style: type.mono10.copyWith(color: AppPalette.outline),
                      ),
                      Text(
                        '${(paidRatio * 100).toStringAsFixed(0)}% SETTLED',
                        style: type.mono10Bold.copyWith(
                          color: paidRatio >= 1.0
                              ? AppPalette.statusAvailable
                              : AppPalette.primaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: radii.fullBorder,
                    child: LinearProgressIndicator(
                      value: paidRatio,
                      minHeight: 6,
                      backgroundColor: AppPalette.trackBg,
                      valueColor: AlwaysStoppedAnimation(
                        paidRatio >= 1.0
                            ? AppPalette.statusAvailable
                            : AppPalette.primaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
                    eyebrow: 'TOTAL BILLED',
                    value: '\$${detail.totalAmount.toStringAsFixed(2)}',
                    accentColor: AppPalette.primaryContainer,
                    subtitle: detail.subtotalAmount > 0
                        ? 'Sub \$${detail.subtotalAmount.toStringAsFixed(2)} + Tax \$${detail.taxAmount.toStringAsFixed(2)}'
                        : detail.paymentMethod,
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'PAID AMOUNT',
                    value: '\$${detail.paidAmount.toStringAsFixed(2)}',
                    accentColor: AppPalette.statusAvailable,
                    valueColor: AppPalette.statusAvailable,
                    subtitle: detail.paidAt != null
                        ? 'Settled ${_shortTimestamp(detail.paidAt!)}'
                        : 'Disbursed to date',
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'BALANCE DUE',
                    value: '\$${balance.toStringAsFixed(2)}',
                    accentColor: balance > 0
                        ? AppPalette.statusWarning
                        : AppPalette.statusAvailable,
                    valueColor: balance > 0
                        ? AppPalette.statusWarning
                        : AppPalette.statusAvailable,
                    subtitle: detail.dueDate != null
                        ? 'Due ${detail.dueDate}'
                        : detail.status,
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
            const SizedBox(height: 16),
            // Lifecycle Actions
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (canApprove)
                  NeonButton(
                    label: 'Approve Invoice (SUPERVISOR+)',
                    icon: Icons.verified_outlined,
                    variant: NeonButtonVariant.primary,
                    onPressed: () async {
                      await procCubit.approveSupplierInvoice(detail.id);
                      await invListCubit.load();
                    },
                  ),
                if (canPay)
                  NeonButton(
                    label: isAdmin
                        ? 'Settle Payment (\$${balance.toStringAsFixed(2)})'
                        : 'Settle Payment (ADMIN ONLY)',
                    icon:
                        isAdmin ? Icons.payments_outlined : Icons.lock_outline,
                    variant: NeonButtonVariant.primary,
                    onPressed: isAdmin
                        ? () => _showPayModal(
                              context,
                              procCubit,
                              invListCubit,
                              detail,
                              balance,
                            )
                        : null,
                  ),
                if (canVoid)
                  NeonButton(
                    label: AppLocalizations.of(context).salesVoidInvoice,
                    icon: Icons.delete_outline,
                    variant: NeonButtonVariant.danger,
                    onPressed: () async {
                      final ok = await ObsidianConfirmModal.show(
                        context,
                        title: 'Void Supplier Invoice?',
                        message: 'Void ${detail.invoiceNumber}?',
                        confirmLabel: 'Void',
                        isDanger: true,
                      );
                      if (ok) {
                        await procCubit.voidSupplierInvoice(detail.id);
                        await invListCubit.load();
                      }
                    },
                  ),
              ],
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

  Future<void> _showPayModal(
    BuildContext context,
    ProcurementCubit procCubit,
    SupplierInvoiceListCubit invListCubit,
    InvoiceDto inv,
    double balance,
  ) async {
    final amtCtrl = TextEditingController(text: balance.toStringAsFixed(2));
    String? errorText;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Settle Supplier Invoice',
          subtitle:
              '${inv.invoiceNumber} • Remaining Balance: \$${balance.toStringAsFixed(2)}',
          icon: Icons.payments_outlined,
          endpointTag: 'POST /api/invoices/${inv.id}/pay',
          roleTag: 'ADMIN',
          primaryLabel: 'Confirm Settlement',
          onPrimary: () async {
            final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
            if (amt <= 0) {
              setModalState(
                () => errorText = 'Amount must be greater than \$0.00.',
              );
              return;
            }
            if (amt > balance + 0.001) {
              setModalState(
                () => errorText =
                    'Amount exceeds remaining balance (\$${balance.toStringAsFixed(2)}).',
              );
              return;
            }
            await procCubit.paySupplierInvoice(inv.id, amount: amt);
            await invListCubit.load();
            if (ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: amtCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Settlement Amount (\$)',
                  errorText: errorText,
                ),
                onChanged: (_) {
                  if (errorText != null) {
                    setModalState(() => errorText = null);
                  }
                },
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: Text(
                      'Full (\$${balance.toStringAsFixed(2)})',
                      style: context.type.mono10,
                    ),
                    onPressed: () {
                      amtCtrl.text = balance.toStringAsFixed(2);
                      setModalState(() => errorText = null);
                    },
                  ),
                  ActionChip(
                    label: Text(
                      '50% (\$${(balance * 0.5).toStringAsFixed(2)})',
                      style: context.type.mono10,
                    ),
                    onPressed: () {
                      amtCtrl.text = (balance * 0.5).toStringAsFixed(2);
                      setModalState(() => errorText = null);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    amtCtrl.dispose();
  }

  Future<void> _showCreateInvoiceModal(
    BuildContext context,
    ProcurementCubit procCubit,
    SupplierInvoiceListCubit invListCubit,
    ProcurementState state,
  ) async {
    String? branchId = state.activeBranchId ??
        (state.branches.isNotEmpty ? state.branches.first.id : null);
    String? supplierId =
        state.suppliers.isNotEmpty ? state.suppliers.first.id : null;
    String? poId;
    String? grnId;
    String paymentMethod = 'CREDIT_AP';
    String? dueDate;

    final numCtrl = TextEditingController(
      text:
          'SINV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );
    final subCtrl = TextEditingController(text: '500.00');
    final taxCtrl = TextEditingController(text: '0.00');

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: AppLocalizations.of(ctx).procLogSupplierInvoice,
          subtitle: AppLocalizations.of(ctx).procLogSupplierInvoiceSubtitle,
          icon: Icons.post_add,
          endpointTag: 'POST /api/invoices',
          roleTag: 'SUPERVISOR+',
          primaryLabel: AppLocalizations.of(ctx).procCreateInvoice,
          onPrimary: () async {
            if (branchId == null || supplierId == null) return;
            final created = await procCubit.createSupplierInvoice(
              CreateInvoiceReq(
                invoiceNumber: numCtrl.text.trim(),
                branchId: branchId!,
                supplierId: supplierId!,
                poId: poId,
                grnId: grnId,
                subtotalAmount: double.tryParse(subCtrl.text) ?? 0,
                taxAmount: double.tryParse(taxCtrl.text),
                paymentMethod: paymentMethod,
                dueDate: dueDate,
              ),
            );
            if (created != null) {
              await invListCubit.load(page: 1);
              if (mounted) {
                setState(() => _selectedInvoiceId = created.id);
                await procCubit.loadSupplierInvoiceDetail(created.id);
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            }
          },
          body: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: numCtrl,
                decoration: const InputDecoration(labelText: 'Invoice Number'),
              ),
              const SizedBox(height: 10),
              if (state.branches.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: branchId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Branch'),
                  items: state.branches
                      .map((b) => DropdownMenuItem(
                            value: b.id,
                            child: Text(
                              '${b.code} — ${b.name}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setModalState(() => branchId = v),
                ),
              const SizedBox(height: 10),
              if (state.suppliers.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: supplierId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Supplier'),
                  items: state.suppliers
                      .map((s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(
                              '${s.code} — ${s.name}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setModalState(() => supplierId = v),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: poId,
                      dropdownColor: AppPalette.surfaceContainer,
                      decoration: const InputDecoration(
                        labelText: 'Purchase Order (Optional)',
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('None'),
                        ),
                        ...state.purchaseOrders.map(
                          (p) => DropdownMenuItem<String?>(
                            value: p.id,
                            child: Text(
                              p.poNumber,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setModalState(() => poId = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: grnId,
                      dropdownColor: AppPalette.surfaceContainer,
                      decoration: const InputDecoration(
                        labelText: 'GRN (Optional)',
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('None'),
                        ),
                        ...state.grns.map(
                          (g) => DropdownMenuItem<String?>(
                            value: g.id,
                            child: Text(
                              g.grnNumber,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) => setModalState(() => grnId = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: paymentMethod,
                      dropdownColor: AppPalette.surfaceContainer,
                      decoration: const InputDecoration(
                        labelText: 'Payment Method',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'CREDIT_AP',
                          child: Text('CREDIT_AP'),
                        ),
                        DropdownMenuItem(
                          value: 'BANK_TRANSFER',
                          child: Text('BANK_TRANSFER'),
                        ),
                        DropdownMenuItem(
                          value: 'CHEQUE',
                          child: Text('CHEQUE'),
                        ),
                        DropdownMenuItem(
                          value: 'CASH_AND_CARRY',
                          child: Text('CASH_AND_CARRY'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setModalState(() => paymentMethod = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final now = DateTime.now();
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: now.add(const Duration(days: 30)),
                          firstDate: now.subtract(const Duration(days: 365)),
                          lastDate: now.add(const Duration(days: 365 * 3)),
                        );
                        if (picked != null) {
                          setModalState(() => dueDate = _isoDate(picked));
                        }
                      },
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Due Date (Optional)',
                          suffixIcon: dueDate != null
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 16),
                                  onPressed: () =>
                                      setModalState(() => dueDate = null),
                                )
                              : const Icon(Icons.calendar_today, size: 16),
                        ),
                        child: Text(dueDate ?? 'Not set'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: subCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Subtotal (\$)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: taxCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Tax (\$)'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    numCtrl.dispose();
    subCtrl.dispose();
    taxCtrl.dispose();
  }
}

class _InvoiceListCard extends StatelessWidget {
  const _InvoiceListCard({
    required this.selected,
    required this.invoiceNumber,
    required this.paymentMethod,
    required this.status,
    required this.statusTone,
    required this.accentColor,
    required this.supplierName,
    required this.branchLabel,
    this.poNumber,
    this.grnNumber,
    required this.totalAmount,
    required this.paidAmount,
    this.dueDate,
    required this.timestamp,
    required this.onTap,
  });

  final bool selected;
  final String invoiceNumber;
  final String paymentMethod;
  final String status;
  final StatusTone statusTone;
  final Color accentColor;
  final String supplierName;
  final String branchLabel;
  final String? poNumber;
  final String? grnNumber;
  final double totalAmount;
  final double paidAmount;
  final String? dueDate;
  final String timestamp;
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      invoiceNumber,
                      overflow: TextOverflow.ellipsis,
                      style: type.mono16BoldTight.copyWith(
                        color: selected
                            ? AppPalette.primaryContainer
                            : AppPalette.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  StatusBadge(label: paymentMethod, tone: StatusTone.cyan),
                  const SizedBox(width: 6),
                  StatusBadge(label: status, tone: statusTone),
                ],
              ),
              const SizedBox(height: 12),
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
                      supplierName,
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
                  if (poNumber != null && poNumber!.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'PO: $poNumber',
                        overflow: TextOverflow.ellipsis,
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                  if (grnNumber != null && grnNumber!.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'GRN: $grnNumber',
                        overflow: TextOverflow.ellipsis,
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Paid \$${paidAmount.toStringAsFixed(2)}',
                      overflow: TextOverflow.ellipsis,
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      dueDate != null && dueDate!.isNotEmpty
                          ? 'Due: $dueDate'
                          : timestamp,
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
