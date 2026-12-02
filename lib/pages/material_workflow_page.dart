import 'package:flutter/material.dart';
import '../models/workshop_models.dart';
import '../services/workshop_api_service.dart';

class MaterialWorkflowPage extends StatefulWidget {
  final WorkshopApiService api;
  final List<MaterialModel> materials;
  final List<StockItemModel> stockItems;
  final Future<void> Function() onCatalogMutated;

  const MaterialWorkflowPage({
    super.key,
    required this.api,
    required this.materials,
    required this.stockItems,
    required this.onCatalogMutated,
  });

  @override
  State<MaterialWorkflowPage> createState() => _MaterialWorkflowPageState();
}

class _MaterialWorkflowPageState extends State<MaterialWorkflowPage> {
  String? _selectedMaterialId;

  @override
  void initState() {
    super.initState();
    if (widget.materials.isNotEmpty) {
      _selectedMaterialId = widget.materials.first.id;
    }
  }

  @override
  void didUpdateWidget(covariant MaterialWorkflowPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedMaterialId == null && widget.materials.isNotEmpty) {
      _selectedMaterialId = widget.materials.first.id;
    }
  }

  MaterialModel? get _selectedMaterial {
    for (final m in widget.materials) {
      if (m.id == _selectedMaterialId) return m;
    }
    return widget.materials.isNotEmpty ? widget.materials.first : null;
  }

  Future<void> _openMaterialForm({MaterialModel? existing}) async {
    final codeCtrl = TextEditingController(text: existing?.code ?? 'GL-10MM-CLR');
    final nameCtrl =
        TextEditingController(text: existing?.name ?? '10mm Clear Tempered Glass');
    String category = existing?.category ?? 'FLOAT_GLASS';
    final thickCtrl = TextEditingController(
      text: (existing?.thicknessMm ?? 10.0).toString(),
    );
    final kerfCtrl = TextEditingController(
      text: (existing?.defaultKerfMm ?? 0.0).toString(),
    );
    final bMinCtrl = TextEditingController(
      text: (existing?.defaultBMinMm ?? 18.0).toString(),
    );
    final costCtrl = TextEditingController(
      text: (existing?.unitCostPerM2 ?? 24.0).toString(),
    );
    bool isDirectional = existing?.isDirectional ?? false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(existing == null ? 'Create New Material' : 'Edit ${existing.code}'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: codeCtrl,
                          decoration: const InputDecoration(labelText: 'Material Code'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          value: category,
                          decoration: const InputDecoration(labelText: 'Category'),
                          items: const [
                            DropdownMenuItem(
                              value: 'FLOAT_GLASS',
                              child: Text('FLOAT_GLASS'),
                            ),
                            DropdownMenuItem(
                              value: 'LAMINATED_GLASS',
                              child: Text('LAMINATED_GLASS'),
                            ),
                            DropdownMenuItem(value: 'ACP', child: Text('ACP')),
                            DropdownMenuItem(
                              value: 'ALUMINUM_SHEET',
                              child: Text('ALUMINUM_SHEET'),
                            ),
                          ],
                          onChanged: (v) => setDlg(() => category = v ?? category),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Material Name'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: thickCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Thickness (mm)'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: costCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Cost / m² (\$)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: kerfCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Default Kerf (mm)'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: bMinCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Breakout b_min (mm)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Directional Grain / Coating Lock',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Prevents 90° part rotation (e.g., Low-E glass, brushed ACP)',
                      style: TextStyle(fontSize: 11),
                    ),
                    value: isDirectional,
                    onChanged: (v) => setDlg(() => isDirectional = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save Material'),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;
    final model = MaterialModel(
      id: existing?.id ?? '',
      code: codeCtrl.text.trim(),
      name: nameCtrl.text.trim(),
      category: category,
      thicknessMm: double.tryParse(thickCtrl.text) ?? 6.0,
      defaultKerfMm: double.tryParse(kerfCtrl.text) ?? 0.0,
      defaultBMinMm: double.tryParse(bMinCtrl.text) ?? 15.0,
      isDirectional: isDirectional,
      unitCostPerM2: double.tryParse(costCtrl.text) ?? 20.0,
    );

    try {
      if (existing == null) {
        final created = await widget.api.createMaterial(model);
        _selectedMaterialId = created.id;
      } else {
        await widget.api.updateMaterial(existing.id, model);
      }
      await widget.onCatalogMutated();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()),
          //  backgroundColor: WorkshopTheme.accentRose
           ),
        );
      }
    }
  }

  Future<void> _openStockForm({StockItemModel? existing}) async {
    final mat = _selectedMaterial;
    if (mat == null) return;

    final skuCtrl = TextEditingController(
      text: existing?.skuOrQr ?? '${mat.code}-3210x2250',
    );
    final wCtrl = TextEditingController(text: (existing?.widthMm ?? 3210).toString());
    final hCtrl = TextEditingController(text: (existing?.heightMm ?? 2250).toString());
    final trimCtrl = TextEditingController(text: existing == null ? '15' : '0');
    final costCtrl =
        TextEditingController(text: (existing?.costPerSheet ?? 115.0).toString());
    final qtyCtrl =
        TextEditingController(text: (existing?.quantityOnHand ?? 10).toString());
    final rackCtrl = TextEditingController(text: existing?.rackLocation ?? 'BAY-A1');
    bool isRemnant = existing?.isRemnant ?? false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(
            existing == null
                ? 'Add Stock Sheet to ${mat.code}'
                : 'Edit Stock ${existing.skuOrQr}',
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: skuCtrl,
                  decoration: const InputDecoration(labelText: 'SKU / Remnant QR'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: wCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Width (mm)'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: hCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Height (mm)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: trimCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Edge Trim (mm)'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: costCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Cost / Sheet (\$)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Quantity On Hand'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: rackCtrl,
                        decoration: const InputDecoration(labelText: 'Rack / Bay'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: isRemnant,
                  onChanged: (v) => setDlg(() => isRemnant = v ?? false),
                  title: const Text(
                    'Mark as Reusable Offcut / Remnant (Qty max 1)',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save Stock Item'),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;
    final trim = double.tryParse(trimCtrl.text) ?? 0.0;
    final payload = {
      'material_id': mat.id,
      'sku_or_qr': skuCtrl.text.trim(),
      'is_remnant': isRemnant,
      'width_mm': double.tryParse(wCtrl.text) ?? 2440,
      'height_mm': double.tryParse(hCtrl.text) ?? 1830,
      'trim_left_mm': isRemnant ? 0.0 : trim,
      'trim_right_mm': isRemnant ? 0.0 : trim,
      'trim_top_mm': isRemnant ? 0.0 : trim,
      'trim_bottom_mm': isRemnant ? 0.0 : trim,
      'cost_per_sheet': double.tryParse(costCtrl.text) ?? 80.0,
      'quantity_on_hand': isRemnant ? 1 : (int.tryParse(qtyCtrl.text) ?? 1),
      'rack_location': rackCtrl.text.trim(),
      'status': 'AVAILABLE',
    };

    try {
      if (existing == null) {
        await widget.api.createStockItem(payload);
      } else {
        await widget.api.updateStockItem(existing.id, payload);
      }
      await widget.onCatalogMutated();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), 
          // backgroundColor: WorkshopTheme.accentRose
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeMat = _selectedMaterial;
    final matStock = activeMat == null
        ? <StockItemModel>[]
        : widget.stockItems.where((s) => s.materialId == activeMat.id).toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 980;
          final materialsPane = _buildMaterialsCatalogCard();
          final stockPane = _buildMaterialStockCard(activeMat, matStock);

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 400, child: materialsPane),
                const SizedBox(width: 20),
                Expanded(child: stockPane),
              ],
            );
          }
          return ListView(
            children: [
              SizedBox(height: 360, child: materialsPane),
              const SizedBox(height: 16),
              SizedBox(height: 460, child: stockPane),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMaterialsCatalogCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Materials Catalog',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    // backgroundColor: WorkshopTheme.slateDark,
                  ),
                  onPressed: () => _openMaterialForm(),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('New Material'),
                ),
              ],
            ),
            const Divider(height: 24),
            Expanded(
              child: ListView.separated(
                itemCount: widget.materials.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final m = widget.materials[idx];
                  final selected = m.id == _selectedMaterial?.id;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _selectedMaterialId = m.id),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        // color: selected
                        //     ? WorkshopTheme.accentCyan.withValues(alpha: 0.08)
                        //     : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          // color: selected
                          //     ? WorkshopTheme.accentCyan
                          //     : WorkshopTheme.borderSubtle,
                          width: selected ? 1.6 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  m.code,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 17),
                                onPressed: () => _openMaterialForm(existing: m),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 17,
                                  // color: WorkshopTheme.accentRose,
                                ),
                                onPressed: () async {
                                  try {
                                    await widget.api.deleteMaterial(m.id);
                                    await widget.onCatalogMutated();
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(e.toString())),
                                      );
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                          Text(
                            m.name,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${m.category} • ${m.thicknessMm}mm • Kerf ${m.defaultKerfMm}mm • b_min ${m.defaultBMinMm}mm • \$${m.unitCostPerM2}/m²',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialStockCard(
    MaterialModel? activeMat,
    List<StockItemModel> matStock,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activeMat == null
                          ? 'Select a Material'
                          : 'Stock Sheets & Offcuts — ${activeMat.code}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (activeMat != null)
                      const Text(
                        'Manage dynamic sheet dimensions, trim allowances, and warehouse quantities',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                  ],
                ),
                if (activeMat != null)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      // backgroundColor: WorkshopTheme.accentCyan,
                    ),
                    onPressed: () => _openStockForm(),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Sheet / Offcut'),
                  ),
              ],
            ),
            const Divider(height: 24),
            Expanded(
              child: matStock.isEmpty
                  ? const Center(
                      child: Text(
                        'No stock sheets or remnants defined for this material yet.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('SKU / QR')),
                          DataColumn(label: Text('Type')),
                          DataColumn(label: Text('Dimensions (mm)')),
                          DataColumn(label: Text('Qty On Hand')),
                          DataColumn(label: Text('Cost')),
                          DataColumn(label: Text('Rack')),
                          DataColumn(label: Text('Actions')),
                        ],
                        rows: matStock.map((s) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  s.skuOrQr,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              // DataCell(
                              //   StatusPill(
                              //     label: s.isRemnant ? 'REMNANT' : 'FULL SHEET',
                              //     color: s.isRemnant
                              //         ? WorkshopTheme.accentEmerald
                              //         : WorkshopTheme.accentCyan,
                              //   ),
                              // ),
                              DataCell(
                                Text(
                                  '${s.widthMm.toStringAsFixed(0)} × ${s.heightMm.toStringAsFixed(0)}',
                                  style: const TextStyle(fontFamily: 'monospace'),
                                ),
                              ),
                              DataCell(
                                Text(
                                  '${s.quantityOnHand}',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  '\$${s.costPerSheet.toStringAsFixed(2)}',
                                  style: const TextStyle(fontFamily: 'monospace'),
                                ),
                              ),
                              DataCell(Text(s.rackLocation ?? '—')),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 18),
                                      onPressed: () => _openStockForm(existing: s),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 18,
                                        // color: WorkshopTheme.accentRose,
                                      ),
                                      onPressed: () async {
                                        await widget.api.deleteStockItem(s.id);
                                        await widget.onCatalogMutated();
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
