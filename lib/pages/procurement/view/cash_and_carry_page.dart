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
  int _tab = 0;
  int _formResetCount = 0;
  final _tenderRefCtrl = TextEditingController(
    text: 'CC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
  );
  final _taxCtrl = TextEditingController(text: '0.0');
  final _notesCtrl = TextEditingController();
  String? _branchId;
  String? _supplierId;
  String _paymentInstrument = 'PETTY_CASH';
  final List<_CashCarryDraftItem> _items = [];
  bool _submitting = false;

  void _resetForm(ProcurementState state) {
    setState(() {
      _formResetCount++;
      _tenderRefCtrl.text =
          'CC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      _taxCtrl.text = '0.0';
      _notesCtrl.clear();
      _items.clear();
      if (state.materials.isNotEmpty) {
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
    });
  }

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

  Future<void> _execute(ProcurementCubit cubit, ProcurementState state) async {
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
        'Cash & Carry ${receipt.grnNumber} settled (\$${receipt.totalReceivedCost.toStringAsFixed(2)}) — Ready for next tender.',
        AppSnackSeverity.success,
      );
      _resetForm(state);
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
              ObsidianPageHeader(
                breadcrumb: 'PROCUREMENT / 1-STEP LOCAL MARKET PICKUP',
                title: AppLocalizations.of(context).procCashCarryTitle,
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'POST /api/procurement/cash-and-carry',
                    color: AppPalette.statusWarning,
                  ),
                ],
                tabs: [
                  ObsidianTabItem(
                    label: AppLocalizations.of(context).procNewCashCarry,
                    icon: Icons.bolt,
                  ),
                  ObsidianTabItem(
                    label: AppLocalizations.of(context).procSubmittedReceipts,
                    count: state.grns.where((g) => g.isCashAndCarry).length,
                    icon: Icons.receipt_long_outlined,
                  ),
                ],
                selectedTabIndex: _tab,
                onTabChanged: (v) => setState(() => _tab = v),
                actions: [
                  NeonButton(
                    label: AppLocalizations.of(context).procNewTenderReset,
                    icon: Icons.refresh,
                    variant: NeonButtonVariant.ghost,
                    dense: true,
                    onPressed: () => _resetForm(state),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: state.isLoading && state.materials.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : _tab == 1
                        ? _buildHistoryList(state, type)
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final wide = constraints.maxWidth >= 900;
                              final formPanel = _buildFormPanel(
                                context,
                                state,
                                type,
                              );
                              final telemetryPanel = _buildTelemetryPanel(
                                context,
                                cubit,
                                state,
                                subtotal,
                                taxPct,
                                grandTotal,
                                type,
                                scrollable: !wide,
                              );

                          if (wide) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(flex: 62, child: formPanel),
                                const SizedBox(width: 16),
                                Expanded(flex: 38, child: telemetryPanel),
                              ],
                            );
                          }

                          return SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                formPanel,
                                const SizedBox(height: 14),
                                telemetryPanel,
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFormPanel(
    BuildContext context,
    ProcurementState state,
    AppTypography type,
  ) {
    return GlassPanel(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth;
                final colW = w >= 680
                    ? (w - 24) / 3
                    : w >= 420
                        ? (w - 12) / 2
                        : w;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: colW,
                      child: TextFormField(
                        controller: _tenderRefCtrl,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).procCashTenderRef,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: colW,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _branchId,
                        dropdownColor: AppPalette.surfaceContainer,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).procReceivingBranch,
                        ),
                        items: state.branches
                            .map(
                              (b) => DropdownMenuItem(
                                value: b.id,
                                child: Text(
                                  '${b.code} — ${b.name}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _branchId = v),
                      ),
                    ),
                    SizedBox(
                      width: colW,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _supplierId,
                        dropdownColor: AppPalette.surfaceContainer,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).procCashVendorMarket,
                        ),
                        items: state.suppliers
                            .map(
                              (s) => DropdownMenuItem(
                                value: s.id,
                                child: Text(
                                  '${s.name}${s.isCashVendor ? ' ★' : ''}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _supplierId = v),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, box) {
                final narrow = box.maxWidth < 460;
                if (narrow) {
                  return Column(
                    children: [
                      TextFormField(
                        controller: _notesCtrl,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).procCounterPickupNotes,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _taxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).procTaxPct,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _notesCtrl,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).procCounterPickupNotes,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 110,
                      child: TextFormField(
                        controller: _taxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).procTaxPct,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Text(
              'PAYMENT DISBURSEMENT INSTRUMENT',
              style: type.mono11.copyWith(
                color: AppPalette.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth;
                final instW = w >= 520 ? (w - 20) / 3 : w;
                const instruments = [
                  ('PETTY_CASH', 'Petty Cash Vault', Icons.payments_outlined),
                  ('CORP_CARD', 'Corporate Card', Icons.credit_card),
                  ('WIRE', 'Instant Wire', Icons.account_balance),
                ];
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: instruments.map((inst) {
                    final selected = _paymentInstrument == inst.$1;
                    return SizedBox(
                      width: instW,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () =>
                            setState(() => _paymentInstrument = inst.$1),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppPalette.a(
                                    AppPalette.primaryContainer,
                                    0.15,
                                  )
                                : AppPalette.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: selected
                                  ? AppPalette.a(
                                      AppPalette.primaryContainer,
                                      0.7,
                                    )
                                  : AppPalette.glassStroke,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                inst.$3,
                                size: 18,
                                color: selected
                                    ? AppPalette.primaryContainer
                                    : AppPalette.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  inst.$2,
                                  style: type.mono11.copyWith(
                                    color: selected
                                        ? AppPalette.primary
                                        : AppPalette.onSurfaceVariant,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PICKUP ITEMS (${_items.length})',
                  style: type.mono11.copyWith(
                    color: AppPalette.primaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                NeonButton(
                  label: AppLocalizations.of(context).procAddItem,
                  icon: Icons.add,
                  variant: NeonButtonVariant.ghost,
                  dense: true,
                  onPressed: state.materials.isEmpty
                      ? null
                      : () {
                          final m = state.materials.first;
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
            const SizedBox(height: 10),
            for (int i = 0; i < _items.length; i++) ...[
              _buildItemRow(i, state.materials, type),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(
    int idx,
    List<MaterialDto> materials,
    AppTypography type,
  ) {
    final item = _items[idx];
    return Container(
      key: ValueKey('cc-item-$idx-$_formResetCount'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 560;
          final materialDropdown = DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: item.materialId,
            dropdownColor: AppPalette.surfaceContainer,
            decoration: const InputDecoration(
              labelText: 'Material',
              isDense: true,
            ),
            items: materials
                .map(
                  (m) => DropdownMenuItem(
                    value: m.id,
                    child: Text(
                      '${m.code} — ${m.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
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
          );

          final qtyField = TextFormField(
            initialValue: '${item.qty}',
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Qty',
              isDense: true,
            ),
            onChanged: (v) =>
                setState(() => item.qty = int.tryParse(v) ?? 1),
          );

          final priceField = TextFormField(
            initialValue: item.unitPrice.toStringAsFixed(2),
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Cash Price',
              isDense: true,
            ),
            onChanged: (v) =>
                setState(() => item.unitPrice = double.tryParse(v) ?? 0),
          );

          final rackField = TextFormField(
            initialValue: item.rackLocation,
            decoration: const InputDecoration(
              labelText: 'Rack Bay',
              isDense: true,
            ),
            onChanged: (v) => item.rackLocation = v,
          );

          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 4, child: materialDropdown),
                const SizedBox(width: 10),
                SizedBox(width: 72, child: qtyField),
                const SizedBox(width: 10),
                SizedBox(width: 96, child: priceField),
                const SizedBox(width: 10),
                SizedBox(width: 92, child: rackField),
                if (_items.length > 1) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppPalette.statusOccupied,
                      size: 18,
                    ),
                    onPressed: () => setState(() => _items.removeAt(idx)),
                  ),
                ],
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: materialDropdown),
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
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: qtyField),
                  const SizedBox(width: 8),
                  Expanded(child: priceField),
                  const SizedBox(width: 8),
                  Expanded(child: rackField),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistoryList(ProcurementState state, AppTypography type) {
    final ccGrns = state.grns.where((g) => g.isCashAndCarry).toList();
    if (ccGrns.isEmpty) {
      return Center(
        child: Text(
          'No Cash & Carry receipts recorded yet.',
          style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      );
    }
    return ListView.separated(
      itemCount: ccGrns.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, idx) {
        final g = ccGrns[idx];
        return GlassPanel(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const StatusBadge(
                label: 'CASH & CARRY',
                tone: StatusTone.warning,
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
                      'Operator: ${g.receivedBy} • ${g.receivedAt}',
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

  Widget _buildTelemetryPanel(
    BuildContext context,
    ProcurementCubit cubit,
    ProcurementState state,
    double subtotal,
    double taxPct,
    double grandTotal,
    AppTypography type, {
    bool scrollable = false,
  }) {
    const steps = [
      ('1. Purchase Order', 'procurement_mode = CASH_AND_CARRY • RECEIVED'),
      ('2. Goods Receipt (GRN)', 'is_cash_and_carry = TRUE'),
      ('3. Stock & Moving WAC', 'Upserts branch stock & recalculates WAC'),
      ('4. Immutable Ledger', 'Appends CASH_CARRY_RECEIPT'),
      ('5. Supplier Invoice', 'payment_method = CASH_AND_CARRY • PAID'),
    ];

    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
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
                fontSize: 22,
                color: AppPalette.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (int i = 0; i < steps.length; i++) ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppPalette.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppPalette.glassStroke),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppPalette.a(AppPalette.primaryContainer, 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppPalette.a(AppPalette.primaryContainer, 0.5),
                    ),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: type.mono10Bold.copyWith(
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[i].$1,
                        style: type.mono12Bold.copyWith(
                          color: AppPalette.onSurface,
                        ),
                      ),
                      Text(
                        steps[i].$2,
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppPalette.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SUBTOTAL',
                    style: type.mono10.copyWith(color: AppPalette.outline),
                  ),
                  Text(
                    '\$${subtotal.toStringAsFixed(2)}',
                    style: type.mono12.copyWith(color: AppPalette.onSurface),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'TAX (${taxPct.toStringAsFixed(1)}%)',
                    style: type.mono10.copyWith(color: AppPalette.outline),
                  ),
                  Text(
                    '\$${(grandTotal - subtotal).toStringAsFixed(2)}',
                    style: type.mono12.copyWith(color: AppPalette.onSurface),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        NeonButton(
          label: _submitting
              ? 'Executing...'
              : 'Execute Atomic Tender (\$${grandTotal.toStringAsFixed(2)})',
          icon: Icons.bolt,
          variant: NeonButtonVariant.primary,
          expanded: true,
          onPressed: _submitting ? null : () => _execute(cubit, state),
        ),
      ],
    );

    return GlassPanel(
      padding: const EdgeInsets.all(20),
      child: scrollable ? list : SingleChildScrollView(child: list),
    );
  }
}
