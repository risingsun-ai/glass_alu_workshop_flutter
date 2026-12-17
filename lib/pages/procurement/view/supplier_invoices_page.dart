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
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/supplier_invoice_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/procurement_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/supplier_invoice_document_view.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_confirm_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:go_router/go_router.dart';

/// Next-Gen Supplier Invoices & Accounts Payable 3-Way Match (`/procurement/invoices` & `/procurement/invoices/:id`).
class SupplierInvoicesPage extends StatelessWidget {
  const SupplierInvoicesPage({
    super.key,
    required this.client,
    this.initialInvoiceId,
    this.initialSupplierId,
    this.initialStatus,
    this.initialPoId,
    this.initialGrnId,
  });

  final GlassAluApiClient client;
  final String? initialInvoiceId;
  final String? initialSupplierId;
  final String? initialStatus;
  final String? initialPoId;
  final String? initialGrnId;

  @override
  Widget build(BuildContext context) {
    final branchId = context.read<BranchContextCubit>().state.activeBranchId;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final cubit = SupplierInvoiceDetailCubit(client)
              ..loadLookups(branchId: branchId);
            if (initialInvoiceId != null && initialInvoiceId!.isNotEmpty) {
              cubit.loadInvoice(initialInvoiceId!);
            }
            return cubit;
          },
        ),
        BlocProvider(
          create: (_) => SupplierInvoiceListCubit(
            client,
            branchId: branchId,
            initialSupplierId: initialSupplierId,
            initialStatus: initialStatus,
          )..load(),
        ),
      ],
      child: _SupplierInvoicesView(
        initialInvoiceId: initialInvoiceId,
        initialPoId: initialPoId,
        initialGrnId: initialGrnId,
      ),
    );
  }
}

class _SupplierInvoicesView extends StatefulWidget {
  const _SupplierInvoicesView({
    this.initialInvoiceId,
    this.initialPoId,
    this.initialGrnId,
  });

  final String? initialInvoiceId;
  final String? initialPoId;
  final String? initialGrnId;

  @override
  State<_SupplierInvoicesView> createState() => _SupplierInvoicesViewState();
}

class _SupplierInvoicesViewState extends State<_SupplierInvoicesView> {
  late String? _selectedInvoiceId = widget.initialInvoiceId;
  bool _initialSelectionHandled = false;

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return StatusTone.available;
      case 'APPROVED':
        return StatusTone.cyan;
      case 'VOID':
      case 'DISPUTED':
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
      case 'DISPUTED':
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

  void _selectInvoice(SupplierInvoiceDetailCubit detailCubit, InvoiceDto inv) {
    setState(() => _selectedInvoiceId = inv.id);
    detailCubit.loadInvoice(inv.id);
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
    final detailCubit = context.read<SupplierInvoiceDetailCubit>();
    final invListCubit = context.read<SupplierInvoiceListCubit>();

    return MultiBlocListener(
      listeners: [
        BlocListener<BranchContextCubit, BranchContextState>(
          listenWhen: (p, c) => p.activeBranchId != c.activeBranchId,
          listener: (_, bState) {
            detailCubit.loadLookups(branchId: bState.activeBranchId);
            invListCubit.setFilter('branch_id', bState.activeBranchId);
          },
        ),
        BlocListener<SupplierInvoiceDetailCubit, SupplierInvoiceDetailState>(
          listener: (context, state) {
            if (state.feedbackMessage != null) {
              AppSnack.show(
                context,
                state.feedbackMessage!,
                state.feedbackSeverity ?? AppSnackSeverity.info,
              );
              detailCubit.clearFeedback();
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
      child: BlocBuilder<SupplierInvoiceDetailCubit, SupplierInvoiceDetailState>(
        builder: (context, detailState) {
          return BlocBuilder<SupplierInvoiceListCubit,
              PaginatedState<InvoiceDto>>(
            builder: (context, invState) {
              final visibleItems = invState.items.where((i) {
                if (widget.initialPoId != null &&
                    widget.initialPoId!.isNotEmpty &&
                    i.poId != widget.initialPoId) {
                  return false;
                }
                if (widget.initialGrnId != null &&
                    widget.initialGrnId!.isNotEmpty &&
                    i.stockReceiptId != widget.initialGrnId) {
                  return false;
                }
                return true;
              }).toList();

              if (!_initialSelectionHandled && visibleItems.isNotEmpty) {
                _initialSelectionHandled = true;
                if (_selectedInvoiceId == null) {
                  final first = visibleItems.first;
                  _selectedInvoiceId = first.id;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) detailCubit.loadInvoice(first.id);
                  });
                }
              }

              final totalAp = visibleItems.fold<double>(
                0,
                (s, i) => s + i.totalAmount,
              );
              final totalPaid = visibleItems.fold<double>(
                0,
                (s, i) => s + i.paidAmount,
              );
              final outstanding =
                  (totalAp - totalPaid).clamp(0.0, double.infinity);

              return ObsidianMasterDetail(
                hasSelection: _selectedInvoiceId != null,
                onBackToMaster: () =>
                    setState(() => _selectedInvoiceId = null),
                masterWidth: 460,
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
                            detailCubit,
                            invListCubit,
                            detailState,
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
                      footerLeft: '${visibleItems.length} shown bills',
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
                  detailState,
                  invState,
                  visibleItems,
                  detailCubit,
                  invListCubit,
                ),
                detail: _buildDetailPanel(
                  context,
                  detailState,
                  invState,
                  detailCubit,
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
    SupplierInvoiceDetailState detailState,
    PaginatedState<InvoiceDto> invState,
    List<InvoiceDto> visibleItems,
    SupplierInvoiceDetailCubit detailCubit,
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
              'DISPUTED',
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
            if (widget.initialPoId != null && widget.initialPoId!.isNotEmpty)
              ChipBadge(
                label: 'PO Filter â€¢ Clear',
                tone: StatusTone.cyan,
                selected: true,
                onTap: () => context.go('/procurement/invoices'),
              ),
            if (widget.initialGrnId != null && widget.initialGrnId!.isNotEmpty)
              ChipBadge(
                label: 'Receipt Filter • Clear',
                tone: StatusTone.cyan,
                selected: true,
                onTap: () => context.go('/procurement/invoices'),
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
                ...detailState.branches.map(
                  (b) => DropdownMenuItem<String?>(
                    value: b.id,
                    child: Text('${b.code} â€” ${b.name}'),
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
                ...detailState.suppliers.map(
                  (s) => DropdownMenuItem<String?>(
                    value: s.id,
                    child: Text('${s.code} â€” ${s.name}'),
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
                    ? '${invState.query.startDate ?? ''} â†’ ${invState.query.endDate ?? ''}'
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
          child: invState.isLoading && visibleItems.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : visibleItems.isEmpty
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
                      itemCount: visibleItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final inv = visibleItems[idx];
                        final supName = inv.supplierName.isNotEmpty
                            ? inv.supplierName
                            : detailState.suppliers
                                    .where((s) => s.id == inv.supplierId)
                                    .map((s) => s.name)
                                    .firstOrNull ??
                                inv.supplierId;
                        final branchLabel = inv.branchName.isNotEmpty
                            ? inv.branchName
                            : detailState.branches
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
                          grnNumber: inv.receiptNumber,
                          totalAmount: inv.totalAmount,
                          paidAmount: inv.paidAmount,
                          dueDate: inv.dueDate,
                          timestamp: _shortTimestamp(inv.createdAt),
                          onTap: () => _selectInvoice(detailCubit, inv),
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
            'PAGE ${meta.page} OF ${meta.totalPages} â€¢ ${meta.total} TOTAL',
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
    SupplierInvoiceDetailState detailState,
    PaginatedState<InvoiceDto> invState,
    SupplierInvoiceDetailCubit detailCubit,
    SupplierInvoiceListCubit invListCubit,
  ) {
    final type = context.type;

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

    final detail = detailState.invoice?.id == _selectedInvoiceId
        ? detailState.invoice
        : invState.items.where((i) => i.id == _selectedInvoiceId).firstOrNull;

    if (detailState.isLoading && detail == null) {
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

    final balance =
        (detail.totalAmount - detail.paidAmount).clamp(0.0, double.infinity);

    return SupplierInvoiceDocumentView(
      invoice: detail,
      poDetail: detailState.poDetail,
      receiptDetail: detailState.receiptDetail,
      supplier: detailState.supplier,
      branch: detailState.branch,
      isLoading: detailState.isLoading,
      isSubmitting: detailState.isSubmitting,
      onApprove: () async {
        final ok = await detailCubit.approveInvoice(detail.id);
        if (ok) await invListCubit.load();
      },
      onDispute: () => _showDisputeModal(
        context,
        detailCubit,
        invListCubit,
        detail,
      ),
      onPay: () => _showPayModal(
        context,
        detailCubit,
        invListCubit,
        detail,
        balance,
      ),
      onVoid: () async {
        final ok = await ObsidianConfirmModal.show(
          context,
          title: 'Void Supplier Invoice?',
          message: 'Void ${detail.invoiceNumber}?',
          confirmLabel: 'Void',
          isDanger: true,
        );
        if (ok) {
          final voided = await detailCubit.voidInvoice(detail.id);
          if (voided) await invListCubit.load();
        }
      },
    );
  }

  Future<void> _showPayModal(
    BuildContext context,
    SupplierInvoiceDetailCubit detailCubit,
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
              '${inv.invoiceNumber} â€¢ Remaining Balance: \$${balance.toStringAsFixed(2)}',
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
            await detailCubit.payInvoice(inv.id, amount: amt);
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
    SupplierInvoiceDetailCubit detailCubit,
    SupplierInvoiceListCubit invListCubit,
    SupplierInvoiceDetailState state,
  ) async {
    String? branchId =
        context.read<BranchContextCubit>().state.activeBranchId ??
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
            final created = await detailCubit.createInvoice(
              CreateInvoiceReq(
                invoiceNumber: numCtrl.text.trim(),
                branchId: branchId!,
                supplierId: supplierId!,
                poId: poId,
                stockReceiptId: grnId,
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
                              '${b.code} â€” ${b.name}',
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
                              '${s.code} â€” ${s.name}',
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
                        labelText: 'Stock Receipt (Optional)',
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('None'),
                        ),
                        ...state.receipts.map(
                          (g) => DropdownMenuItem<String?>(
                            value: g.id,
                            child: Text(
                              g.receiptNumber,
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
  Future<void> _showDisputeModal(
    BuildContext context,
    SupplierInvoiceDetailCubit detailCubit,
    SupplierInvoiceListCubit invListCubit,
    InvoiceDto invoice,
  ) async {
    final reasonCtrl = TextEditingController();
    String? errorText;
    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Dispute Invoice ${invoice.invoiceNumber}',
          subtitle: 'Flag 3-way match variance or quantity discrepancy.',
          icon: Icons.report_problem_outlined,
          endpointTag: 'POST /api/invoices/${invoice.id}/dispute',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Submit Dispute',
          onPrimary: () async {
            final reason = reasonCtrl.text.trim();
            if (reason.isEmpty) {
              setModalState(() => errorText = 'Dispute reason is required.');
              return;
            }
            final ok = await detailCubit.disputeInvoice(invoice.id, reason);
            if (ok && ctx.mounted) {
              Navigator.pop(ctx);
              await invListCubit.load();
            }
          },
          body: TextField(
            controller: reasonCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Dispute Reason *',
              hintText: 'Unit price / received quantity mismatch',
              errorText: errorText,
            ),
            onChanged: (_) => setModalState(() => errorText = null),
          ),
        ),
      ),
    );
    reasonCtrl.dispose();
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
                        'RCPT: $grnNumber',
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
