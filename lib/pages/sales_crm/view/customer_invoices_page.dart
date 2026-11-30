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
import 'package:glass_alu_workshop_flutter/widgets/obsidian_selectable_card.dart';

/// Screen 2.3: Customer Invoices & Multi-Tender Payment Ledger (`/sales/invoices` & `/sales/invoices/:id`).
class CustomerInvoicesPage extends StatelessWidget {
  const CustomerInvoicesPage({
    super.key,
    required this.client,
    this.initialInvoiceId,
  });

  final GlassAluApiClient client;
  final String? initialInvoiceId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CustomerInvoicesCubit(client)..load(),
      child: _CustomerInvoicesView(initialInvoiceId: initialInvoiceId),
    );
  }
}

class _CustomerInvoicesView extends StatefulWidget {
  const _CustomerInvoicesView({this.initialInvoiceId});
  final String? initialInvoiceId;

  @override
  State<_CustomerInvoicesView> createState() => _CustomerInvoicesViewState();
}

class _CustomerInvoicesViewState extends State<_CustomerInvoicesView> {
  CustomerInvoiceDto? _selected;
  Map<String, dynamic>? _selectedDetail;
  bool _loadingDetail = false;
  String _statusFilter = 'ALL';
  bool _initialHandled = false;

  Future<void> _selectInvoice(
    CustomerInvoicesCubit cubit,
    CustomerInvoiceDto inv,
  ) async {
    setState(() {
      _selected = inv;
      _loadingDetail = true;
    });
    final detail = await cubit.getInvoiceDetail(inv.id);
    if (!mounted) return;
    setState(() {
      _selectedDetail = detail;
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
        return AppPalette.statusWarning;
      default:
        return AppPalette.primaryContainer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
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
            _selected = items
                    .where((i) => i.id == widget.initialInvoiceId)
                    .firstOrNull ??
                items.first;
          } else {
            _selected = items.first;
          }
          if (_selected != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _selected != null) {
                _selectInvoice(cubit, _selected!);
              }
            });
          }
        }

        final totalInvoiced =
            items.fold<double>(0, (s, i) => s + i.totalAmount);
        final totalPaid = items.fold<double>(0, (s, i) => s + i.paidAmount);
        final totalDue = items.fold<double>(0, (s, i) => s + i.balanceDue);
        final settledCount =
            items.where((i) => i.status == 'PAID').length;

        return ObsidianMasterDetail(
          hasSelection: _selected != null,
          onBackToMaster: () => setState(() => _selected = null),
          header: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ACCOUNTS RECEIVABLE / SETTLEMENT LEDGER',
                    style: type.mono10.copyWith(
                      color: AppPalette.primaryContainer,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    l10n.navSalesInvoices,
                    style: type.sans18.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              NeonButton(
                label: 'Refresh',
                icon: Icons.refresh,
                dense: true,
                onPressed: () => cubit.load(),
              ),
            ],
          ),
          kpiStrip: ObsidianKpiStrip(
            cards: [
              MetricCard(
                label: 'Gross Invoiced',
                value: '\$${totalInvoiced.toStringAsFixed(0)}',
                icon: Icons.receipt_long_outlined,
                tone: StatusTone.cyan,
              ),
              MetricCard(
                label: 'Total Collected',
                value: '\$${totalPaid.toStringAsFixed(0)}',
                icon: Icons.payments_outlined,
                tone: StatusTone.available,
              ),
              MetricCard(
                label: 'Receivables Due',
                value: '\$${totalDue.toStringAsFixed(0)}',
                icon: Icons.account_balance_wallet_outlined,
                tone: totalDue > 0 ? StatusTone.warning : StatusTone.available,
              ),
              MetricCard(
                label: 'Fully Settled',
                value: '$settledCount / ${items.length}',
                icon: Icons.verified_outlined,
                tone: StatusTone.available,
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
                      'UNPAID',
                      'PARTIAL',
                      'PAID',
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
                            subtitle: inv.invoiceType,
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
            ],
          ),
          detail: _selected == null
              ? const GlassPanel(
                  child: Center(child: Text('Select an invoice')),
                )
              : _InvoiceDetailPane(
                  invoice: _selected!,
                  detail: _selectedDetail,
                  isLoading: _loadingDetail,
                  onRecordPayment: () =>
                      _showPaymentSheet(context, cubit, _selected!),
                  onVoidInvoice: _selected!.paidAmount == 0 &&
                          _selected!.status != 'VOID'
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

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppPalette.chromePanel,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Record Customer Payment • ${inv.invoiceNumber}',
                style: context.type.sans16.copyWith(
                  color: AppPalette.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: payNoCtrl,
                decoration:
                    const InputDecoration(labelText: 'Payment Number'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: method,
                decoration:
                    const InputDecoration(labelText: 'Payment Tender'),
                items: const [
                  DropdownMenuItem(value: 'CASH', child: Text('CASH')),
                  DropdownMenuItem(
                    value: 'BANK_TRANSFER',
                    child: Text('BANK_TRANSFER'),
                  ),
                  DropdownMenuItem(
                    value: 'MOBILE_MONEY',
                    child: Text('MOBILE_MONEY'),
                  ),
                  DropdownMenuItem(value: 'CHEQUE', child: Text('CHEQUE')),
                ],
                onChanged: (v) => setState(() => method = v ?? method),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText:
                      'Amount (Balance Due: \$${inv.balanceDue.toStringAsFixed(2)})',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: refCtrl,
                decoration: const InputDecoration(
                  labelText: 'Reference / Cheque / Txn ID',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  NeonButton(
                    label: 'Post Payment',
                    icon: Icons.payments_outlined,
                    variant: NeonButtonVariant.primary,
                    onPressed: () => Navigator.pop(ctx, true),
                  ),
                ],
              ),
            ],
          ),
        ),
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

class _InvoiceDetailPane extends StatelessWidget {
  const _InvoiceDetailPane({
    required this.invoice,
    required this.detail,
    required this.isLoading,
    required this.onRecordPayment,
    this.onVoidInvoice,
  });

  final CustomerInvoiceDto invoice;
  final Map<String, dynamic>? detail;
  final bool isLoading;
  final VoidCallback onRecordPayment;
  final VoidCallback? onVoidInvoice;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final payments = (detail?['payments'] as List?) ?? const [];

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
                    invoice.invoiceNumber,
                    style: type.mono16BoldTight.copyWith(
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                  Text(
                    '${invoice.invoiceType} • Order ${invoice.salesOrderId}',
                    style: type.mono10.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  if (onVoidInvoice != null)
                    NeonButton(
                      label: 'Void Invoice',
                      icon: Icons.block,
                      variant: NeonButtonVariant.danger,
                      dense: true,
                      onPressed: onVoidInvoice,
                    ),
                  if (invoice.balanceDue > 0 && invoice.status != 'VOID')
                    NeonButton(
                      label: 'Record Payment',
                      icon: Icons.payments_outlined,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: onRecordPayment,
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
                label: 'Invoice Total',
                value: '\$${invoice.totalAmount.toStringAsFixed(2)}',
                tone: StatusTone.cyan,
              ),
              MetricCard(
                label: 'Paid Amount',
                value: '\$${invoice.paidAmount.toStringAsFixed(2)}',
                tone: StatusTone.available,
              ),
              MetricCard(
                label: 'Balance Due',
                value: '\$${invoice.balanceDue.toStringAsFixed(2)}',
                tone: invoice.balanceDue > 0
                    ? StatusTone.warning
                    : StatusTone.available,
              ),
              MetricCard(
                label: 'COGS',
                value: '\$${invoice.cogsAmount.toStringAsFixed(2)}',
                tone: StatusTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'SETTLEMENT & PAYMENT HISTORY (${payments.length})',
                style: type.mono10.copyWith(
                  color: AppPalette.primaryContainer,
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
            child: payments.isEmpty
                ? Center(
                    child: Text(
                      'No payments recorded against this invoice yet.',
                      style: type.sans12.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: payments.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      color: AppPalette.glassStroke,
                    ),
                    itemBuilder: (_, i) {
                      final p = payments[i] as Map<String, dynamic>;
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.check_circle,
                          size: 18,
                          color: AppPalette.statusAvailable,
                        ),
                        title: Text(
                          '${p['payment_number'] ?? 'PAY'} • ${p['payment_method'] ?? ''}',
                          style: type.mono12.copyWith(
                            color: AppPalette.onSurface,
                          ),
                        ),
                        subtitle: Text(
                          'Ref: ${p['reference_no'] ?? '-'} • ${p['created_at'] ?? ''}',
                          style: type.mono10.copyWith(
                            color: AppPalette.onSurfaceVariant,
                          ),
                        ),
                        trailing: Text(
                          '\$${((p['amount'] ?? 0) as num).toDouble().toStringAsFixed(2)}',
                          style: type.mono12.copyWith(
                            color: AppPalette.statusAvailable,
                            fontWeight: FontWeight.w700,
                          ),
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
