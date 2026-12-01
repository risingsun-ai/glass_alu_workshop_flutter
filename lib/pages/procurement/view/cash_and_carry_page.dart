import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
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

class _CashCarryDraftItem {
  _CashCarryDraftItem({
    required this.materialId,
    required this.skuOrQr,
    required this.qty,
    required this.unitPrice,
  });

  String materialId;
  String skuOrQr;
  int qty;
  double unitPrice;
  String rackLocation = 'BAY-C1';
}

/// Direct Market Cash & Carry Express Terminal (`/procurement/cash-and-carry`).
/// Executes 1-step atomic PO + GRN + Stock WAC + Ledger + PAID Invoice.
class CashAndCarryPage extends StatelessWidget {
  const CashAndCarryPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.read<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => ProcurementCubit(client)..load(branchId: branchId),
      child: const _CashAndCarryView(),
    );
  }
}

class _CashAndCarryView extends StatefulWidget {
  const _CashAndCarryView();

  @override
  State<_CashAndCarryView> createState() => _CashAndCarryViewState();
}

class _CashAndCarryViewState extends State<_CashAndCarryView> {
  final _tenderRefCtrl = TextEditingController(
    text: 'CC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
  );
  final _taxCtrl = TextEditingController(text: '0.0');
  final _notesCtrl = TextEditingController();
  String? _branchId;
  String? _supplierId;
  final List<_CashCarryDraftItem> _items = [];
  bool _submitting = false;

  void _initDefaults(ProcurementState state) {
    if (_branchId == null && state.branches.isNotEmpty) {
      _branchId = state.activeBranchId ?? state.branches.first.id;
    }
    if (_supplierId == null && state.suppliers.isNotEmpty) {
      final cashVendor =
          state.suppliers.where((s) => s.isCashVendor).firstOrNull;
      _supplierId = (cashVendor ?? state.suppliers.first).id;
    }
    if (_items.isEmpty && state.materials.isNotEmpty) {
      final m = state.materials.first;
      _items.add(
        _CashCarryDraftItem(
          materialId: m.id,
          skuOrQr: m.code,
          qty: 10,
          unitPrice: m.unitCostPerM2 > 0 ? m.unitCostPerM2 : 12.50,
        ),
      );
    }
  }

  Future<void> _execute(ProcurementCubit cubit) async {
    if (_branchId == null || _supplierId == null || _items.isEmpty) {
      AppSnack.show(
        context,
        'Select branch, cash vendor, and at least one item.',
        AppSnackSeverity.warning,
      );
      return;
    }
    final auth = context.read<AuthBloc>().state;
    final operatorId =
        auth is AuthAuthenticated ? auth.user.id : 'supervisor';

    setState(() => _submitting = true);
    final receipt = await cubit.processCashAndCarry(
      CashAndCarryTenderReq(
        tenderRef: _tenderRefCtrl.text.trim(),
        branchId: _branchId!,
        supplierId: _supplierId!,
        operatorId: operatorId,
        taxRatePct: double.tryParse(_taxCtrl.text),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        items: _items
            .map(
              (i) => CashCarryItemInput(
                materialId: i.materialId,
                skuOrQr: i.skuOrQr,
                quantity: i.qty,
                unitCashPrice: i.unitPrice,
                rackLocation: i.rackLocation,
              ),
            )
            .toList(),
      ),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (receipt != null) {
      AppSnack.show(
        context,
        'Cash & Carry ${receipt.grnNumber} settled (\$${receipt.totalReceivedCost.toStringAsFixed(2)})',
        AppSnackSeverity.success,
      );
      context.go('/procurement');
    }
  }

  @override
  Widget build(BuildContext context) {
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
        _initDefaults(state);
        final subtotal =
            _items.fold<double>(0, (s, i) => s + (i.qty * i.unitPrice));
        final taxPct = double.tryParse(_taxCtrl.text) ?? 0;
        final grandTotal = subtotal * (1 + taxPct / 100);

        return Padding(
          padding: EdgeInsets.all(context.isPhone ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ProcurementSubnavBar(
                currentRoute: '/procurement/cash-and-carry',
              ),
              const SizedBox(height: 10),
              const ObsidianPageHeader(
                breadcrumb: 'PROCUREMENT / 1-STEP LOCAL MARKET PICKUP',
                title: 'Cash & Carry Express Terminal',
                rbacPills: [
                  ObsidianRbacPill(
                    label: 'POST /api/procurement/cash-and-carry',
                    color: AppPalette.statusWarning,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: state.isLoading && state.materials.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 6,
                            child: GlassPanel(
                              padding: const EdgeInsets.all(18),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 12,
                                      children: [
                                        SizedBox(
                                          width: 190,
                                          child: TextFormField(
                                            controller: _tenderRefCtrl,
                                            decoration: const InputDecoration(
                                              labelText: 'Cash Tender Ref',
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 240,
                                          child: DropdownButtonFormField<String>(
                                            initialValue: _branchId,
                                            dropdownColor:
                                                AppPalette.surfaceContainer,
                                            decoration: const InputDecoration(
                                              labelText: 'Receiving Branch',
                                            ),
                                            items: state.branches
                                                .map(
                                                  (b) => DropdownMenuItem(
                                                    value: b.id,
                                                    child: Text(
                                                        '${b.code} — ${b.name}'),
                                                  ),
                                                )
                                                .toList(),
                                            onChanged: (v) =>
                                                setState(() => _branchId = v),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 250,
                                          child: DropdownButtonFormField<String>(
                                            initialValue: _supplierId,
                                            dropdownColor:
                                                AppPalette.surfaceContainer,
                                            decoration: const InputDecoration(
                                              labelText: 'Cash Vendor / Market',
                                            ),
                                            items: state.suppliers
                                                .map(
                                                  (s) => DropdownMenuItem(
                                                    value: s.id,
                                                    child: Text(
                                                      '${s.name}${s.isCashVendor ? ' ★' : ''}',
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                            onChanged: (v) => setState(
                                                () => _supplierId = v),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TextFormField(
                                            controller: _notesCtrl,
                                            decoration: const InputDecoration(
                                              labelText:
                                                  'Counter Pickup Notes',
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        SizedBox(
                                          width: 110,
                                          child: TextFormField(
                                            controller: _taxCtrl,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(
                                              labelText: 'Tax %',
                                            ),
                                            onChanged: (_) => setState(() {}),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'PICKUP ITEMS (${_items.length})',
                                          style: type.mono11.copyWith(
                                            color: AppPalette.primaryContainer,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        NeonButton(
                                          label: 'Add Item',
                                          icon: Icons.add,
                                          variant: NeonButtonVariant.ghost,
                                          dense: true,
                                          onPressed: state.materials.isEmpty
                                              ? null
                                              : () {
                                                  final m =
                                                      state.materials.first;
                                                  setState(() {
                                                    _items.add(
                                                      _CashCarryDraftItem(
                                                        materialId: m.id,
                                                        skuOrQr: m.code,
                                                        qty: 1,
                                                        unitPrice: 10,
                                                      ),
                                                    );
                                                  });
                                                },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    for (int i = 0; i < _items.length; i++) ...[
                                      _buildItemRow(i, state.materials, type),
                                      const SizedBox(height: 8),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (!context.isPhone) ...[
                            const SizedBox(width: 14),
                            Expanded(
                              flex: 4,
                              child: _buildTelemetryPanel(
                                  context, cubit, grandTotal, type),
                            ),
                          ],
                        ],
                      ),
              ),
              if (context.isPhone) ...[
                const SizedBox(height: 10),
                NeonButton(
                  label:
                      'Execute Cash & Carry (\$${grandTotal.toStringAsFixed(2)})',
                  icon: Icons.flash_on,
                  variant: NeonButtonVariant.primary,
                  onPressed: _submitting ? null : () => _execute(cubit),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildItemRow(
    int idx,
    List<MaterialDto> materials,
    AppTypography type,
  ) {
    final item = _items[idx];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 220,
            child: DropdownButtonFormField<String>(
              initialValue: item.materialId,
              dropdownColor: AppPalette.surfaceContainer,
              decoration:
                  const InputDecoration(labelText: 'Material', isDense: true),
              items: materials
                  .map(
                    (m) => DropdownMenuItem(
                      value: m.id,
                      child: Text('${m.code} — ${m.name}'),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                final m = materials.firstWhere((e) => e.id == v);
                setState(() {
                  item.materialId = m.id;
                  item.skuOrQr = m.code;
                });
              },
            ),
          ),
          SizedBox(
            width: 80,
            child: TextFormField(
              initialValue: '${item.qty}',
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Qty', isDense: true),
              onChanged: (v) =>
                  setState(() => item.qty = int.tryParse(v) ?? 1),
            ),
          ),
          SizedBox(
            width: 105,
            child: TextFormField(
              initialValue: item.unitPrice.toStringAsFixed(2),
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Cash Price', isDense: true),
              onChanged: (v) =>
                  setState(() => item.unitPrice = double.tryParse(v) ?? 0),
            ),
          ),
          SizedBox(
            width: 105,
            child: TextFormField(
              initialValue: item.rackLocation,
              decoration:
                  const InputDecoration(labelText: 'Rack Bay', isDense: true),
              onChanged: (v) => item.rackLocation = v,
            ),
          ),
          if (_items.length > 1)
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: AppPalette.statusOccupied,
                size: 18,
              ),
              onPressed: () => setState(() => _items.removeAt(idx)),
            ),
        ],
      ),
    );
  }

  Widget _buildTelemetryPanel(
    BuildContext context,
    ProcurementCubit cubit,
    double grandTotal,
    AppTypography type,
  ) {
    const steps = [
      ('1. Purchase Order', 'procurement_mode = CASH_AND_CARRY • RECEIVED'),
      ('2. Goods Receipt (GRN)', 'is_cash_and_carry = TRUE'),
      ('3. Stock & Moving WAC', 'Upserts branch stock & recalculates WAC'),
      ('4. Immutable Ledger', 'Appends CASH_CARRY_RECEIPT'),
      ('5. Supplier Invoice', 'payment_method = CASH_AND_CARRY • PAID'),
    ];

    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const StatusBadge(
                label: '5-PART ACID TRANSACTION',
                tone: StatusTone.available,
              ),
              const Spacer(),
              Text(
                '\$${grandTotal.toStringAsFixed(2)}',
                style: type.mono16BoldTight.copyWith(
                  color: AppPalette.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.separated(
              itemCount: steps.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) => Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      steps[i].$1,
                      style: type.mono12.copyWith(
                        color: AppPalette.primaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      steps[i].$2,
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          NeonButton(
            label: _submitting
                ? 'Executing...'
                : 'Execute Atomic Tender (\$${grandTotal.toStringAsFixed(2)})',
            icon: Icons.flash_on,
            variant: NeonButtonVariant.primary,
            onPressed: _submitting ? null : () => _execute(cubit),
          ),
        ],
      ),
    );
  }
}
