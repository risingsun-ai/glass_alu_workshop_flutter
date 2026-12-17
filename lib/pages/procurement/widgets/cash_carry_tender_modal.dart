import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/procurement_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';

class _CashCarryDraftItem {
  _CashCarryDraftItem({
    required this.catalogItemId,
    required this.uom,
    required this.qty,
    required this.unitPrice,
  });

  String catalogItemId;
  String uom;
  int qty;
  double unitPrice;
  String rackLocation = 'BAY-C1';
}

/// 1-step Cash & Carry Tender Modal (`POST /api/procurement/cash-and-carry`).
class CashCarryTenderModal extends StatefulWidget {
  const CashCarryTenderModal({super.key});

  @override
  State<CashCarryTenderModal> createState() => _CashCarryTenderModalState();
}

class _CashCarryTenderModalState extends State<CashCarryTenderModal> {
  late final TextEditingController _tenderRefCtrl;
  final _taxCtrl = TextEditingController(text: '0.0');
  final _notesCtrl = TextEditingController();
  String? _branchId;
  String? _supplierId;
  String _paymentInstrument = 'PETTY_CASH';
  final List<_CashCarryDraftItem> _items = [];
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final ts = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    _tenderRefCtrl = TextEditingController(text: 'CC-$ts');
  }

  @override
  void dispose() {
    _tenderRefCtrl.dispose();
    _taxCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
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
    if (_items.isEmpty && state.catalogItems.isNotEmpty) {
      final c = state.catalogItems.first;
      _items.add(
        _CashCarryDraftItem(
          catalogItemId: c.id,
          uom: c.purchaseUom,
          qty: 10,
          unitPrice: c.standardCost > 0 ? c.standardCost : 12.50,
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
    setState(() => _submitting = true);
    final noteText = _notesCtrl.text.trim();
    final combinedNotes = noteText.isEmpty
        ? 'Instrument: $_paymentInstrument'
        : '[$_paymentInstrument] $noteText';
    final receipt = await cubit.processCashAndCarry(
      CashAndCarryTenderReq(
        tenderRef: _tenderRefCtrl.text.trim(),
        branchId: _branchId!,
        supplierId: _supplierId!,
        taxRatePct: double.tryParse(_taxCtrl.text),
        notes: combinedNotes,
        items: _items
            .map(
              (i) => CashCarryItemInput(
                catalogItemId: i.catalogItemId,
                uom: i.uom.trim().isEmpty ? null : i.uom.trim(),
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
        _initDefaults(state);
        final subtotal =
            _items.fold<double>(0, (s, i) => s + (i.qty * i.unitPrice));
        final taxPct = double.tryParse(_taxCtrl.text) ?? 0;
        final grandTotal = subtotal * (1 + taxPct / 100);

        return ObsidianModal(
          title: l10n.procNewCashCarry,
          subtitle: '1-step atomic PO + GRN + Stock WAC + PAID Invoice',
          icon: Icons.bolt,
          endpointTag: 'POST /api/procurement/cash-and-carry',
          roleTag: 'SUPERVISOR+',
          primaryLabel: _submitting
              ? 'Executing...'
              : 'Execute Atomic Tender (\$${grandTotal.toStringAsFixed(2)})',
          onPrimary: _submitting ? null : () => _execute(cubit),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 210,
                    child: TextFormField(
                      controller: _tenderRefCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.procCashTenderRef,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: state.branches.any((b) => b.id == _branchId)
                          ? _branchId
                          : null,
                      dropdownColor: AppPalette.surfaceContainer,
                      decoration: InputDecoration(
                        labelText: l10n.procReceivingBranch,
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
                    width: 220,
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue:
                          state.suppliers.any((s) => s.id == _supplierId)
                              ? _supplierId
                              : null,
                      dropdownColor: AppPalette.surfaceContainer,
                      decoration: InputDecoration(
                        labelText: l10n.procCashVendorMarket,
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
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _notesCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.procCounterPickupNotes,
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
                        labelText: l10n.procTaxPct,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'PAYMENT DISBURSEMENT INSTRUMENT',
                style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final inst in const [
                    ('PETTY_CASH', 'Petty Cash Vault', Icons.payments_outlined),
                    ('CORP_CARD', 'Corporate Card', Icons.credit_card),
                    ('WIRE', 'Instant Wire', Icons.account_balance),
                  ])
                    ChoiceChip(
                      avatar: Icon(inst.$3, size: 15),
                      label: Text(inst.$2, style: type.mono10),
                      selected: _paymentInstrument == inst.$1,
                      onSelected: (_) =>
                          setState(() => _paymentInstrument = inst.$1),
                    ),
                ],
              ),
              const SizedBox(height: 14),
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
                    label: l10n.procAddItem,
                    icon: Icons.add,
                    variant: NeonButtonVariant.ghost,
                    dense: true,
                    onPressed: state.catalogItems.isEmpty
                        ? null
                        : () {
                            final c = state.catalogItems.first;
                            setState(() {
                              _items.add(
                                _CashCarryDraftItem(
                                  catalogItemId: c.id,
                                  uom: c.purchaseUom,
                                  qty: 1,
                                  unitPrice: c.standardCost > 0
                                      ? c.standardCost
                                      : 10.0,
                                ),
                              );
                            });
                          },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < _items.length; i++) ...[
                _buildItemRow(i, state.catalogItems),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SUBTOTAL: \$${subtotal.toStringAsFixed(2)} • TAX: \$${(grandTotal - subtotal).toStringAsFixed(2)}',
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'TOTAL: \$${grandTotal.toStringAsFixed(2)}',
                      style: type.mono12Bold.copyWith(
                        color: AppPalette.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildItemRow(int idx, List<CatalogItemDto> catalogItems) {
    final item = _items[idx];
    return Container(
      key: ValueKey('cc-modal-item-$idx-${item.catalogItemId}'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue:
                      catalogItems.any((c) => c.id == item.catalogItemId)
                          ? item.catalogItemId
                          : null,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(
                    labelText: 'Catalog Item',
                    isDense: true,
                  ),
                  items: catalogItems
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            '${c.sku} — ${c.name}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    final c = catalogItems.firstWhere((e) => e.id == v);
                    setState(() {
                      item.catalogItemId = c.id;
                      item.uom = c.purchaseUom;
                      if (c.standardCost > 0) item.unitPrice = c.standardCost;
                    });
                  },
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
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: '${item.qty}',
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Qty',
                    isDense: true,
                  ),
                  onChanged: (v) =>
                      setState(() => item.qty = int.tryParse(v) ?? 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: item.unitPrice.toStringAsFixed(2),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Cash Price',
                    isDense: true,
                  ),
                  onChanged: (v) =>
                      setState(() => item.unitPrice = double.tryParse(v) ?? 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: item.rackLocation,
                  decoration: const InputDecoration(
                    labelText: 'Rack Bay',
                    isDense: true,
                  ),
                  onChanged: (v) => item.rackLocation = v,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
