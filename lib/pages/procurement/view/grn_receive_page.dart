import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/procurement_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/procurement_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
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
}

/// Multi-Line Receiving Dock (GRN) & GRN History Console (`/procurement/grn/receive`).
class GrnReceivePage extends StatelessWidget {
  const GrnReceivePage({
    super.key,
    required this.client,
    this.poId,
  });

  final GlassAluApiClient client;
  final String? poId;

  @override
  Widget build(BuildContext context) {
    final branchId = context.read<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) {
        final cubit = ProcurementCubit(client)..load(branchId: branchId);
        if (poId != null && poId!.isNotEmpty) {
          cubit.loadPurchaseOrderDetail(poId!);
        }
        return cubit;
      },
      child: _GrnReceiveView(initialPoId: poId),
    );
  }
}

class _GrnReceiveView extends StatefulWidget {
  const _GrnReceiveView({this.initialPoId});
  final String? initialPoId;

  @override
  State<_GrnReceiveView> createState() => _GrnReceiveViewState();
}

class _GrnReceiveViewState extends State<_GrnReceiveView> {
  int _tab = 0;
  String? _selectedPoId;
  final _grnCtrl = TextEditingController(
    text: 'GRN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
  );
  final _deliveryRefCtrl = TextEditingController();
  final _invoiceCtrl = TextEditingController(
    text: 'SINV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
  );
  final _taxCtrl = TextEditingController(text: '15.0');
  bool _autoInvoice = true;
  bool _submitting = false;
  List<_GrnLineDraft> _lineDrafts = [];
  String? _loadedDetailPoId;

  @override
  void initState() {
    super.initState();
    _selectedPoId = widget.initialPoId;
  }

  void _syncDrafts(PurchaseOrderDetailDto detail) {
    if (_loadedDetailPoId == detail.id) return;
    _loadedDetailPoId = detail.id;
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
    final auth = context.read<AuthBloc>().state;
    final operatorId =
        auth is AuthAuthenticated ? auth.user.id : 'supervisor';

    final inputs = _lineDrafts
        .map(
          (d) => GrnLineInput(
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
    final receipt = await cubit.receiveGrn(
      ReceiveGrnReq(
        grnNumber: _grnCtrl.text.trim(),
        poId: _selectedPoId!,
        receivedBy: operatorId,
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
      AppSnack.show(
        context,
        'GRN ${receipt.grnNumber} posted • PO: ${receipt.poStatus} • Received: \$${receipt.totalReceivedCost.toStringAsFixed(2)}',
        AppSnackSeverity.success,
      );
      context.go('/procurement');
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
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
          final openPos = state.purchaseOrders
              .where((p) =>
                  p.status == 'APPROVED' ||
                  p.status == 'PARTIAL' ||
                  p.status == 'PARTIALLY_RECEIVED')
              .toList();

          if (_selectedPoId == null && openPos.isNotEmpty) {
            _selectedPoId = openPos.first.id;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) cubit.loadPurchaseOrderDetail(_selectedPoId!);
            });
          }

          if (state.selectedPoDetail != null &&
              state.selectedPoDetail!.id == _selectedPoId) {
            _syncDrafts(state.selectedPoDetail!);
          }

          return Padding(
            padding: EdgeInsets.all(context.isPhone ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ProcurementSubnavBar(
                  currentRoute: '/procurement/grn/receive',
                ),
                const SizedBox(height: 10),
                ObsidianPageHeader(
                  breadcrumb: 'PROCUREMENT / TRUCK UNLOADING & GRN DOCK',
                  title: AppLocalizations.of(context).procGrnTitle,
                  rbacPills: const [
                    ObsidianRbacPill(
                      label: 'MOVING WAC + LEDGER ATOMIC',
                      color: AppPalette.statusAvailable,
                    ),
                  ],
                  tabs: [
                    ObsidianTabItem(
                      label: AppLocalizations.of(context).procReceiveDelivery,
                      count: openPos.length,
                      icon: Icons.local_shipping_outlined,
                    ),
                    ObsidianTabItem(
                      label: AppLocalizations.of(context).procGrnHistory,
                      count: state.grns.length,
                      icon: Icons.history,
                    ),
                  ],
                  selectedTabIndex: _tab,
                  onTabChanged: (v) => setState(() => _tab = v),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _tab == 0
                      ? _buildReceiveTab(context, cubit, state, openPos, type)
                      : _buildHistoryTab(context, state, type),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReceiveTab(
    BuildContext context,
    ProcurementCubit cubit,
    ProcurementState state,
    List<PurchaseOrderSummaryDto> openPos,
    AppTypography type,
  ) {
    if (openPos.isEmpty && !state.isLoading) {
      return Center(
        child: Text(
          'No APPROVED or PARTIALLY_RECEIVED Purchase Orders awaiting unloading.',
          style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      );
    }

    return SingleChildScrollView(
      child: GlassPanel(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 280,
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _selectedPoId,
                    dropdownColor: AppPalette.surfaceContainer,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context).procPurchaseOrder,
                    ),
                    items: openPos
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(
                              '${p.poNumber} (${p.status})',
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
                        _lineDrafts = [];
                      });
                      cubit.loadPurchaseOrderDetail(v);
                    },
                  ),
                ),
                SizedBox(
                  width: 200,
                  child: TextFormField(
                    controller: _grnCtrl,
                    decoration: InputDecoration(
            labelText: AppLocalizations.of(context).procGrnNumber,
          ),
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: TextFormField(
                    controller: _deliveryRefCtrl,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context).procDeliveryNoteRef,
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
                  width: 300,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(AppLocalizations.of(context).procAutoGenerateAp),
                    value: _autoInvoice,
                    onChanged: (v) => setState(() => _autoInvoice = v),
                  ),
                ),
                if (_autoInvoice) ...[
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      controller: _invoiceCtrl,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).procSupplierInvoiceHash,
                        isDense: true,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 110,
                    child: TextFormField(
                      controller: _taxCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).procTaxPct,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: NeonButton(
                label: _submitting
                    ? 'Posting GRN...'
                    : 'Commit GRN & Update Moving WAC',
                icon: Icons.verified_outlined,
                variant: NeonButtonVariant.primary,
                onPressed: _submitting ? null : () => _submit(cubit),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrnLineCard(
    _GrnLineDraft d,
    List<MaterialDto> materials,
    AppTypography type,
  ) {
    final matName = materials
            .where((m) => m.id == d.line.materialId)
            .map((m) => '${m.code} — ${m.name}')
            .firstOrNull ??
        d.line.skuOrQr;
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
            width: 240,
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
            width: 110,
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
            width: 110,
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
            width: 130,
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

  Widget _buildHistoryTab(
    BuildContext context,
    ProcurementState state,
    AppTypography type,
  ) {
    if (state.grns.isEmpty) {
      return Center(
        child: Text(
          'No Goods Received Notes recorded yet.',
          style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      );
    }
    return ListView.separated(
      itemCount: state.grns.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, idx) {
        final g = state.grns[idx];
        return GlassPanel(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              StatusBadge(
                label: g.isCashAndCarry ? 'CASH & CARRY' : 'PO GRN',
                tone: g.isCashAndCarry ? StatusTone.warning : StatusTone.available,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.grnNumber,
                      style: type.mono12Bold.copyWith(
                        color: AppPalette.onSurface,
                      ),
                    ),
                    Text(
                      'Received by: ${g.receivedBy} • ${g.receivedAt}',
                      style: type.mono11.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '\$${g.totalReceivedCost.toStringAsFixed(2)}',
                style: type.mono16BoldTight.copyWith(
                  color: AppPalette.primary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
