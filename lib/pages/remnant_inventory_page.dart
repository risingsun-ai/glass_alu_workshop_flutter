import 'package:flutter/material.dart';
import '../models/workshop_models.dart';
import '../services/workshop_api_service.dart';

class RemnantInventoryPage extends StatefulWidget {
  final WorkshopApiService api;
  final List<MaterialModel> materials;
  final List<StockItemModel> stockItems;
  final List<RegisteredRemnantModel> newlyMintedRemnants;
  final bool isSyncing;
  final Future<void> Function() onSyncStock;

  const RemnantInventoryPage({
    super.key,
    required this.api,
    required this.materials,
    required this.stockItems,
    required this.newlyMintedRemnants,
    required this.isSyncing,
    required this.onSyncStock,
  });

  @override
  State<RemnantInventoryPage> createState() => _RemnantInventoryPageState();
}

class _RemnantInventoryPageState extends State<RemnantInventoryPage> {
  String? _materialFilterId;
  String _searchQuery = '';

  List<StockItemModel> get _filteredItems {
    return widget.stockItems.where((item) {
      if (_materialFilterId != null && item.materialId != _materialFilterId) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchSku = item.skuOrQr.toLowerCase().contains(q);
        final matchRack = (item.rackLocation ?? '').toLowerCase().contains(q);
        return matchSku || matchRack;
      }
      return true;
    }).toList();
  }

  String _materialCodeFor(String materialId) {
    for (final m in widget.materials) {
      if (m.id == materialId) return m.code;
    }
    return 'MAT';
  }

  Future<void> _showQuickAddRemnantDialog() async {
    if (widget.materials.isEmpty) return;
    String matId = _materialFilterId ?? widget.materials.first.id;
    final qrCtrl = TextEditingController(
      text: 'REM-MANUAL-${DateTime.now().millisecondsSinceEpoch % 10000}',
    );
    final wCtrl = TextEditingController(text: '1200');
    final hCtrl = TextEditingController(text: '1850');
    final costCtrl = TextEditingController(text: '32.00');
    final rackCtrl = TextEditingController(text: 'RACK-R2-08');

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Register Warehouse Remnant Offcut'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: matId,
                  decoration: const InputDecoration(labelText: 'Material'),
                  items: widget.materials
                      .map((m) => DropdownMenuItem(
                            value: m.id,
                            child: Text('${m.code} — ${m.name}'),
                          ))
                      .toList(),
                  onChanged: (v) => setDlg(() => matId = v ?? matId),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: qrCtrl,
                  decoration: const InputDecoration(labelText: 'Remnant QR Code'),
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
                        controller: costCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Valuation (\$)'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: rackCtrl,
                        decoration: const InputDecoration(labelText: 'Rack Slot'),
                      ),
                    ),
                  ],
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
              child: const Text('Register QR Remnant'),
            ),
          ],
        ),
      ),
    );

    if (created != true) return;
    await widget.api.createStockItem({
      'material_id': matId,
      'sku_or_qr': qrCtrl.text.trim(),
      'is_remnant': true,
      'width_mm': double.tryParse(wCtrl.text) ?? 1000,
      'height_mm': double.tryParse(hCtrl.text) ?? 1000,
      'cost_per_sheet': double.tryParse(costCtrl.text) ?? 25.0,
      'quantity_on_hand': 1,
      'rack_location': rackCtrl.text.trim(),
      'status': 'AVAILABLE',
    });
    await widget.onSyncStock();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;
    final remnants = items.where((s) => s.isRemnant).toList();
    final virginSheets = items.where((s) => !s.isRemnant).toList();
    final totalRemnantM2 =
        remnants.fold<double>(0.0, (sum, r) => sum + r.areaM2);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Text(
                          'Closed-Loop Remnant & Stock Inventory',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        SizedBox(width: 10),
                        // StatusPill(
                        //   label: 'Available Offcuts / Remnants (${remnants.length})',
                        //   color: WorkshopTheme.accentEmerald,
                        // ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total Recoverable Offcut Area: ${totalRemnantM2.toStringAsFixed(3)} m² • '
                      'BRKGA prioritizes offcuts at 0.75× cost factor before cutting virgin sheets.',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _showQuickAddRemnantDialog,
                      icon: const Icon(Icons.qr_code_2, size: 18),
                      label: const Text('Log Offcut QR'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        // backgroundColor: WorkshopTheme.slateDark,
                      ),
                      onPressed: widget.isSyncing ? null : widget.onSyncStock,
                      icon: widget.isSyncing
                          ? const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.sync, size: 18),
                      label: const Text('Sync Stock'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        if (widget.newlyMintedRemnants.isNotEmpty) ...[
          Card(
            color: const Color(0xFFECFDF5),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NEWLY REGISTERED OFFCUT QR LABELS (${widget.newlyMintedRemnants.length})',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF065F46),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: widget.newlyMintedRemnants.map((rem) {
                      return Container(
                        width: 260,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF6EE7B7)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.qr_code_2,
                              size: 36,
                              // color: WorkshopTheme.slateDark,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rem.qrCode,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Color(0xFF047857),
                                    ),
                                  ),
                                  Text(
                                    '${rem.widthMm.toStringAsFixed(0)} × ${rem.heightMm.toStringAsFixed(0)} mm (Sheet #${rem.parentLayoutSeq})',
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        Row(
          children: [
            SizedBox(
              width: 260,
              child: DropdownButtonFormField<String?>(
                isExpanded: true,
                value: _materialFilterId,
                decoration: const InputDecoration(
                  labelText: 'Filter by Material',
                  fillColor: Colors.white,
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All Materials'),
                  ),
                  ...widget.materials.map(
                    (m) => DropdownMenuItem<String?>(
                      value: m.id,
                      child: Text('${m.code} — ${m.name}'),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _materialFilterId = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  labelText: 'Search QR Code, SKU, or Rack Slot...',
                  prefixIcon: Icon(Icons.search, size: 18),
                  fillColor: Colors.white,
                ),
                onChanged: (v) => setState(() => _searchQuery = v.trim()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        Text(
          'AVAILABLE OFFCUTS / REMNANTS (${remnants.length})',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 10),
        if (remnants.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No reusable offcuts available for the active filter.',
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
              ),
            ),
          )
        else
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: remnants.map((rem) {
              return SizedBox(
                width: 300,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // StatusPill(
                            //   label: _materialCodeFor(rem.materialId),
                            //   color: WorkshopTheme.accentCyan,
                            // ),
                            Text(
                              rem.rackLocation ?? 'RACK-PENDING',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          rem.skuOrQr,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            // color: WorkshopTheme.accentEmerald,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${rem.widthMm.toStringAsFixed(0)} × ${rem.heightMm.toStringAsFixed(0)} mm  (${rem.areaM2.toStringAsFixed(2)} m²)',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Divider(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Book Value: \$${rem.costPerSheet.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                              ),
                            ),
                            // StatusPill(label: rem.status),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

        const SizedBox(height: 24),

        Text(
          'FULL STOCK SHEETS INVENTORY (${virginSheets.length} SKUs)',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('SKU')),
                DataColumn(label: Text('Material')),
                DataColumn(label: Text('Raw Dimensions (mm)')),
                DataColumn(label: Text('Available / On Hand')),
                DataColumn(label: Text('Sheet Cost')),
                DataColumn(label: Text('Bay / Rack')),
              ],
              rows: virginSheets.map((s) {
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
                    DataCell(Text(_materialCodeFor(s.materialId))),
                    DataCell(
                      Text(
                        '${s.widthMm.toStringAsFixed(0)} × ${s.heightMm.toStringAsFixed(0)}',
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${s.availableQty} / ${s.quantityOnHand}',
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
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
