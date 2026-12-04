import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/procurement_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
import 'package:go_router/go_router.dart';

class _PoDraftLine {
  _PoDraftLine({
    required this.materialId,
    required this.skuOrQr,
    required this.qty,
    required this.unitCost,
    this.widthMm,
    this.heightMm,
    this.lengthMm,
  });

  String materialId;
  String skuOrQr;
  int qty;
  double unitCost;
  double? widthMm;
  double? heightMm;
  double? lengthMm;
}

/// Multi-Line Purchase Order Builder (`/procurement/orders/new`).
class PoCreatePage extends StatefulWidget {
  const PoCreatePage({
    super.key,
    required this.client,
    this.prefillBranchId,
    this.prefillMaterialId,
    this.prefillQty,
  });

  final GlassAluApiClient client;
  final String? prefillBranchId;
  final String? prefillMaterialId;
  final int? prefillQty;

  @override
  State<PoCreatePage> createState() => _PoCreatePageState();
}

class _PoCreatePageState extends State<PoCreatePage> {
  final _poCtrl = TextEditingController(
    text: 'PO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
  );
  final _notesCtrl = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _autoApprove = true;
  List<BranchDto> _branches = const [];
  List<SupplierDto> _suppliers = const [];
  List<MaterialDto> _materials = const [];
  String? _branchId;
  String? _supplierId;
  final List<_PoDraftLine> _lines = [];

  @override
  void initState() {
    super.initState();
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    try {
      final res = await Future.wait([
        widget.client.inventoryProcurement
            .listBranches(const PageFilterQuery(limit: 100)),
        widget.client.inventoryProcurement
            .listSuppliers(const PageFilterQuery(limit: 100)),
        widget.client.inventoryProcurement
            .listMaterials(page: const PageFilterQuery(limit: 100)),
      ]);
      if (!mounted) return;
      _branches = (res[0] as ApiEnvelope<List<BranchDto>>).data;
      _suppliers = (res[1] as ApiEnvelope<List<SupplierDto>>).data;
      _materials = (res[2] as ApiEnvelope<List<MaterialDto>>).data;

      final activeBranch =
          context.read<BranchContextCubit>().state.activeBranchId;
      _branchId = widget.prefillBranchId ??
          activeBranch ??
          (_branches.isNotEmpty ? _branches.first.id : null);
      _supplierId = _suppliers.isNotEmpty ? _suppliers.first.id : null;

      if (_materials.isNotEmpty) {
        final matId = widget.prefillMaterialId ?? _materials.first.id;
        final mat =
            _materials.where((m) => m.id == matId).firstOrNull ??
                _materials.first;
        _lines.add(
          _PoDraftLine(
            materialId: mat.id,
            skuOrQr: mat.code,
            qty: widget.prefillQty ?? 20,
            unitCost: mat.unitCostPerM2 > 0 ? mat.unitCostPerM2 : 112.0,
            widthMm: mat.stockUnitType == 'SHEET_2D' ? 3210 : null,
            heightMm: mat.stockUnitType == 'SHEET_2D' ? 2250 : null,
            lengthMm: mat.stockUnitType == 'PROFILE_1D' ? 6000 : null,
          ),
        );
      }

      setState(() => _loading = false);
    } catch (err) {
      if (!mounted) return;
      setState(() => _loading = false);
      final (sev, msg, _) = ApiErrorMapper.map(err);
      AppSnack.show(context, msg, sev);
    }
  }

  void _addLine() {
    if (_materials.isEmpty) return;
    final mat = _materials.first;
    setState(() {
      _lines.add(
        _PoDraftLine(
          materialId: mat.id,
          skuOrQr: mat.code,
          qty: 10,
          unitCost: mat.unitCostPerM2 > 0 ? mat.unitCostPerM2 : 50.0,
          widthMm: mat.stockUnitType == 'SHEET_2D' ? 3210 : null,
          heightMm: mat.stockUnitType == 'SHEET_2D' ? 2250 : null,
          lengthMm: mat.stockUnitType == 'PROFILE_1D' ? 6000 : null,
        ),
      );
    });
  }

  Future<void> _submit() async {
    if (_branchId == null || _supplierId == null || _lines.isEmpty) {
      AppSnack.show(
        context,
        'Select branch, supplier, and at least one line item.',
        AppSnackSeverity.warning,
      );
      return;
    }
    final auth = context.read<AuthBloc>().state;
    final createdBy = auth is AuthAuthenticated ? auth.user.id : 'supervisor';

    setState(() => _saving = true);
    try {
      final resp = await widget.client.inventoryProcurement.createPurchaseOrder(
        CreatePurchaseOrderReq(
          poNumber: _poCtrl.text.trim(),
          branchId: _branchId!,
          supplierId: _supplierId!,
          createdBy: createdBy,
          autoApprove: _autoApprove,
          notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          lines: _lines
              .map(
                (l) => PoLineInput(
                  materialId: l.materialId,
                  skuOrQr: l.skuOrQr,
                  widthMm: l.widthMm,
                  heightMm: l.heightMm,
                  lengthMm: l.lengthMm,
                  orderedQty: l.qty,
                  unitCost: l.unitCost,
                ),
              )
              .toList(),
        ),
      );
      if (!mounted) return;
      AppSnack.show(context, resp.message, AppSnackSeverity.success);
      context.go('/procurement');
    } catch (err) {
      if (!mounted) return;
      setState(() => _saving = false);
      final (sev, msg, _) = ApiErrorMapper.map(err);
      AppSnack.show(context, msg, sev);
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final totalAmount =
        _lines.fold<double>(0, (s, l) => s + (l.qty * l.unitCost));

    return Padding(
      padding: EdgeInsets.all(context.isPhone ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ProcurementSubnavBar(currentRoute: '/procurement/orders/new'),
          const SizedBox(height: 10),
          ObsidianPageHeader(
            breadcrumb: 'PROCUREMENT / MULTI-LINE PURCHASE ORDER BUILDER',
            title: 'New Purchase Order',
            rbacPills: const [
              ObsidianRbacPill(
                label: 'POST /api/procurement/purchase-orders',
                color: AppPalette.primaryContainer,
              ),
            ],
            actions: [
              NeonButton(
                label: 'Back to Hub',
                icon: Icons.arrow_back,
                variant: NeonButtonVariant.ghost,
                dense: true,
                onPressed: () => context.go('/procurement'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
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
                                width: 220,
                                child: TextFormField(
                                  controller: _poCtrl,
                                  decoration: InputDecoration(
                                    labelText: AppLocalizations.of(context).procPoNumber,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 260,
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _branchId,
                                  dropdownColor: AppPalette.surfaceContainer,
                                  decoration: InputDecoration(
                                    labelText: AppLocalizations.of(context).invDestinationBranch,
                                  ),
                                  items: _branches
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
                                  onChanged: (v) =>
                                      setState(() => _branchId = v),
                                ),
                              ),
                              SizedBox(
                                width: 280,
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _supplierId,
                                  dropdownColor: AppPalette.surfaceContainer,
                                  decoration: InputDecoration(
                                    labelText: AppLocalizations.of(context).procSupplier,
                                  ),
                                  items: _suppliers
                                      .map(
                                        (s) => DropdownMenuItem(
                                          value: s.id,
                                          child: Text(
                                            '${s.code} — ${s.name}',
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) =>
                                      setState(() => _supplierId = v),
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
                                    labelText: AppLocalizations.of(context).procDeliveryDockNotes,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              SizedBox(
                                width: 240,
                                child: SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(AppLocalizations.of(context).procAutoApprovePo),
                                  value: _autoApprove,
                                  onChanged: (v) =>
                                      setState(() => _autoApprove = v),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'PO LINE ITEMS (${_lines.length})',
                                style: type.mono12.copyWith(
                                  color: AppPalette.primaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              NeonButton(
                                label: AppLocalizations.of(context).procAddLine,
                                icon: Icons.add,
                                variant: NeonButtonVariant.ghost,
                                dense: true,
                                onPressed: _addLine,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          for (int i = 0; i < _lines.length; i++) ...[
                            _buildLineRow(i, type),
                            const SizedBox(height: 8),
                          ],
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'TOTAL ORDER VALUE: \$${totalAmount.toStringAsFixed(2)}',
                                style: type.mono16BoldTight.copyWith(
                                  color: AppPalette.primary,
                                ),
                              ),
                              NeonButton(
                                label: _saving
                                    ? 'Submitting...'
                                    : 'Issue Purchase Order',
                                icon: Icons.check_circle_outline,
                                variant: NeonButtonVariant.primary,
                                onPressed: _saving ? null : _submit,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineRow(int idx, AppTypography type) {
    final line = _lines[idx];
    return Container(
      padding: const EdgeInsets.all(12),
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
            width: 260,
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: line.materialId,
              dropdownColor: AppPalette.surfaceContainer,
              decoration: const InputDecoration(
                labelText: 'Material',
                isDense: true,
              ),
              items: _materials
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
                final mat = _materials.firstWhere((m) => m.id == v);
                setState(() {
                  line.materialId = mat.id;
                  line.skuOrQr = mat.code;
                });
              },
            ),
          ),
          SizedBox(
            width: 140,
            child: TextFormField(
              initialValue: line.skuOrQr,
              decoration: const InputDecoration(
                labelText: 'SKU / Batch',
                isDense: true,
              ),
              onChanged: (v) => line.skuOrQr = v,
            ),
          ),
          SizedBox(
            width: 90,
            child: TextFormField(
              initialValue: '${line.qty}',
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Qty',
                isDense: true,
              ),
              onChanged: (v) =>
                  setState(() => line.qty = int.tryParse(v) ?? 1),
            ),
          ),
          SizedBox(
            width: 110,
            child: TextFormField(
              initialValue: line.unitCost.toStringAsFixed(2),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Unit Cost (\$)',
                isDense: true,
              ),
              onChanged: (v) =>
                  setState(() => line.unitCost = double.tryParse(v) ?? 0),
            ),
          ),
          Text(
            '\$${(line.qty * line.unitCost).toStringAsFixed(2)}',
            style: type.mono12.copyWith(
              color: AppPalette.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (_lines.length > 1)
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: AppPalette.statusOccupied,
                size: 18,
              ),
              onPressed: () => setState(() => _lines.removeAt(idx)),
            ),
        ],
      ),
    );
  }
}
