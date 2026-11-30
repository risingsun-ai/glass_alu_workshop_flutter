import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
import 'package:go_router/go_router.dart';

/// Screen 2.1.2: Multi-Line Quote Builder (`/sales/quotes/new`).
class QuoteBuilderPage extends StatefulWidget {
  const QuoteBuilderPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  State<QuoteBuilderPage> createState() => _QuoteBuilderPageState();
}

class _QuoteBuilderPageState extends State<QuoteBuilderPage> {
  final _quoteNumberCtrl = TextEditingController(
    text: 'QT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
  );
  final _validUntilCtrl = TextEditingController(
    text: DateTime.now()
        .add(const Duration(days: 14))
        .toIso8601String()
        .split('T')
        .first,
  );
  final _notesCtrl = TextEditingController();

  bool _loadingLookups = true;
  bool _submitting = false;
  List<BranchDto> _branches = const [];
  List<CustomerDto> _customers = const [];
  List<MaterialDto> _materials = const [];
  String? _branchId;
  String? _customerId;

  final List<Map<String, dynamic>> _lines = [];
  SalesQuoteDto? _createdQuote;

  @override
  void initState() {
    super.initState();
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    try {
      final res = await Future.wait([
        widget.client.inventoryProcurement.listBranches(),
        widget.client.salesCrm.listCustomers(
          page: const PageFilterQuery(limit: 100),
        ),
        widget.client.inventoryProcurement.listMaterials(),
      ]);
      if (!mounted) return;
      final branches = (res[0] as ApiEnvelope<List<BranchDto>>).data;
      final customers = (res[1] as ApiEnvelope<List<CustomerDto>>).data;
      final materials = (res[2] as ApiEnvelope<List<MaterialDto>>).data;
      setState(() {
        _branches = branches;
        _customers = customers;
        _materials = materials;
        _branchId = branches.isNotEmpty ? branches.first.id : null;
        _customerId = customers.isNotEmpty ? customers.first.id : null;
        _loadingLookups = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => _loadingLookups = false);
      final (sev, msg, _) = ApiErrorMapper.map(err);
      AppSnack.show(context, msg, sev);
    }
  }

  double get _totalAmount => _lines.fold<double>(0, (sum, l) {
        final unitPrice = (l['unit_price'] as num?)?.toDouble() ?? 0;
        final qty = (l['quantity'] as num?)?.toDouble() ?? 1;
        final lineType = l['line_type']?.toString() ?? 'STOCK_ITEM';
        if (lineType == 'CUT_GLASS_2D' || lineType == 'CUT_ACP_2D') {
          final w = (l['width_mm'] as num?)?.toDouble() ?? 0;
          final h = (l['height_mm'] as num?)?.toDouble() ?? 0;
          final areaSqm = (w * h * qty) / 1000000.0;
          return sum + (areaSqm * unitPrice);
        }
        if (lineType == 'PROFILE_1D') {
          final len = (l['length_mm'] as num?)?.toDouble() ?? 0;
          return sum + ((len * qty) / 1000.0 * unitPrice);
        }
        return sum + (qty * unitPrice);
      });

  double get _totalAreaSqm => _lines.fold<double>(0, (sum, l) {
        final lineType = l['line_type']?.toString() ?? '';
        if (lineType == 'CUT_GLASS_2D' || lineType == 'CUT_ACP_2D') {
          final w = (l['width_mm'] as num?)?.toDouble() ?? 0;
          final h = (l['height_mm'] as num?)?.toDouble() ?? 0;
          final qty = (l['quantity'] as num?)?.toDouble() ?? 1;
          return sum + ((w * h * qty) / 1000000.0);
        }
        return sum;
      });

  Future<void> _submitQuote() async {
    if (_branchId == null || _customerId == null) {
      AppSnack.show(
        context,
        'Select both a branch and a customer first.',
        AppSnackSeverity.warning,
      );
      return;
    }
    if (_lines.isEmpty) {
      AppSnack.show(
        context,
        'Add at least one line item to save the quote.',
        AppSnackSeverity.warning,
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      final resp = await widget.client.salesCrm.createQuote(
        CreateSalesQuoteReq(
          quoteNumber: _quoteNumberCtrl.text.trim(),
          branchId: _branchId!,
          customerId: _customerId!,
          notes:
              _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null,
          lines: _lines
              .map(
                (l) => SalesLineInput(
                  itemCode: (l['item_code'] ?? '') as String,
                  description: (l['description'] ?? '') as String,
                  quantity: (l['quantity'] as num?)?.toDouble() ?? 1.0,
                  lineType: l['line_type'] as String?,
                  widthMm: (l['width_mm'] as num?)?.toDouble(),
                  heightMm: (l['height_mm'] as num?)?.toDouble(),
                  lengthMm: (l['length_mm'] as num?)?.toDouble(),
                  materialId: l['material_id'] as String?,
                  stockItemId: l['stock_item_id'] as String?,
                  unitSellPriceOverride:
                      (l['unit_sell_price_override'] as num?)?.toDouble(),
                  manualDiscountPct:
                      (l['manual_discount_pct'] as num?)?.toDouble(),
                  rotatable: l['rotatable'] as bool?,
                  specsJson: l['specs_json'] as String?,
                ),
              )
              .toList(),
        ),
      );
      if (!mounted) return;
      setState(() {
        _createdQuote = resp.data;
        _submitting = false;
      });
      AppSnack.show(context, resp.message, AppSnackSeverity.success);
      if (resp.data.marginWarning != null &&
          resp.data.marginWarning!.isNotEmpty) {
        _showMarginWarningSheet(resp.data);
      }
    } catch (err) {
      if (!mounted) return;
      setState(() => _submitting = false);
      final (sev, msg, _) = ApiErrorMapper.map(err);
      AppSnack.show(context, msg, sev);
    }
  }

  void _showMarginWarningSheet(SalesQuoteDto quote) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppPalette.chromePanel,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppPalette.statusWarning,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Amber Margin Governance Warning',
                    style: context.type.sans16.copyWith(
                      color: AppPalette.statusWarning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              quote.marginWarning ??
                  'Estimated gross margin (${quote.estimatedMarginPct.toStringAsFixed(1)}%) is below branch minimum target.',
              style: context.type.sans13.copyWith(
                color: AppPalette.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            ObsidianKpiStrip(
              tiles: [
                ObsidianKpiTile(
                  eyebrow: 'Quote Total',
                  value: '\$${quote.totalAmount.toStringAsFixed(2)}',
                  accentColor: AppPalette.primaryContainer,
                ),
                ObsidianKpiTile(
                  eyebrow: 'Calculated Margin',
                  value: '${quote.estimatedMarginPct.toStringAsFixed(1)}%',
                  badge: 'FLOOR BREACH',
                  highlighted: true,
                  valueColor: AppPalette.statusWarning,
                  accentColor: AppPalette.statusWarning,
                ),
                ObsidianKpiTile(
                  eyebrow: 'Estimated COGS',
                  value: '\$${quote.estimatedCogs.toStringAsFixed(2)}',
                  accentColor: AppPalette.outline,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Review Lines'),
                ),
                const SizedBox(width: 8),
                NeonButton(
                  label: 'Acknowledge & View Quotes',
                  variant: NeonButtonVariant.primary,
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.go('/sales/quotes');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddLineModal() async {
    String lineType = 'CUT_GLASS_2D';
    String? materialId = _materials.isNotEmpty ? _materials.first.id : null;
    final descCtrl = TextEditingController(text: 'Tempered Clear Glass Panel');
    final wCtrl = TextEditingController(text: '1200');
    final hCtrl = TextEditingController(text: '2400');
    final lenCtrl = TextEditingController(text: '3000');
    final qtyCtrl = TextEditingController(text: '4');
    final priceCtrl = TextEditingController(text: '48.00');

    final added = await showObsidianModal<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final w = double.tryParse(wCtrl.text) ?? 0;
          final h = double.tryParse(hCtrl.text) ?? 0;
          final len = double.tryParse(lenCtrl.text) ?? 0;
          final qty = double.tryParse(qtyCtrl.text) ?? 1;
          final price = double.tryParse(priceCtrl.text) ?? 0;
          final is2d =
              lineType == 'CUT_GLASS_2D' || lineType == 'CUT_ACP_2D';
          final is1d = lineType == 'PROFILE_1D';
          final areaSqm = (w * h * qty) / 1000000.0;
          final estTotal = is2d
              ? areaSqm * price
              : is1d
                  ? ((len * qty) / 1000.0) * price
                  : qty * price;

          return ObsidianModal(
            title: 'Add BOM Line Item',
            subtitle: 'SPEC ENGINE v4 // 2D NESTING & PRICING MATRIX',
            endpointTag: 'BOM LINE ITEM',
            roleTag: 'ROLE::ESTIMATOR+',
            icon: Icons.add_box_outlined,
            primaryLabel: 'Add Line Item to Quote',
            onPrimary: () {
              final desc = descCtrl.text.trim();
              Navigator.pop(ctx, {
                'item_code': desc.isEmpty
                    ? lineType
                    : desc.split(' ').first.toUpperCase(),
                'line_type': lineType,
                if (materialId != null) 'material_id': materialId,
                'description': desc,
                if (is2d) 'width_mm': double.tryParse(wCtrl.text) ?? 0,
                if (is2d) 'height_mm': double.tryParse(hCtrl.text) ?? 0,
                if (is1d) 'length_mm': double.tryParse(lenCtrl.text) ?? 0,
                'quantity': int.tryParse(qtyCtrl.text) ?? 1,
                'unit_price': double.tryParse(priceCtrl.text) ?? 0,
                'unit_sell_price_override': double.tryParse(priceCtrl.text) ?? 0,
              });
            },
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ObsidianModalSection(
                  number: '01',
                  title: 'Line Type & Master Material',
                  tag: 'SPECIFICATION',
                  icon: Icons.layers_outlined,
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: lineType,
                        dropdownColor: AppPalette.surfaceContainerLow,
                        decoration:
                            const InputDecoration(labelText: 'LINE TYPE'),
                        items: const [
                          DropdownMenuItem(
                            value: 'CUT_GLASS_2D',
                            child: Text('CUT_GLASS_2D (2D Glass Sheet)'),
                          ),
                          DropdownMenuItem(
                            value: 'CUT_ACP_2D',
                            child: Text('CUT_ACP_2D (2D ACP Cladding)'),
                          ),
                          DropdownMenuItem(
                            value: 'PROFILE_1D',
                            child: Text('PROFILE_1D (Aluminum Bar)'),
                          ),
                          DropdownMenuItem(
                            value: 'STOCK_ITEM',
                            child: Text('STOCK_ITEM (Hardware / Accessory)'),
                          ),
                          DropdownMenuItem(
                            value: 'FABRICATION_SERVICE',
                            child: Text('FABRICATION_SERVICE (Labor / Polish)'),
                          ),
                        ],
                        onChanged: (v) =>
                            setModalState(() => lineType = v ?? lineType),
                      ),
                      const SizedBox(height: 10),
                      if (_materials.isNotEmpty)
                        DropdownButtonFormField<String>(
                          initialValue: materialId,
                          dropdownColor: AppPalette.surfaceContainerLow,
                          decoration:
                              const InputDecoration(labelText: 'MATERIAL'),
                          items: _materials
                              .map(
                                (m) => DropdownMenuItem(
                                  value: m.id,
                                  child: Text(
                                    '${m.name} (${m.code})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setModalState(() => materialId = v),
                        ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: descCtrl,
                        decoration:
                            const InputDecoration(labelText: 'DESCRIPTION'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ObsidianModalSection(
                  number: '02',
                  title: 'Dimensions, Quantity & Rate',
                  tag: 'CALCULATOR',
                  icon: Icons.straighten_outlined,
                  accentColor: AppPalette.secondary,
                  child: Column(
                    children: [
                      if (is2d) ...[
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: wCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setModalState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'WIDTH (MM)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: hCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setModalState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'HEIGHT (MM)',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ] else if (is1d) ...[
                        TextField(
                          controller: lenCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setModalState(() {}),
                          decoration:
                              const InputDecoration(labelText: 'LENGTH (MM)'),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: qtyCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setModalState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'QUANTITY',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: priceCtrl,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setModalState(() {}),
                              decoration: InputDecoration(
                                labelText: is2d
                                    ? 'UNIT PRICE (\$/M²)'
                                    : is1d
                                        ? 'UNIT PRICE (\$/M)'
                                        : 'UNIT PRICE (\$)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ObsidianKpiStrip(
                        tiles: [
                          ObsidianKpiTile(
                            eyebrow: is2d
                                ? 'Computed Area'
                                : is1d
                                    ? 'Total Length'
                                    : 'Units',
                            value: is2d
                                ? '${areaSqm.toStringAsFixed(2)} m²'
                                : is1d
                                    ? '${((len * qty) / 1000).toStringAsFixed(2)} m'
                                    : qty.toStringAsFixed(0),
                            accentColor: AppPalette.secondary,
                          ),
                          ObsidianKpiTile(
                            eyebrow: 'Line Subtotal',
                            value: '\$${estTotal.toStringAsFixed(2)}',
                            valueColor: AppPalette.primaryContainer,
                            accentColor: AppPalette.primaryContainer,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    if (added != null) {
      setState(() => _lines.add(added));
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final isPhone = context.isPhone;

    return Padding(
      padding: EdgeInsets.all(isPhone ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => context.go('/sales/quotes'),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 4),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SALES CRM / QUOTE BUILDER',
                        style: type.mono10.copyWith(
                          color: AppPalette.primaryContainer,
                        ),
                      ),
                      Text(
                        'Multi-Line Quote Builder',
                        style: type.sans18.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  NeonButton(
                    label: 'Add Line Item',
                    icon: Icons.add,
                    onPressed: _showAddLineModal,
                  ),
                  NeonButton(
                    label: _submitting ? 'Saving...' : 'Save Quote',
                    icon: Icons.save_outlined,
                    variant: NeonButtonVariant.primary,
                    onPressed: _submitting ? null : _submitQuote,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ObsidianKpiStrip(
            cards: [
              MetricCard(
                label: 'Line Items',
                value: '${_lines.length}',
                icon: Icons.list_alt_outlined,
                tone: StatusTone.cyan,
              ),
              MetricCard(
                label: 'Total Cut Area',
                value: _totalAreaSqm.toStringAsFixed(2),
                unit: 'm²',
                icon: Icons.aspect_ratio_outlined,
                tone: StatusTone.cyan,
              ),
              MetricCard(
                label: 'Estimated Total',
                value: '\$${_totalAmount.toStringAsFixed(2)}',
                icon: Icons.attach_money,
                tone: StatusTone.available,
              ),
              if (_createdQuote != null)
                MetricCard(
                  label: 'Server Margin',
                  value:
                      '${_createdQuote!.estimatedMarginPct.toStringAsFixed(1)}%',
                  icon: Icons.trending_up,
                  tone: _createdQuote!.marginWarning != null
                      ? StatusTone.warning
                      : StatusTone.available,
                ),
            ],
          ),
          if (_createdQuote?.marginWarning != null &&
              _createdQuote!.marginWarning!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppPalette.a(AppPalette.statusWarning, 0.12),
                borderRadius: context.radii.lgBorder,
                border: Border.all(
                  color: AppPalette.a(AppPalette.statusWarning, 0.45),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AppPalette.statusWarning,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _createdQuote!.marginWarning!,
                      style: type.sans12.copyWith(color: AppPalette.onSurface),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (_loadingLookups)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: ListView(
                children: [
                  GlassPanel(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: 220,
                          child: TextField(
                            controller: _quoteNumberCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Quote Number',
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 240,
                          child: DropdownButtonFormField<String>(
                            value: _branchId,
                            decoration:
                                const InputDecoration(labelText: 'Branch'),
                            items: _branches
                                .map(
                                  (b) => DropdownMenuItem(
                                    value: b.id,
                                    child: Text('${b.name} (${b.code})'),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _branchId = v),
                          ),
                        ),
                        SizedBox(
                          width: 260,
                          child: DropdownButtonFormField<String>(
                            value: _customerId,
                            decoration:
                                const InputDecoration(labelText: 'Customer'),
                            items: _customers
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text('${c.name} (${c.customerTier})'),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _customerId = v),
                          ),
                        ),
                        SizedBox(
                          width: 180,
                          child: TextField(
                            controller: _validUntilCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Valid Until (YYYY-MM-DD)',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassPanel(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Configured Quote Lines',
                          style: type.sans14.copyWith(
                            color: AppPalette.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_lines.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 28),
                            child: Center(
                              child: Text(
                                'No lines added yet. Click "Add Line Item" to configure 2D glass, ACP, 1D profiles, or services.',
                                style: type.sans12.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        else
                          for (var i = 0; i < _lines.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                color: AppPalette.glassStroke,
                              ),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: StatusBadge(
                                label: _lines[i]['line_type']?.toString() ?? '',
                                tone: StatusTone.cyan,
                              ),
                              title: Text(
                                _lines[i]['description']?.toString() ?? '',
                                style: type.sans13.copyWith(
                                  color: AppPalette.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                _lines[i]['width_mm'] != null
                                    ? '${_lines[i]['width_mm']} × ${_lines[i]['height_mm']} mm • Qty ${_lines[i]['quantity']} @ \$${_lines[i]['unit_price']}/m²'
                                    : 'Qty ${_lines[i]['quantity']} @ \$${_lines[i]['unit_price']}',
                                style: type.mono10.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppPalette.statusOccupied,
                                ),
                                onPressed: () =>
                                    setState(() => _lines.removeAt(i)),
                              ),
                            ),
                          ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
