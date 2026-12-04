import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_selectable_card.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/procurement_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/procurement_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_confirm_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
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
    return BlocProvider(
      create: (_) => ProcurementCubit(client)..load(branchId: branchId),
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
  InvoiceDto? _selected;
  String _statusFilter = 'ALL';
  String _search = '';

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
    final cubit = context.read<ProcurementCubit>();

    return BlocListener<BranchContextCubit, BranchContextState>(
      listenWhen: (p, c) => p.activeBranchId != c.activeBranchId,
      listener: (_, bState) => cubit.load(branchId: bState.activeBranchId),
      child: BlocConsumer<ProcurementCubit, ProcurementState>(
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
          final q = _search.trim().toLowerCase();
          final invs = state.supplierInvoices.where((inv) {
            if (_statusFilter != 'ALL' &&
                inv.status.toUpperCase() != _statusFilter) {
              return false;
            }
            if (q.isEmpty) return true;
            return inv.invoiceNumber.toLowerCase().contains(q) ||
                inv.supplierId.toLowerCase().contains(q);
          }).toList();

          if (_selected != null) {
            _selected =
                invs.where((i) => i.id == _selected!.id).firstOrNull;
          }
          _selected ??= invs.firstOrNull;

          final totalAp = state.supplierInvoices
              .fold<double>(0, (s, i) => s + i.totalAmount);
          final totalPaid = state.supplierInvoices
              .fold<double>(0, (s, i) => s + i.paidAmount);
          final outstanding = (totalAp - totalPaid).clamp(0.0, double.infinity);

          return ObsidianMasterDetail(
            hasSelection: _selected != null,
            onBackToMaster: () => setState(() => _selected = null),
            header: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ProcurementSubnavBar(
                  currentRoute: '/procurement/invoices',
                ),
                const SizedBox(height: 10),
                ObsidianPageHeader(
                  breadcrumb: 'PROCUREMENT & AP / 3-WAY MATCH & SETTLEMENT',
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
                      onPressed: () =>
                          _showCreateInvoiceModal(context, cubit, state),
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
                  footerLeft: '${state.supplierInvoices.length} total bills',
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
            master: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ObsidianFilterBar(
                  searchHint: l10n.procSearchInvoiceHint,
                  onSearchChanged: (v) => setState(() => _search = v),
                  onRefresh: () => cubit.load(branchId: state.activeBranchId),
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
                        tone: st == 'ALL'
                            ? StatusTone.cyan
                            : _statusTone(st),
                        selected: _statusFilter == st,
                        onTap: () => setState(() => _statusFilter = st),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: state.isLoading && invs.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.separated(
                          itemCount: invs.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final inv = invs[idx];
                            final supName = state.suppliers
                                    .where((s) => s.id == inv.supplierId)
                                    .map((s) => s.name)
                                    .firstOrNull ??
                                inv.supplierId;

                            return VitreousSelectableCard(
                              selected: _selected?.id == inv.id,
                              accentColor: _statusAccent(inv.status),
                              onTap: () => setState(() => _selected = inv),
                              primaryCode: inv.invoiceNumber,
                              branchPill: inv.paymentMethod,
                              title: supName,
                              trailingValue:
                                  '\$${inv.totalAmount.toStringAsFixed(2)}',
                              statusBadge: StatusBadge(
                                label: inv.status,
                                tone: _statusTone(inv.status),
                              ),
                              progressLeft:
                                  'Paid \$${inv.paidAmount.toStringAsFixed(2)}',
                              progressRight: inv.createdAt,
                            );
                          },
                        ),
                ),
              ],
            ),
            detail: _selected == null
                ? const SizedBox.shrink()
                : _buildInspector(context, cubit, state, _selected!),
          );
        },
      ),
    );
  }

  Widget _buildInspector(
    BuildContext context,
    ProcurementCubit cubit,
    ProcurementState state,
    InvoiceDto inv,
  ) {
    final type = context.type;
    final auth = context.watch<AuthBloc>().state;
    final isAdmin =
        auth is AuthAuthenticated && auth.hasRole(WorkshopRole.admin);
    final balance = (inv.totalAmount - inv.paidAmount).clamp(0.0, double.infinity);

    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.invoiceNumber,
                      style: type.sans18.copyWith(
                        color: AppPalette.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${inv.supplierName.isNotEmpty ? '${inv.supplierName} • ' : ''}Method: ${inv.paymentMethod} • ${inv.createdAt}',
                      style: type.mono11.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(label: inv.status, tone: _statusTone(inv.status)),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _metricTile(context, 'Total Amount',
                  '\$${inv.totalAmount.toStringAsFixed(2)}'),
              _metricTile(
                  context, 'Paid Amount', '\$${inv.paidAmount.toStringAsFixed(2)}'),
              _metricTile(context, 'Balance Due',
                  '\$${balance.toStringAsFixed(2)}'),
              if (inv.subtotalAmount > 0)
                _metricTile(context, 'Subtotal / Tax',
                    '\$${inv.subtotalAmount.toStringAsFixed(2)} / \$${inv.taxAmount.toStringAsFixed(2)}'),
              if (inv.poNumber != null && inv.poNumber!.isNotEmpty)
                _metricTile(context, 'PO Reference', inv.poNumber!),
              if (inv.grnNumber != null && inv.grnNumber!.isNotEmpty)
                _metricTile(context, 'GRN Reference', inv.grnNumber!),
              if (inv.dueDate != null && inv.dueDate!.isNotEmpty)
                _metricTile(context, 'Due Date', inv.dueDate!),
              if (inv.approvedByName != null && inv.approvedByName!.isNotEmpty)
                _metricTile(context, 'Approved By', inv.approvedByName!),
            ],
          ),
          const Spacer(),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (inv.status == 'PENDING_MATCH')
                NeonButton(
                  label: 'Approve Invoice (SUPERVISOR+)',
                  icon: Icons.verified_outlined,
                  variant: NeonButtonVariant.primary,
                  onPressed: () => cubit.approveSupplierInvoice(inv.id),
                ),
              if (inv.status == 'APPROVED' && balance > 0)
                NeonButton(
                  label: isAdmin
                      ? 'Settle Payment (\$${balance.toStringAsFixed(2)})'
                      : 'Settle Payment (ADMIN ONLY)',
                  icon: isAdmin ? Icons.payments_outlined : Icons.lock_outline,
                  variant: NeonButtonVariant.primary,
                  onPressed: isAdmin
                      ? () => _showPayModal(context, cubit, inv, balance)
                      : null,
                ),
              if (inv.status != 'PAID' && inv.status != 'VOID')
                NeonButton(
                  label: AppLocalizations.of(context).salesVoidInvoice,
                  icon: Icons.delete_outline,
                  variant: NeonButtonVariant.danger,
                  onPressed: () async {
                    final ok = await ObsidianConfirmModal.show(
                      context,
                      title: 'Void Supplier Invoice?',
                      message: 'Void ${inv.invoiceNumber}?',
                      confirmLabel: 'Void',
                      isDanger: true,
                    );
                    if (ok) await cubit.voidSupplierInvoice(inv.id);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricTile(BuildContext context, String label, String val) {
    final type = context.type;
    return Container(
      width: 170,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: type.mono10.copyWith(color: AppPalette.outline)),
          const SizedBox(height: 4),
          Text(val,
              style: type.mono16BoldTight.copyWith(color: AppPalette.primary)),
        ],
      ),
    );
  }

  Future<void> _showPayModal(
    BuildContext context,
    ProcurementCubit cubit,
    InvoiceDto inv,
    double balance,
  ) async {
    final amtCtrl = TextEditingController(text: balance.toStringAsFixed(2));
    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => ObsidianModal(
        title: 'Settle Supplier Invoice',
        subtitle: inv.invoiceNumber,
        icon: Icons.payments_outlined,
        endpointTag: 'POST /api/invoices/${inv.id}/pay',
        roleTag: 'ADMIN',
        primaryLabel: 'Confirm Settlement',
        onPrimary: () async {
          final amt = double.tryParse(amtCtrl.text) ?? 0;
          if (amt <= 0) return;
          await cubit.paySupplierInvoice(
            inv.id,
            amount: amt,
          );
          if (ctx.mounted) Navigator.of(ctx).pop();
        },
        body: TextFormField(
          controller: amtCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Settlement Amount (\$)'),
        ),
      ),
    );
  }

  Future<void> _showCreateInvoiceModal(
    BuildContext context,
    ProcurementCubit cubit,
    ProcurementState state,
  ) async {
    String? branchId = state.activeBranchId ??
        (state.branches.isNotEmpty ? state.branches.first.id : null);
    String? supplierId =
        state.suppliers.isNotEmpty ? state.suppliers.first.id : null;
    final numCtrl = TextEditingController(
      text: 'SINV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );
    final subCtrl = TextEditingController(text: '500.00');
    final taxCtrl = TextEditingController(text: '0.00');

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: AppLocalizations.of(ctx).procLogSupplierInvoice,
          subtitle: AppLocalizations.of(ctx).procLogSupplierInvoiceSubtitle,
          icon: Icons.post_add,
          endpointTag: 'POST /api/invoices',
          roleTag: 'SUPERVISOR+',
          primaryLabel: AppLocalizations.of(ctx).procCreateInvoice,
          onPrimary: () async {
            if (branchId == null || supplierId == null) return;
            final created = await cubit.createSupplierInvoice(
              CreateInvoiceReq(
                invoiceNumber: numCtrl.text.trim(),
                branchId: branchId!,
                supplierId: supplierId!,
                subtotalAmount: double.tryParse(subCtrl.text) ?? 0,
                taxAmount: double.tryParse(taxCtrl.text),
                paymentMethod: 'CREDIT_AP',
              ),
            );
            if (created != null && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            mainAxisSize: MainAxisSize.min,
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
                          )))
                      .toList(),
                  onChanged: (v) => setState(() => branchId = v),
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
                          )))
                      .toList(),
                  onChanged: (v) => setState(() => supplierId = v),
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
  }
}
