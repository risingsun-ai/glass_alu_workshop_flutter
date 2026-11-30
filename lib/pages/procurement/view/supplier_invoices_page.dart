import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/procurement_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_selectable_card.dart';

/// Screen 5.4: Supplier Invoices & Accounts Payable (`/procurement/invoices`).
class SupplierInvoicesPage extends StatelessWidget {
  const SupplierInvoicesPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProcurementCubit(client)..load(),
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
  Map<String, dynamic>? _selected;
  String _statusFilter = 'ALL';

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<ProcurementCubit>();

    return BlocConsumer<ProcurementCubit, ProcurementState>(
      listener: (context, state) {
        if (state.feedbackMessage != null) {
          AppSnack.show(
            context,
            state.feedbackMessage!,
            state.feedbackSeverity ?? AppSnackSeverity.info,
          );
          cubit.clearFeedback();
        }
      },
      builder: (context, state) {
        final invs = state.supplierInvoices.where((inv) {
          if (_statusFilter == 'ALL') return true;
          return inv['status']?.toString().toUpperCase() == _statusFilter;
        }).toList();

        if (_selected == null && invs.isNotEmpty) {
          _selected = invs.first;
        }

        final totalAp = state.supplierInvoices.fold<double>(
          0,
          (s, i) => s + ((i['total_amount'] as num?)?.toDouble() ?? 0),
        );
        final totalPaid = state.supplierInvoices.fold<double>(
          0,
          (s, i) => s + ((i['paid_amount'] as num?)?.toDouble() ?? 0),
        );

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
                    'ACCOUNTS PAYABLE / SUPPLIER SETTLEMENT',
                    style: type.mono10.copyWith(
                      color: AppPalette.primaryContainer,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    l10n.navProcurementInvoices,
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
                label: 'Supplier Bills',
                value: '${state.supplierInvoices.length}',
                icon: Icons.receipt_outlined,
                tone: StatusTone.cyan,
              ),
              MetricCard(
                label: 'Total Billed',
                value: '\$${totalAp.toStringAsFixed(0)}',
                icon: Icons.attach_money,
                tone: StatusTone.warning,
              ),
              MetricCard(
                label: 'Paid to Suppliers',
                value: '\$${totalPaid.toStringAsFixed(0)}',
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
                      'PENDING',
                      'APPROVED',
                      'PAID',
                      'VOID',
                    ]) ...[
                      ChipBadge(
                        label: st,
                        tone: st == 'ALL' ? StatusTone.cyan : _statusTone(st),
                        selected: _statusFilter == st,
                        onTap: () => setState(() => _statusFilter = st),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: state.isLoading && state.supplierInvoices.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        itemCount: invs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final inv = invs[i];
                          final st = inv['status']?.toString() ?? 'PENDING';
                          final total =
                              ((inv['total_amount'] ?? 0) as num).toDouble();
                          final paid =
                              ((inv['paid_amount'] ?? 0) as num).toDouble();
                          return ObsidianSelectableCard(
                            title: inv['invoice_number']?.toString() ?? 'INV',
                            subtitle: inv['supplier_name']?.toString() ??
                                inv['supplier_id']?.toString() ??
                                '',
                            badge: StatusBadge(
                              label: st,
                              tone: _statusTone(st),
                            ),
                            trailingPrimary: '\$${total.toStringAsFixed(2)}',
                            trailingSecondary:
                                'Due \$${(total - paid).toStringAsFixed(2)}',
                            footerLeft: 'Paid \$${paid.toStringAsFixed(2)}',
                            footerRight: inv['due_date']?.toString() ?? '',
                            accentColor: _statusAccent(st),
                            selected: _selected?['id'] == inv['id'],
                            onTap: () => setState(() => _selected = inv),
                          );
                        },
                      ),
              ),
            ],
          ),
          detail: _selected == null
              ? const GlassPanel(
                  child: Center(child: Text('Select a supplier invoice')),
                )
              : GlassPanel(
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
                                _selected!['invoice_number']?.toString() ??
                                    'SINV',
                                style: type.mono16BoldTight.copyWith(
                                  color: AppPalette.primaryContainer,
                                ),
                              ),
                              Text(
                                _selected!['supplier_name']?.toString() ??
                                    _selected!['supplier_id']?.toString() ??
                                    '',
                                style: type.sans13.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              if (_selected!['status'] == 'PENDING')
                                NeonButton(
                                  label: 'Approve',
                                  icon: Icons.verified_outlined,
                                  variant: NeonButtonVariant.primary,
                                  dense: true,
                                  onPressed: () =>
                                      cubit.approveSupplierInvoice(
                                    _selected!['id']?.toString() ?? '',
                                  ),
                                ),
                              if (_selected!['status'] == 'APPROVED' ||
                                  _selected!['status'] == 'PARTIAL')
                                NeonButton(
                                  label: 'Pay Supplier',
                                  icon: Icons.payments_outlined,
                                  variant: NeonButtonVariant.primary,
                                  dense: true,
                                  onPressed: () => _showPayDialog(
                                    context,
                                    cubit,
                                    _selected!,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          MetricCard(
                            label: 'Total Amount',
                            value:
                                '\$${((_selected!['total_amount'] ?? 0) as num).toDouble().toStringAsFixed(2)}',
                            tone: StatusTone.cyan,
                          ),
                          MetricCard(
                            label: 'Paid Amount',
                            value:
                                '\$${((_selected!['paid_amount'] ?? 0) as num).toDouble().toStringAsFixed(2)}',
                            tone: StatusTone.available,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Future<void> _showPayDialog(
    BuildContext context,
    ProcurementCubit cubit,
    Map<String, dynamic> inv,
  ) async {
    final total = ((inv['total_amount'] ?? 0) as num).toDouble();
    final paid = ((inv['paid_amount'] ?? 0) as num).toDouble();
    final amountCtrl =
        TextEditingController(text: (total - paid).toStringAsFixed(2));

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppPalette.chromePanel,
        title: Text('Pay ${inv['invoice_number']}'),
        content: TextField(
          controller: amountCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Payment Amount'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm Payment'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await cubit.paySupplierInvoice(
        inv['id']?.toString() ?? '',
        operatorId: 'supervisor',
        amount: double.tryParse(amountCtrl.text) ?? (total - paid),
      );
    }
  }
}
