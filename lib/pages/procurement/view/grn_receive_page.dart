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

/// Screen 5.3.2: Receiving Dock GRN (`/procurement/grn/receive?po_id=...`).
class GrnReceivePage extends StatefulWidget {
  const GrnReceivePage({
    super.key,
    required this.client,
    this.poId,
  });

  final GlassAluApiClient client;
  final String? poId;

  @override
  State<GrnReceivePage> createState() => _GrnReceivePageState();
}

class _GrnReceivePageState extends State<GrnReceivePage> {
  final _grnCtrl = TextEditingController(
    text: 'GRN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
  );
  final _acceptedCtrl = TextEditingController(text: '10');
  final _rejectedCtrl = TextEditingController(text: '0');
  final _rackCtrl = TextEditingController(text: 'A-01');
  final _invoiceCtrl = TextEditingController(
    text: 'SINV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
  );

  bool _autoInvoice = true;
  bool _loading = true;
  bool _submitting = false;
  Map<String, dynamic>? _po;
  String? _selectedLineId;

  @override
  void initState() {
    super.initState();
    _loadPo();
  }

  Future<void> _loadPo() async {
    if (widget.poId == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final resp = await widget.client.inventoryProcurement
          .getPurchaseOrderById(widget.poId!);
      if (!mounted) return;
      final po = resp.data;
      final lines = (po['lines'] as List?) ?? const [];
      setState(() {
        _po = po;
        if (lines.isNotEmpty) {
          final first = lines.first as Map<String, dynamic>;
          _selectedLineId = first['id']?.toString();
          _acceptedCtrl.text = '${first['ordered_qty'] ?? 10}';
        }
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
    if (widget.poId == null || _selectedLineId == null) {
      AppSnack.show(
        context,
        'Missing PO or PO line item.',
        AppSnackSeverity.warning,
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final resp = await widget.client.inventoryProcurement.receiveGoodsGrn({
        'grn_number': _grnCtrl.text.trim(),
        'po_id': widget.poId,
        'operator_id': 'supervisor',
        'auto_generate_invoice': _autoInvoice,
        if (_autoInvoice) 'supplier_invoice_number': _invoiceCtrl.text.trim(),
        'lines': [
          {
            'po_line_id': _selectedLineId,
            'accepted_qty': int.tryParse(_acceptedCtrl.text) ?? 0,
            'rejected_qty': int.tryParse(_rejectedCtrl.text) ?? 0,
            'rack_location': _rackCtrl.text.trim(),
          },
        ],
      });
      if (!mounted) return;
      AppSnack.show(context, resp.message, AppSnackSeverity.success);
      context.go('/procurement');
    } catch (err) {
      if (!mounted) return;
      setState(() => _submitting = false);
      final (sev, msg, _) = ApiErrorMapper.map(err);
      AppSnack.show(context, msg, sev);
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final lines = (_po?['lines'] as List?) ?? const [];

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
                    'RECEIVING DOCK / GRN & WAC RECALCULATION',
                    style: type.mono10.copyWith(
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                  Text(
                    'Receive Goods (${_po?['po_number'] ?? widget.poId ?? 'GRN'})',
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
                            controller: _grnCtrl,
                            decoration:
                                const InputDecoration(labelText: 'GRN Number'),
                          ),
                          const SizedBox(height: 12),
                          if (lines.isNotEmpty)
                            DropdownButtonFormField<String>(
                              value: _selectedLineId,
                              decoration:
                                  const InputDecoration(labelText: 'PO Line'),
                              items: lines.map((l) {
                                final m = l as Map<String, dynamic>;
                                return DropdownMenuItem(
                                  value: m['id']?.toString(),
                                  child: Text(
                                    '${m['material_name'] ?? m['material_id']} (Ord: ${m['ordered_qty']})',
                                  ),
                                );
                              }).toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedLineId = v),
                            ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _acceptedCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Accepted Qty',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _rejectedCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Rejected Qty',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _rackCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Rack Location',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SwitchListTile(
                            value: _autoInvoice,
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Auto-Generate Supplier Invoice (AP)',
                            ),
                            onChanged: (v) => setState(() => _autoInvoice = v),
                          ),
                          if (_autoInvoice) ...[
                            const SizedBox(height: 8),
                            TextField(
                              controller: _invoiceCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Supplier Invoice Number',
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          Align(
                            alignment: Alignment.centerRight,
                            child: NeonButton(
                              label: _submitting
                                  ? 'Posting GRN...'
                                  : 'Post GRN & Update WAC',
                              icon: Icons.inventory_outlined,
                              variant: NeonButtonVariant.primary,
                              onPressed: _submitting ? null : _submit,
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
