import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/cubit/sales_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/widgets/invoice_document_view.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_selectable_card.dart';
import 'package:go_router/go_router.dart';

/// Screen 2.3: Customer Invoices & Multi-Tender Payment Ledger (`/sales/invoices` & `/sales/invoices/:id`).
class CustomerInvoicesPage extends StatelessWidget {
  const CustomerInvoicesPage({
    super.key,
    required this.client,
    this.initialInvoiceId,
    this.initialCustomerId,
    this.initialSalesOrderId,
    this.initialStatus,
  });

  final GlassAluApiClient client;
  final String? initialInvoiceId;
  final String? initialCustomerId;
  final String? initialSalesOrderId;
  final String? initialStatus;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CustomerInvoicesCubit(
        client,
        initialCustomerId: initialCustomerId,
        initialSalesOrderId: initialSalesOrderId,
        initialStatus: initialStatus,
      )..load(),
      child: _CustomerInvoicesView(
        initialInvoiceId: initialInvoiceId,
        initialCustomerId: initialCustomerId,
        initialSalesOrderId: initialSalesOrderId,
        initialStatus: initialStatus,
      ),
    );
  }
}

class _CustomerInvoicesView extends StatefulWidget {
  const _CustomerInvoicesView({
    this.initialInvoiceId,
    this.initialCustomerId,
    this.initialSalesOrderId,
    this.initialStatus,
  });
  final String? initialInvoiceId;
  final String? initialCustomerId;
  final String? initialSalesOrderId;
  final String? initialStatus;

  @override
  State<_CustomerInvoicesView> createState() => _CustomerInvoicesViewState();
}

class _CustomerInvoicesViewState extends State<_CustomerInvoicesView> {
  CustomerInvoiceDto? _selected;
  Map<String, dynamic>? _selectedDetail;
  SalesOrderDto? _selectedOrder;
  BranchDto? _selectedBranch;
  bool _loadingDetail = false;
  late String _statusFilter = widget.initialStatus ?? 'ALL';
  bool _initialHandled = false;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialInvoiceId != null &&
        widget.initialInvoiceId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _loadInvoiceById(
          context.read<CustomerInvoicesCubit>(),
          widget.initialInvoiceId!,
        );
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInvoiceById(
    CustomerInvoicesCubit cubit,
    String invoiceId,
  ) async {
    setState(() => _loadingDetail = true);
    final ctx = await cubit.loadInvoiceFullContext(invoiceId);
    if (!mounted) return;
    if (ctx.detail != null) {
      setState(() {
        _selected = CustomerInvoiceDto.fromJson(ctx.detail!);
        _selectedDetail = ctx.detail;
        _selectedOrder = ctx.order;
        _selectedBranch = ctx.branch;
        _loadingDetail = false;
      });
    } else {
      setState(() => _loadingDetail = false);
    }
  }

  Future<void> _pickDateRange(
    CustomerInvoicesCubit cubit,
    PaginatedState<CustomerInvoiceDto> state,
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

  Future<void> _selectInvoice(
    CustomerInvoicesCubit cubit,
    CustomerInvoiceDto inv,
  ) async {
    setState(() {
      _selected = inv;
      _loadingDetail = true;
      _selectedOrder = null;
      _selectedBranch = null;
    });
    final ctx = await cubit.loadInvoiceFullContext(
      inv.id,
      salesOrderId: inv.salesOrderId,
      branchId: inv.branchId,
    );
    if (!mounted || _selected?.id != inv.id) return;
    setState(() {
      _selectedDetail = ctx.detail;
      _selectedOrder = ctx.order;
      _selectedBranch = ctx.branch;
      _loadingDetail = false;
    });
  }

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return StatusTone.available;
      case 'VOID':
      case 'OVERDUE':
        return StatusTone.occupied;
      case 'PARTIAL':
      case 'PARTIALLY_PAID':
        return StatusTone.warning;
      default:
        return StatusTone.cyan;
    }
  }

  Color _statusAccent(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
        return AppPalette.statusAvailable;
      case 'VOID':
      case 'OVERDUE':
        return AppPalette.statusOccupied;
      case 'PARTIAL':
      case 'PARTIALLY_PAID':
        return AppPalette.statusWarning;
      default:
        return AppPalette.primaryContainer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<CustomerInvoicesCubit>();

    return BlocConsumer<CustomerInvoicesCubit,
        PaginatedState<CustomerInvoiceDto>>(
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
          if (widget.initialInvoiceId != null) {
            final match = items
                .where((i) => i.id == widget.initialInvoiceId)
                .firstOrNull;
            if (match != null) {
              _selected = match;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _selectInvoice(cubit, match);
              });
            }
          } else {
            _selected = items.first;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _selected != null) {
                _selectInvoice(cubit, _selected!);
              }
            });
          }
        }
        final pagination = state.meta;
        final currentPage = pagination?.page ?? state.query.page ?? 1;
        final totalPages = pagination?.totalPages ?? 1;
        final totalEntries = pagination?.total ?? items.length;
        final type = context.type;

        final totalInvoiced =
            items.fold<double>(0, (s, i) => s + i.totalAmount);
        final totalPaid = items.fold<double>(0, (s, i) => s + i.paidAmount);
        final totalDue = items.fold<double>(0, (s, i) => s + i.balanceDue);
        final settledCount =
            items.where((i) => i.status == 'PAID').length;

        return ObsidianMasterDetail(
          hasSelection: _selected != null,
          onBackToMaster: () => setState(() => _selected = null),
          header: ObsidianPageHeader(
            breadcrumb: 'SALES & ESTIMATING / CUSTOMER INVOICES',
            title: l10n.navSalesInvoices,
            rbacPills: const [
              ObsidianRbacPill(
                label: 'ROLE::SUPERVISOR+',
                color: AppPalette.secondary,
              ),
              ObsidianRbacPill(
                label: 'payments:record [ACTIVE]',
                color: AppPalette.statusAvailable,
              ),
            ],
            actions: [
              NeonButton(
                label: l10n.salesRefresh,
                icon: Icons.refresh,
                dense: true,
                onPressed: () => cubit.load(),
              ),
            ],
          ),
          kpiStrip: ObsidianKpiStrip(
            tiles: [
              ObsidianKpiTile(
                eyebrow: 'Gross Invoiced',
                value: '\$${totalInvoiced.toStringAsFixed(0)}',
                badge: '${items.length} INV',
                accentColor: AppPalette.primaryContainer,
                subtitle: l10n.salesTotalBilled,
              ),
              ObsidianKpiTile(
                eyebrow: 'Total Collected',
                value: '\$${totalPaid.toStringAsFixed(0)}',
                badge: 'SETTLED',
                valueColor: AppPalette.statusAvailable,
                accentColor: AppPalette.statusAvailable,
                progress: totalInvoiced > 0 ? totalPaid / totalInvoiced : 0,
                subtitle: l10n.salesCashAndTransfers,
              ),
              ObsidianKpiTile(
                eyebrow: 'Receivables Due',
                value: '\$${totalDue.toStringAsFixed(0)}',
                badge: totalDue > 0 ? 'ACTION REQ' : 'CLEAR',
                valueColor: totalDue > 0
                    ? AppPalette.statusWarning
                    : AppPalette.statusAvailable,
                accentColor: totalDue > 0
                    ? AppPalette.statusWarning
                    : AppPalette.statusAvailable,
                highlighted: totalDue > 0,
                subtitle: l10n.salesOpenArExposure,
              ),
              ObsidianKpiTile(
                eyebrow: 'Fully Settled',
                value: '$settledCount / ${items.length}',
                badge: 'PAID',
                accentColor: AppPalette.secondary,
                progress: items.isNotEmpty ? settledCount / items.length : 0,
                subtitle: l10n.salesClearedInvoices,
              ),
            ],
          ),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search + Date + Sort
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onSubmitted: (v) => cubit.setSearch(v),
                      decoration: InputDecoration(
                        hintText: 'Search invoice, order, or customer...',
                        prefixIcon: const Icon(Icons.search, size: 16),
                        isDense: true,
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 16),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  cubit.setSearch('');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Date Range',
                    onPressed: () => _pickDateRange(cubit, state),
                    icon: Icon(
                      Icons.date_range,
                      size: 18,
                      color: state.query.startDate != null
                          ? AppPalette.primaryContainer
                          : AppPalette.outline,
                    ),
                  ),
                ],
              ),
              if (widget.initialSalesOrderId != null ||
                  widget.initialCustomerId != null) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    if (widget.initialSalesOrderId != null)
                      ChipBadge(
                        label: 'Order Filter Active â€¢ Clear',
                        tone: StatusTone.cyan,
                        selected: true,
                        onTap: () => context.go('/sales/invoices'),
                      ),
                    if (widget.initialCustomerId != null)
                      ChipBadge(
                        label: 'Customer Filter Active â€¢ Clear',
                        tone: StatusTone.cyan,
                        selected: true,
                        onTap: () => context.go('/sales/invoices'),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final st in const [
                      'ALL',
                      'ISSUED',
                      'PARTIALLY_PAID',
                      'PAID',
                      'OVERDUE',
                      'VOID',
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
                          final inv = items[i];
                          return ObsidianSelectableCard(
                            title: inv.invoiceNumber,
                            subtitle:
                                '${inv.invoiceType} â€¢ ${inv.orderNumber.isNotEmpty ? inv.orderNumber : inv.salesOrderId} â€¢ ${inv.customerName}',
                            badge: StatusBadge(
                              label: inv.status,
                              tone: _statusTone(inv.status),
                            ),
                            trailingPrimary:
                                '\$${inv.totalAmount.toStringAsFixed(2)}',
                            trailingSecondary:
                                'Due \$${inv.balanceDue.toStringAsFixed(2)}',
                            footerLeft:
                                'Paid \$${inv.paidAmount.toStringAsFixed(2)}',
                            footerRight: inv.dueDate ?? 'No due date',
                            accentColor: _statusAccent(inv.status),
                            selected: _selected?.id == inv.id,
                            onTap: () => _selectInvoice(cubit, inv),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 8),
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
                      'PAGE $currentPage OF $totalPages â€¢ $totalEntries TOTAL',
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: currentPage > 1
                              ? () => cubit.load(page: currentPage - 1)
                              : null,
                          icon: const Icon(Icons.chevron_left, size: 18),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: currentPage < totalPages
                              ? () => cubit.load(page: currentPage + 1)
                              : null,
                          icon: const Icon(Icons.chevron_right, size: 18),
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
                  child: Center(child: Text('Select an invoice')),
                )
              : InvoiceDocumentView(
                  invoice: _selected!,
                  detail: _selectedDetail,
                  order: _selectedOrder,
                  branch: _selectedBranch,
                  isLoading: _loadingDetail,
                  onRecordPayment: () =>
                      _showPaymentSheet(context, cubit, _selected!),
                  onVoidInvoice: _selected!.paidAmount == 0 &&
                          !const {'VOID', 'PAID'}
                              .contains(_selected!.status.toUpperCase())
                      ? () async {
                          final ok = await cubit.voidInvoice(_selected!.id);
                          if (ok && mounted) {
                            await _selectInvoice(cubit, _selected!);
                          }
                        }
                      : null,
                ),
        );
      },
    );
  }

  Future<void> _showPaymentSheet(
    BuildContext context,
    CustomerInvoicesCubit cubit,
    CustomerInvoiceDto inv,
  ) async {
    final payNoCtrl = TextEditingController(
      text: 'PAY-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );
    final amountCtrl = TextEditingController(
      text: inv.balanceDue.toStringAsFixed(2),
    );
    final refCtrl = TextEditingController();
    var method = 'BANK_TRANSFER';

    final ok = await showObsidianModal<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final modalL10n = AppLocalizations.of(ctx);
          final entered = double.tryParse(amountCtrl.text) ?? 0.0;
          final remaining = (inv.balanceDue - entered).clamp(0.0, double.infinity);
          return ObsidianModal(
            title: modalL10n.salesRecordPaymentTitle,
            subtitle: modalL10n.salesRecordPaymentSubtitle(
              inv.invoiceNumber,
              inv.balanceDue.toStringAsFixed(2),
            ),
            endpointTag: 'POST /api/sales/invoices/${inv.id}/payments',
            roleTag: 'ROLE::SUPERVISOR+',
            icon: Icons.payments_outlined,
            primaryLabel: modalL10n.salesCommitPaymentReceipt,
            onPrimary: (entered > 0 && entered <= inv.balanceDue + 0.001)
                ? () => Navigator.pop(ctx, true)
                : null,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ObsidianModalSection(
                  number: '01',
                  title: modalL10n.salesPaymentVoucherTender,
                  tag: 'MULTI-TENDER',
                  icon: Icons.account_balance_outlined,
                  child: Column(
                    children: [
                      TextField(
                        controller: payNoCtrl,
                        decoration: InputDecoration(
                          labelText: modalL10n.salesPaymentVoucherNumber,
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: method,
                        dropdownColor: AppPalette.surfaceContainerLow,
                        decoration: InputDecoration(
                          labelText: modalL10n.salesPaymentTenderType,
                        ),
                        items: [
                          DropdownMenuItem(
                            value: 'CASH',
                            child: Text(modalL10n.salesTenderCash),
                          ),
                          DropdownMenuItem(
                            value: 'BANK_TRANSFER',
                            child: Text(modalL10n.salesTenderBankTransfer),
                          ),
                          DropdownMenuItem(
                            value: 'MOBILE_MONEY',
                            child: Text(modalL10n.salesTenderMobileMoney),
                          ),
                          DropdownMenuItem(
                            value: 'CHEQUE',
                            child: Text(modalL10n.salesTenderCheque),
                          ),
                        ],
                        onChanged: (v) => setState(() => method = v ?? method),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ObsidianModalSection(
                  number: '02',
                  title: modalL10n.salesAmountLedgerSim,
                  tag: 'REAL-TIME IMPACT',
                  icon: Icons.calculate_outlined,
                  accentColor: AppPalette.secondary,
                  child: Column(
                    children: [
                      TextField(
                        controller: amountCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText:
                              '${modalL10n.salesPaidAmount.toUpperCase()} (${modalL10n.salesBalanceDue.toUpperCase()}: \$${inv.balanceDue.toStringAsFixed(2)})',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: refCtrl,
                        decoration: InputDecoration(
                          labelText: modalL10n.salesWireReference,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ObsidianKpiStrip(
                        tiles: [
                          ObsidianKpiTile(
                            eyebrow: 'Current Due',
                            value: '\$${inv.balanceDue.toStringAsFixed(2)}',
                            accentColor: AppPalette.outline,
                          ),
                          ObsidianKpiTile(
                            eyebrow: 'Applied',
                            value: '-\$${entered.toStringAsFixed(2)}',
                            valueColor: AppPalette.primaryContainer,
                            accentColor: AppPalette.primaryContainer,
                          ),
                          ObsidianKpiTile(
                            eyebrow: 'New Balance',
                            value: '\$${remaining.toStringAsFixed(2)}',
                            valueColor: remaining <= 0.01
                                ? AppPalette.statusAvailable
                                : AppPalette.statusWarning,
                            accentColor: remaining <= 0.01
                                ? AppPalette.statusAvailable
                                : AppPalette.statusWarning,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    if (ok == true) {
      final msg = await cubit.recordPayment(
        inv.id,
        paymentNumber: payNoCtrl.text.trim(),
        paymentMethod: method,
        amount: double.tryParse(amountCtrl.text) ?? inv.balanceDue,
        referenceNo: refCtrl.text.trim(),
      );
      if (msg != null && context.mounted) {
        AppSnack.show(context, msg, AppSnackSeverity.success);
        await _selectInvoice(cubit, inv);
      }
    }
  }
}
