import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
import 'package:go_router/go_router.dart';

/// Screen 5.3.1: Create Purchase Order (`/procurement/orders/new`).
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
  final _qtyCtrl = TextEditingController();
  final _costCtrl = TextEditingController(text: '95.00');

  bool _loading = true;
  bool _saving = false;
  List<BranchDto> _branches = const [];
  List<Map<String, dynamic>> _suppliers = const [];
  List<MaterialDto> _materials = const [];
  String? _branchId;
  String? _supplierId;
  String? _materialId;

  @override
  void initState() {
    super.initState();
    _qtyCtrl.text = '${widget.prefillQty ?? 20}';
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    try {
      final res = await Future.wait([
        widget.client.inventoryProcurement.listBranches(),
        widget.client.inventoryProcurement.listSuppliers(),
        widget.client.inventoryProcurement.listMaterials(),
      ]);
      if (!mounted) return;
      _branches = (res[0] as ApiEnvelope<List<BranchDto>>).data;
      _suppliers = (res[1] as ApiEnvelope<List<Map<String, dynamic>>>).data;
      _materials = (res[2] as ApiEnvelope<List<MaterialDto>>).data;
      setState(() {
        _branchId = widget.prefillBranchId ??
            (_branches.isNotEmpty ? _branches.first.id : null);
        _supplierId =
            _suppliers.isNotEmpty ? _suppliers.first['id']?.toString() : null;
        _materialId = widget.prefillMaterialId ??
            (_materials.isNotEmpty ? _materials.first.id : null);
        _loading = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => _loading = false);
      final (sev, msg, _) = ApiErrorMapper.map(err);
      AppSnack.show(context, msg, sev);
    }
  }

  Future<void> _submit() async {
    if (_branchId == null || _supplierId == null || _materialId == null) {
      AppSnack.show(
        context,
        'Select branch, supplier, and material.',
        AppSnackSeverity.warning,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final resp = await widget.client.inventoryProcurement.createPurchaseOrder(
        CreatePurchaseOrderReq(
          poNumber: _poCtrl.text.trim(),
          branchId: _branchId!,
          supplierId: _supplierId!,
          createdBy: 'supervisor',
          lines: [
            PoLineInput(
              materialId: _materialId!,
              skuOrQr: _materialId!,
              orderedQty: int.tryParse(_qtyCtrl.text) ?? 1,
              unitCost: double.tryParse(_costCtrl.text) ?? 0,
            ),
          ],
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
    return Padding(
      padding: EdgeInsets.all(context.isPhone ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => context.go('/procurement'),
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 4),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PROCUREMENT / NEW PURCHASE ORDER',
                    style: type.mono10.copyWith(
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                  Text(
                    'Create Purchase Order',
                    style: type.sans18.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: GlassPanel(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _poCtrl,
                            decoration:
                                const InputDecoration(labelText: 'PO Number'),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _branchId,
                            decoration:
                                const InputDecoration(labelText: 'Branch'),
                            items: _branches
                                .map(
                                  (b) => DropdownMenuItem(
                                    value: b.id,
                                    child: Text(b.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _branchId = v),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _supplierId,
                            decoration:
                                const InputDecoration(labelText: 'Supplier'),
                            items: _suppliers
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s['id']?.toString(),
                                    child: Text(
                                      s['name']?.toString() ?? 'Supplier',
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _supplierId = v),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _materialId,
                            decoration:
                                const InputDecoration(labelText: 'Material'),
                            items: _materials
                                .map(
                                  (m) => DropdownMenuItem(
                                    value: m.id,
                                    child: Text(m.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _materialId = v),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _qtyCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Ordered Qty',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _costCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Unit Cost',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Align(
                            alignment: Alignment.centerRight,
                            child: NeonButton(
                              label: _saving ? 'Submitting...' : 'Create PO',
                              icon: Icons.shopping_cart_checkout,
                              variant: NeonButtonVariant.primary,
                              onPressed: _saving ? null : _submit,
                            ),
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
}
