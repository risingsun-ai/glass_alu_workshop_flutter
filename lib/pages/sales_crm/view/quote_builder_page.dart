import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/widgets/add_line_modal.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:go_router/go_router.dart';

/// Screen 2.1.2: Vitreous Estimator Studio — Multi-Line Quote Builder
/// (`/sales/quotes/new` & `/sales/quotes/:id/edit`).
class QuoteBuilderPage extends StatefulWidget {
  const QuoteBuilderPage({
    super.key,
    required this.client,
    this.initialCustomerId,
    this.quoteId,
    this.initialQuote,
  });
  final GlassAluApiClient client;
  final String? initialCustomerId;
  final String? quoteId;
  final SalesQuoteDto? initialQuote;

  @override
  State<QuoteBuilderPage> createState() => _QuoteBuilderPageState();
}

class _QuoteBuilderPageState extends State<QuoteBuilderPage> {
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
  bool _allowTestingPrices = false;
  List<BranchDto> _branches = const [];
  List<CustomerDto> _customers = const [];
  List<MaterialDto> _materials = const [];
  List<CatalogItemDto> _catalogItems = const [];
  String? _branchId;
  String? _customerId;
  String _typeFilter = 'ALL';

  final List<Map<String, dynamic>> _lines = [];
  SalesQuoteDto? _editingQuote;
  SalesQuoteDto? _savedQuote;

  bool get _isEditMode =>
      widget.quoteId != null && widget.quoteId!.isNotEmpty;

  String get _ledgerRoute =>
      _isEditMode ? '/sales/quotes/${widget.quoteId}' : '/sales/quotes';

  @override
  void initState() {
    super.initState();
    _loadLookups();
  }

  @override
  void dispose() {
    _validUntilCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Map<String, dynamic> _lineFromDto(SalesQuoteLineDto line) {
    return {
      'item_code': line.itemCode,
      'line_type': line.lineType,
      if (line.materialId != null) 'material_id': line.materialId,
      if (line.catalogItemId != null) 'catalog_item_id': line.catalogItemId,
      if (line.remnantId != null) 'remnant_id': line.remnantId,
      if (line.priceVersionId != null) 'price_version_id': line.priceVersionId,
      'description': line.description,
      if (line.widthMm > 0) 'width_mm': line.widthMm,
      if (line.heightMm > 0) 'height_mm': line.heightMm,
      if (line.lengthMm > 0) 'length_mm': line.lengthMm,
      'quantity': line.quantity,
      'unit_price': line.unitSellPrice,
      'unit_sell_price_override': line.unitSellPrice,
      if (line.discountPct > 0) 'manual_discount_pct': line.discountPct,
      'rotatable': line.rotatable,
    };
  }

  Future<void> _loadLookups() async {
    try {
      final res = await Future.wait([
        widget.client.inventoryProcurement.listBranches(),
        widget.client.salesCrm.listCustomers(
          page: const PageFilterQuery(limit: 100),
        ),
        widget.client.inventoryProcurement.listMaterials(),
        widget.client.catalogUom
            .listCatalogItems(page: const PageFilterQuery(limit: 100)),
      ]);
      final branches = (res[0] as ApiEnvelope<List<BranchDto>>).data;
      final customers = List<CustomerDto>.from(
        (res[1] as ApiEnvelope<List<CustomerDto>>).data,
      );
      final materials = (res[2] as ApiEnvelope<List<MaterialDto>>).data;
      final catalogItems = (res[3] as ApiEnvelope<List<CatalogItemDto>>).data;

      SalesQuoteDto? editingQuote;
      if (_isEditMode) {
        try {
          final quoteResp =
              await widget.client.salesCrm.getQuoteById(widget.quoteId!);
          editingQuote = quoteResp.data;
        } catch (_) {
          editingQuote = widget.initialQuote;
          if (editingQuote == null) rethrow;
        }
        if (editingQuote.customerId.isNotEmpty &&
            !customers.any((c) => c.id == editingQuote!.customerId)) {
          try {
            final cResp = await widget.client.salesCrm
                .getCustomerById(editingQuote.customerId);
            customers.add(cResp.data);
          } catch (_) {
            // Non-blocking fallback if customer lookup is unavailable.
          }
        }
      }

      if (!mounted) return;
      if (editingQuote != null &&
          editingQuote.status.toUpperCase() != 'DRAFT') {
        AppSnack.show(
          context,
          AppLocalizations.of(context).salesQuoteNotDraftWarning,
          AppSnackSeverity.warning,
        );
        context.go('/sales/quotes/${editingQuote.id}');
        return;
      }

      final hasInitialCustomer = widget.initialCustomerId != null &&
          customers.any((c) => c.id == widget.initialCustomerId);

      setState(() {
        _branches = branches;
        _customers = customers;
        _materials = materials;
        _catalogItems = catalogItems;
        _editingQuote = editingQuote;
        if (editingQuote != null) {
          _branchId = branches.any((b) => b.id == editingQuote!.branchId)
              ? editingQuote.branchId
              : (branches.isNotEmpty ? branches.first.id : null);
          _customerId = customers.any((c) => c.id == editingQuote!.customerId)
              ? editingQuote.customerId
              : (customers.isNotEmpty ? customers.first.id : null);
          if (editingQuote.validUntil.isNotEmpty) {
            _validUntilCtrl.text = editingQuote.validUntil.split('T').first;
          }
          _notesCtrl.text = editingQuote.notes ?? '';
          _lines
            ..clear()
            ..addAll(editingQuote.lines.map(_lineFromDto));
        } else {
          _branchId = branches.isNotEmpty ? branches.first.id : null;
          _customerId = hasInitialCustomer
              ? widget.initialCustomerId
              : (customers.isNotEmpty ? customers.first.id : null);
        }
        _loadingLookups = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => _loadingLookups = false);
      final (sev, msg, _) = ApiErrorMapper.map(err);
      AppSnack.show(context, msg, sev);
    }
  }

  double _lineSubtotal(Map<String, dynamic> l) {
    final unitPrice = (l['unit_price'] as num?)?.toDouble() ?? 0;
    final qty = (l['quantity'] as num?)?.toDouble() ?? 1;
    final discount = (l['manual_discount_pct'] as num?)?.toDouble() ?? 0;
    final lineType = l['line_type']?.toString() ?? 'STOCK_ITEM';
    double gross;
    if (lineType == 'CUT_GLASS2D' || lineType == 'CUT_ACP2D') {
      final w = (l['width_mm'] as num?)?.toDouble() ?? 0;
      final h = (l['height_mm'] as num?)?.toDouble() ?? 0;
      final areaSqm = (w * h * qty) / 1000000.0;
      gross = areaSqm * unitPrice;
    } else if (lineType == 'PROFILE1D') {
      final len = (l['length_mm'] as num?)?.toDouble() ?? 0;
      gross = ((len * qty) / 1000.0) * unitPrice;
    } else {
      gross = qty * unitPrice;
    }
    return gross * (1.0 - (discount / 100.0));
  }

  double get _totalAmount =>
      _lines.fold<double>(0, (sum, l) => sum + _lineSubtotal(l));

  double get _totalAreaSqm => _lines.fold<double>(0, (sum, l) {
        final lineType = l['line_type']?.toString() ?? '';
        if (lineType == 'CUT_GLASS2D' || lineType == 'CUT_ACP2D') {
          final w = (l['width_mm'] as num?)?.toDouble() ?? 0;
          final h = (l['height_mm'] as num?)?.toDouble() ?? 0;
          final qty = (l['quantity'] as num?)?.toDouble() ?? 1;
          return sum + ((w * h * qty) / 1000000.0);
        }
        return sum;
      });

  int get _totalPieces => _lines.fold<int>(
        0,
        (sum, l) => sum + ((l['quantity'] as num?)?.toInt() ?? 1),
      );

  CustomerDto? get _selectedCustomer =>
      _customers.where((c) => c.id == _customerId).firstOrNull;

  Color _typeAccent(String lineType) {
    switch (lineType) {
      case 'CUT_GLASS2D':
        return AppPalette.primaryContainer;
      case 'CUT_ACP2D':
        return AppPalette.secondary;
      case 'PROFILE1D':
        return AppPalette.statusReserved;
      case 'STOCK_ITEM':
        return AppPalette.statusAvailable;
      case 'FABRICATION_SERVICE':
        return AppPalette.statusWarning;
      default:
        return AppPalette.primaryContainer;
    }
  }

  IconData _typeIcon(String lineType) {
    switch (lineType) {
      case 'CUT_GLASS2D':
        return Icons.crop_free;
      case 'CUT_ACP2D':
        return Icons.layers_outlined;
      case 'PROFILE1D':
        return Icons.horizontal_rule;
      case 'STOCK_ITEM':
        return Icons.inventory_2_outlined;
      case 'FABRICATION_SERVICE':
        return Icons.build_outlined;
      default:
        return Icons.widgets_outlined;
    }
  }

  String _typeShortLabel(String lineType) {
    switch (lineType) {
      case 'CUT_GLASS2D':
        return '2D GLASS';
      case 'CUT_ACP2D':
        return '2D ACP';
      case 'PROFILE1D':
        return '1D PROFILE';
      case 'STOCK_ITEM':
        return 'STOCK';
      case 'FABRICATION_SERVICE':
        return 'SERVICE';
      default:
        return lineType;
    }
  }

  Future<void> _pickValidUntil() async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(_validUntilCtrl.text) ??
        now.add(const Duration(days: 14));
    final firstDate = initial.isBefore(now) ? initial : now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null && mounted) {
      setState(() {
        _validUntilCtrl.text = picked.toIso8601String().split('T').first;
      });
    }
  }

  void _quickSeedLine(String lineType) {
    final idx = _lines.length + 1;
    setState(() {
      if (lineType == 'CUT_GLASS2D') {
        _lines.add({
          'item_code': 'PANE-A$idx',
          'line_type': 'CUT_GLASS2D',
          if (_materials.isNotEmpty) 'material_id': _materials.first.id,
          'description': '6mm Clear Float Annealed — Vision Panel',
          'width_mm': 1180.0,
          'height_mm': 1480.0,
          'quantity': 4,
          'unit_price': 62.50,
          'unit_sell_price_override': 62.50,
          'rotatable': true,
        });
      } else if (lineType == 'CUT_ACP2D') {
        _lines.add({
          'item_code': 'ACP-C$idx',
          'line_type': 'CUT_ACP2D',
          if (_materials.isNotEmpty) 'material_id': _materials.first.id,
          'description': '4mm Metallic Charcoal ACP Cassette',
          'width_mm': 1250.0,
          'height_mm': 2400.0,
          'quantity': 2,
          'unit_price': 66.50,
          'unit_sell_price_override': 66.50,
          'rotatable': true,
        });
      } else {
        _lines.add({
          'item_code': 'EXT-U$idx',
          'line_type': 'PROFILE1D',
          'description': 'Anodized Structural Aluminum U-Channel',
          'length_mm': 2400.0,
          'quantity': 6,
          'unit_price': 24.00,
          'unit_sell_price_override': 24.00,
        });
      }
    });
  }

  Future<void> _showAddLineModal() async {
    var keepAdding = true;
    while (keepAdding && mounted) {
      final result = await showAddLineModal(
        context: context,
        materials: _materials,
        client: widget.client,
        branchId: _branchId,
        catalogItems: _catalogItems,
        initialIndex: _lines.length + 1,
      );
      if (result == null || !mounted) break;
      setState(() => _lines.add(result.line));
      keepAdding = result.addAnother;
    }
  }

  Future<void> _showEditLineModal(int index) async {
    if (index < 0 || index >= _lines.length) return;
    final result = await showAddLineModal(
      context: context,
      materials: _materials,
      client: widget.client,
      branchId: _branchId,
      catalogItems: _catalogItems,
      initialIndex: index + 1,
      initialLine: _lines[index],
    );
    if (result == null || !mounted) return;
    setState(() => _lines[index] = result.line);
  }

  List<SalesLineInput> _buildLineInputs() {
    return _lines
        .map(
          (l) => SalesLineInput(
            itemCode: l['item_code'] as String?,
            description: (l['description'] ?? '') as String,
            quantity: (l['quantity'] as num?)?.toInt() ?? 1,
            lineType: l['line_type'] as String?,
            widthMm: (l['width_mm'] as num?)?.toDouble(),
            heightMm: (l['height_mm'] as num?)?.toDouble(),
            lengthMm: (l['length_mm'] as num?)?.toDouble(),
            materialId: l['material_id'] as String?,
            catalogItemId: l['catalog_item_id'] as String?,
            remnantId: l['remnant_id'] as String?,
            priceVersionId: l['price_version_id'] as String?,
            unitSellPriceOverride:
                (l['unit_sell_price_override'] as num?)?.toDouble(),
            manualDiscountPct:
                (l['manual_discount_pct'] as num?)?.toDouble(),
            rotatable: l['rotatable'] as bool?,
            specsJson: l['specs_json'] as String?,
          ),
        )
        .toList();
  }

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
      final notes = _notesCtrl.text.trim();
      final lineInputs = _buildLineInputs();
      late final SalesQuoteDto savedQuote;
      late final String successMessage;

      if (_isEditMode) {
        final updateResp = await widget.client.salesCrm.updateQuote(
          widget.quoteId!,
          UpdateSalesQuoteReq(
            branchId: _branchId,
            customerId: _customerId,
            validUntil: _validUntilCtrl.text.trim().isNotEmpty
                ? _validUntilCtrl.text.trim()
                : null,
            allowTestingPrices: _allowTestingPrices,
            notes: notes,
            lines: lineInputs,
          ),
        );
        successMessage = updateResp.message;
        final refreshed =
            await widget.client.salesCrm.getQuoteById(widget.quoteId!);
        savedQuote = refreshed.data;
      } else {
        final resp = await widget.client.salesCrm.createQuote(
          CreateSalesQuoteReq(
            branchId: _branchId!,
            customerId: _customerId!,
            allowTestingPrices: _allowTestingPrices,
            notes: notes.isNotEmpty ? notes : null,
            lines: lineInputs,
          ),
        );
        savedQuote = resp.data;
        successMessage = resp.message;
      }

      if (!mounted) return;
      setState(() {
        _savedQuote = savedQuote;
        _editingQuote = savedQuote;
        _submitting = false;
      });
      AppSnack.show(context, successMessage, AppSnackSeverity.success);
      if (savedQuote.marginWarning != null &&
          savedQuote.marginWarning!.isNotEmpty) {
        _showMarginWarningSheet(savedQuote);
      }
    } catch (err) {
      if (!mounted) return;
      setState(() => _submitting = false);
      final (sev, msg, _) = ApiErrorMapper.map(err);
      AppSnack.show(context, msg, sev);
    }
  }

  void _showMarginWarningSheet(SalesQuoteDto quote) {
    final floor = quote.minGrossMarginPct ?? 25.0;
    final shortfall = quote.estimatedMarginPct - floor;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppPalette.surfaceContainerLow,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
        side: BorderSide(color: AppPalette.glassStroke),
      ),
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppPalette.statusWarning, width: 2),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppPalette.a(AppPalette.statusWarning, 0.16),
                    borderRadius: context.radii.lgBorder,
                    border: Border.all(
                      color: AppPalette.a(AppPalette.statusWarning, 0.45),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.gpp_maybe,
                    color: AppPalette.statusWarning,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.statusWarning,
                              borderRadius: context.radii.defaultBorder,
                            ),
                            child: Text(
                              'POLICY BREACH',
                              style: context.type.mono10.copyWith(
                                color: AppPalette.surface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            'AMBER MARGIN GOVERNANCE WARNING',
                            style: context.type.mono10.copyWith(
                              color: AppPalette.statusWarning,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Quote ${quote.quoteNumber} // Margin Shortfall (${shortfall.toStringAsFixed(2)}% vs ${floor.toStringAsFixed(1)}% Branch Floor)',
                        style: context.type.sans14.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppPalette.a(AppPalette.statusWarning, 0.08),
                borderRadius: context.radii.lgBorder,
                border: Border.all(
                  color: AppPalette.a(AppPalette.statusWarning, 0.35),
                ),
              ),
              child: Text(
                quote.marginWarning ??
                    'Estimated gross margin (${quote.estimatedMarginPct.toStringAsFixed(2)}%) is below branch minimum floor (${floor.toStringAsFixed(2)}%).',
                style: context.type.sans13.copyWith(
                  color: AppPalette.onSurface,
                ),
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
                  value: '${quote.estimatedMarginPct.toStringAsFixed(2)}%',
                  badge: 'FLOOR BREACH',
                  highlighted: true,
                  valueColor: AppPalette.statusWarning,
                  accentColor: AppPalette.statusWarning,
                  subtitle: AppLocalizations.of(context)
                      .salesMarginShortfall(shortfall.toStringAsFixed(2)),
                ),
                ObsidianKpiTile(
                  eyebrow: 'Branch Floor',
                  value: '${floor.toStringAsFixed(2)}%',
                  badge: 'min_gross_margin_pct',
                  accentColor: AppPalette.outline,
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
                  child: Text(AppLocalizations.of(ctx).salesReviewLines),
                ),
                const SizedBox(width: 8),
                NeonButton(
                  label: AppLocalizations.of(ctx).salesAcknowledgeViewQuotes,
                  variant: NeonButtonVariant.primary,
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.go('/sales/quotes/${quote.id}');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final isWide = screenW >= 960;

    return Padding(
      padding: EdgeInsets.all(screenW < 600 ? 12 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCommandHeader(context),
          if (_savedQuote != null) ...[
            const SizedBox(height: 12),
            _buildPostSaveBanner(context, _savedQuote!),
          ],
          const SizedBox(height: 14),
          if (_loadingLookups)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (isWide)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 380,
                    child: SingleChildScrollView(
                      child: _buildLeftStudioRail(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: _buildRightBomCanvas(context)),
                ],
              ),
            )
          else
            Expanded(
              child: ListView(
                children: [
                  _buildLeftStudioRail(context),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 520,
                    child: _buildRightBomCanvas(context),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCommandHeader(BuildContext context) {
    final type = context.type;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppPalette.a(AppPalette.surfaceContainerLowest, 0.92),
        borderRadius: context.radii.xlBorder,
        border: Border.all(color: AppPalette.glassStroke),
        boxShadow: AppShadows.glow(
          AppPalette.primaryContainer,
          18,
          opacity: 0.08,
        ),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () => context.go(_ledgerRoute),
                borderRadius: context.radii.lgBorder,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppPalette.surfaceContainerHigh,
                    borderRadius: context.radii.lgBorder,
                    border: Border.all(color: AppPalette.glassStroke),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.arrow_back, size: 18),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppPalette.statusAvailable,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isEditMode
                            ? AppLocalizations.of(context).salesEditQuoteStudioTag(
                                _editingQuote?.quoteNumber ?? widget.quoteId!,
                              )
                            : 'VITREOUS ESTIMATOR STUDIO // NEW QUOTATION',
                        style: type.mono10.copyWith(
                          color: AppPalette.primaryContainer,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isEditMode && _editingQuote != null
                        ? AppLocalizations.of(context)
                            .salesEditQuoteTitle(_editingQuote!.quoteNumber)
                        : 'Interactive Multi-Line Quote Builder',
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
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              NeonButton(
                label: AppLocalizations.of(context).salesDraftLineItem,
                icon: Icons.add_box_outlined,
                dense: true,
                onPressed: _showAddLineModal,
              ),
              NeonButton(
                label: _submitting
                    ? AppLocalizations.of(context).salesCommitting
                    : _isEditMode
                        ? AppLocalizations.of(context)
                            .salesSaveQuoteUpdatesCount(_lines.length)
                        : AppLocalizations.of(context)
                            .salesSaveQuoteCount(_lines.length),
                icon: Icons.rocket_launch_outlined,
                variant: NeonButtonVariant.primary,
                onPressed: _submitting ? null : _submitQuote,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPostSaveBanner(BuildContext context, SalesQuoteDto quote) {
    final type = context.type;
    final hasWarning =
        quote.marginWarning != null && quote.marginWarning!.isNotEmpty;
    final floor = quote.minGrossMarginPct ?? 25.0;
    final accent =
        hasWarning ? AppPalette.statusWarning : AppPalette.statusAvailable;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppPalette.a(accent, 0.12),
        borderRadius: context.radii.lgBorder,
        border: Border.all(color: AppPalette.a(accent, 0.45)),
      ),
      child: Row(
        children: [
          Icon(
            hasWarning ? Icons.warning_amber_rounded : Icons.verified_outlined,
            color: accent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              hasWarning
                  ? 'QuoteSavedWithMarginWarning: ${quote.marginWarning!}'
                  : 'QuoteSavedClean: ${quote.quoteNumber} saved • Margin ${quote.estimatedMarginPct.toStringAsFixed(2)}% ≥ Branch Floor ${floor.toStringAsFixed(2)}%',
              style: type.sans12.copyWith(color: AppPalette.onSurface),
            ),
          ),
          const SizedBox(width: 8),
          if (hasWarning)
            NeonButton(
              label: AppLocalizations.of(context).salesReviewBreakdown,
              dense: true,
              onPressed: () => _showMarginWarningSheet(quote),
            )
          else
            NeonButton(
              label: AppLocalizations.of(context).salesOpenQuotesLedger,
              dense: true,
              variant: NeonButtonVariant.primary,
              onPressed: () => context.go('/sales/quotes/${quote.id}'),
            ),
        ],
      ),
    );
  }

  Widget _buildLeftStudioRail(BuildContext context) {
    final type = context.type;
    final customer = _selectedCustomer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Card 1: Commercial Header Dossier
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppPalette.surfaceContainerLow,
            borderRadius: context.radii.xlBorder,
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.assignment_outlined,
                        size: 16,
                        color: AppPalette.primaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '01 // COMMERCIAL HEADER',
                        style: type.mono10.copyWith(
                          color: AppPalette.primaryContainer,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.a(AppPalette.primaryContainer, 0.14),
                      borderRadius: context.radii.defaultBorder,
                    ),
                    child: Text(
                      _editingQuote?.status ?? 'DRAFT',
                      style: type.mono10.copyWith(
                        color: AppPalette.primaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _validUntilCtrl,
                      readOnly: true,
                      onTap: _pickValidUntil,
                      style: type.mono12.copyWith(color: AppPalette.onSurface),
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).salesValidUntil,
                        filled: true,
                        fillColor: AppPalette.surfaceContainerHigh,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.calendar_month, size: 16),
                          onPressed: _pickValidUntil,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _branches.any((b) => b.id == _branchId)
                    ? _branchId
                    : null,
                dropdownColor: AppPalette.surfaceContainerHigh,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).salesFabricationBranch,
                  filled: true,
                  fillColor: AppPalette.surfaceContainerHigh,
                ),
                items: _branches
                    .map(
                      (b) => DropdownMenuItem(
                        value: b.id,
                        child: Text(
                          '${b.name} (${b.code})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _branchId = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _customers.any((c) => c.id == _customerId)
                    ? _customerId
                    : null,
                dropdownColor: AppPalette.surfaceContainerHigh,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).salesCustomerAccount,
                  filled: true,
                  fillColor: AppPalette.surfaceContainerHigh,
                ),
                items: _customers
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(
                          '${c.name} (${c.customerTier})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _customerId = v),
              ),
              if (customer != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppPalette.surfaceContainerLowest,
                    borderRadius: context.radii.lgBorder,
                    border: Border.all(color: AppPalette.glassStroke),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'TIER: ${customer.customerTier}',
                          style: type.mono10.copyWith(
                            color: AppPalette.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        'CREDIT: \$${customer.creditLimit.toStringAsFixed(0)} • NET ${customer.paymentTermsDays}D',
                        style: type.mono10.copyWith(
                          color: AppPalette.statusAvailable,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _notesCtrl,
                maxLines: 2,
                style: type.sans12.copyWith(color: AppPalette.onSurface),
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).salesEstimatorNotes,
                  hintText:
                      AppLocalizations.of(context).salesEstimatorNotesHint,
                  filled: true,
                  fillColor: AppPalette.surfaceContainerHigh,
                ),
              ),
              const SizedBox(height: 6),
              Material(
                type: MaterialType.transparency,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Allow Testing Price Versions',
                    style: type.sans12.copyWith(color: AppPalette.onSurface),
                  ),
                  value: _allowTestingPrices,
                  onChanged: (v) => setState(() => _allowTestingPrices = v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Card 2: Live Financial & Color-Coded Mix Telemetry
        _buildLiveTelemetryCard(context),
      ],
    );
  }

  Widget _buildLiveTelemetryCard(BuildContext context) {
    final type = context.type;
    final total = _totalAmount;
    final serverMargin = (_savedQuote ?? _editingQuote)?.estimatedMarginPct;
    final floor = (_savedQuote ?? _editingQuote)?.minGrossMarginPct ?? 25.0;

    final byType = <String, double>{};
    for (final l in _lines) {
      final t = l['line_type']?.toString() ?? 'STOCK_ITEM';
      byType[t] = (byType[t] ?? 0) + _lineSubtotal(l);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLow,
        borderRadius: context.radii.xlBorder,
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.analytics_outlined,
                      size: 16,
                      color: AppPalette.secondary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '02 // LIVE ESTIMATE TELEMETRY',
                        overflow: TextOverflow.ellipsis,
                        style: type.mono10.copyWith(
                          color: AppPalette.secondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (serverMargin != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.a(
                      serverMargin >= floor
                          ? AppPalette.statusAvailable
                          : AppPalette.statusWarning,
                      0.18,
                    ),
                    borderRadius: context.radii.defaultBorder,
                  ),
                  child: Text(
                    '${serverMargin.toStringAsFixed(1)}% GM',
                    style: type.mono10.copyWith(
                      color: serverMargin >= floor
                          ? AppPalette.statusAvailable
                          : AppPalette.statusWarning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppPalette.surfaceContainerLowest,
              borderRadius: context.radii.lgBorder,
              border: Border.all(
                color: AppPalette.a(AppPalette.primaryContainer, 0.35),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ESTIMATED QUOTE TOTAL',
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style: type.mono16BoldTight.copyWith(
                        color: AppPalette.primaryContainer,
                        fontSize: 24,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  width: 54,
                  height: 54,
                  child: CustomPaint(
                    painter: _MarginArcPainter(
                      ratio: serverMargin != null
                          ? (serverMargin / 50.0).clamp(0.0, 1.0)
                          : (_lines.isEmpty ? 0.0 : 0.65),
                      color: serverMargin != null && serverMargin < floor
                          ? AppPalette.statusWarning
                          : AppPalette.statusAvailable,
                    ),
                    child: Center(
                      child: Text(
                        serverMargin != null
                            ? '${serverMargin.toStringAsFixed(0)}%'
                            : '${_lines.length}L',
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _miniStat(
                  context,
                  'LINE ITEMS',
                  '${_lines.length}',
                  AppPalette.primaryContainer,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _miniStat(
                  context,
                  'TOTAL PIECES',
                  '$_totalPieces',
                  AppPalette.secondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _miniStat(
                  context,
                  'CUT AREA',
                  '${_totalAreaSqm.toStringAsFixed(2)} m²',
                  AppPalette.statusAvailable,
                ),
              ),
            ],
          ),
          if (total > 0) ...[
            const SizedBox(height: 14),
            Text(
              'COST MIX BY LINE CATEGORY',
              style: type.mono10.copyWith(color: AppPalette.outline),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 8,
                child: Row(
                  children: [
                    for (final entry in byType.entries)
                      if (entry.value > 0)
                        Expanded(
                          flex: ((entry.value / total) * 1000).round().clamp(
                                1,
                                1000,
                              ),
                          child: Container(color: _typeAccent(entry.key)),
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                for (final entry in byType.entries)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _typeAccent(entry.key),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${_typeShortLabel(entry.key)} \$${entry.value.toStringAsFixed(0)}',
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _miniStat(
    BuildContext context,
    String label,
    String value,
    Color accent,
  ) {
    final type = context.type;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainer,
        borderRadius: context.radii.lgBorder,
        border: Border.all(color: AppPalette.a(accent, 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: type.mono9.copyWith(color: AppPalette.outline),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: type.mono12Bold.copyWith(color: accent),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildRightBomCanvas(BuildContext context) {
    final type = context.type;
    final filteredIndices = <int>[];
    for (var i = 0; i < _lines.length; i++) {
      final t = _lines[i]['line_type']?.toString() ?? '';
      if (_typeFilter == 'ALL' || _typeFilter == t) {
        filteredIndices.add(i);
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLow,
        borderRadius: context.radii.xlBorder,
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.view_quilt_outlined,
                    size: 18,
                    color: AppPalette.primaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '03 // INTERACTIVE BOM LINE CANVAS',
                    style: type.mono10.copyWith(
                      color: AppPalette.primaryContainer,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final f in const [
                    ('ALL', 'ALL', AppPalette.primaryContainer),
                    ('CUT_GLASS2D', '2D GLASS', AppPalette.primaryContainer),
                    ('CUT_ACP2D', '2D ACP', AppPalette.secondary),
                    ('PROFILE1D', '1D PROFILE', AppPalette.statusReserved),
                    ('STOCK_ITEM', 'STOCK', AppPalette.statusAvailable),
                    ('FABRICATION_SERVICE', 'SERVICE', AppPalette.statusWarning),
                  ])
                    InkWell(
                      onTap: () => setState(() => _typeFilter = f.$1),
                      borderRadius: context.radii.defaultBorder,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _typeFilter == f.$1
                              ? AppPalette.a(f.$3, 0.22)
                              : AppPalette.surfaceContainer,
                          borderRadius: context.radii.defaultBorder,
                          border: Border.all(
                            color: _typeFilter == f.$1
                                ? f.$3
                                : AppPalette.glassStroke,
                          ),
                        ),
                        child: Text(
                          f.$2,
                          style: type.mono10.copyWith(
                            color: _typeFilter == f.$1
                                ? f.$3
                                : AppPalette.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: _lines.isEmpty
                ? _buildEmptyCanvas(context)
                : ListView.separated(
                    itemCount: filteredIndices.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final lineIndex = filteredIndices[idx];
                      return _buildColorCodedLineCard(context, lineIndex);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCanvas(BuildContext context) {
    final type = context.type;
    return Center(
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppPalette.surfaceContainerLowest,
            borderRadius: context.radii.xlBorder,
            border: Border.all(
              color: AppPalette.a(AppPalette.primaryContainer, 0.28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.primaryContainer, 0.14),
                  borderRadius: context.radii.xlBorder,
                  border: Border.all(
                    color: AppPalette.a(AppPalette.primaryContainer, 0.45),
                  ),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.crop_free,
                  size: 28,
                  color: AppPalette.primaryContainer,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'BOM Canvas Ready for Drafting',
                style: type.sans16.copyWith(
                  color: AppPalette.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Launch the Interactive Drafting Modal for real-time 2D CAD physics & edge machining, or seed a quick template below.',
                textAlign: TextAlign.center,
                style: type.sans12.copyWith(color: AppPalette.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              NeonButton(
                label: AppLocalizations.of(context).salesLaunchDraftingModal,
                icon: Icons.add_box_outlined,
                variant: NeonButtonVariant.primary,
                onPressed: _showAddLineModal,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _quickSeedChip(
                    'CUT_GLASS2D',
                    '+ 2D Glass Panel',
                    AppPalette.primaryContainer,
                  ),
                  _quickSeedChip(
                    'CUT_ACP2D',
                    '+ 2D ACP Cassette',
                    AppPalette.secondary,
                  ),
                  _quickSeedChip(
                    'PROFILE1D',
                    '+ 1D Extrusion',
                    AppPalette.statusReserved,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickSeedChip(String lineType, String label, Color accent) {
    return InkWell(
      onTap: () => _quickSeedLine(lineType),
      borderRadius: context.radii.lgBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppPalette.a(accent, 0.12),
          borderRadius: context.radii.lgBorder,
          border: Border.all(color: AppPalette.a(accent, 0.35)),
        ),
        child: Text(
          label,
          style: context.type.mono10.copyWith(
            color: accent,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildColorCodedLineCard(BuildContext context, int i) {
    final type = context.type;
    final line = _lines[i];
    final lineType = line['line_type']?.toString() ?? 'STOCK_ITEM';
    final accent = _typeAccent(lineType);
    final qty = (line['quantity'] as int?) ?? 1;
    final subtotal = _lineSubtotal(line);
    final is2d = lineType == 'CUT_GLASS2D' || lineType == 'CUT_ACP2D';
    final w = (line['width_mm'] as num?)?.toDouble() ?? 0;
    final h = (line['height_mm'] as num?)?.toDouble() ?? 0;
    final len = (line['length_mm'] as num?)?.toDouble() ?? 0;
    final areaSqm = (w * h * qty) / 1000000.0;

    return Container(
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        borderRadius: context.radii.lgBorder,
        border: Border.all(color: AppPalette.a(accent, 0.35)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(4),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppPalette.a(accent, 0.14),
                        borderRadius: context.radii.lgBorder,
                        border: Border.all(color: AppPalette.a(accent, 0.4)),
                      ),
                      alignment: Alignment.center,
                      child: Icon(_typeIcon(lineType), size: 20, color: accent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppPalette.a(accent, 0.16),
                                  borderRadius: context.radii.defaultBorder,
                                ),
                                child: Text(
                                  _typeShortLabel(lineType),
                                  style: type.mono9Bold.copyWith(color: accent),
                                ),
                              ),
                              Text(
                                line['item_code']?.toString() ?? 'ITEM',
                                style: type.mono11Bold.copyWith(
                                  color: AppPalette.onSurface,
                                ),
                              ),
                              if (line['rotatable'] == true)
                                Text(
                                  '↻ 90°',
                                  style: type.mono10.copyWith(
                                    color: AppPalette.statusAvailable,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            line['description']?.toString() ?? '',
                            style: type.sans13.copyWith(
                              color: AppPalette.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            is2d
                                ? '${w.toInt()} × ${h.toInt()} mm • ${areaSqm.toStringAsFixed(2)} m² • \$${line['unit_price']}/m²'
                                : lineType == 'PROFILE1D'
                                    ? '${len.toInt()} mm length • \$${line['unit_price']}/m'
                                    : 'Unit Rate: \$${line['unit_price']}',
                            style: type.mono10.copyWith(
                              color: AppPalette.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Inline Qty Stepper + Subtotal + Actions
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppPalette.surfaceContainerHigh,
                            borderRadius: context.radii.lgBorder,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.remove, size: 15),
                                onPressed: qty > 1
                                    ? () => setState(
                                        () => _lines[i]['quantity'] = qty - 1)
                                    : null,
                              ),
                              Text(
                                '$qty',
                                style: type.mono12Bold.copyWith(
                                  color: AppPalette.onSurface,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.add, size: 15),
                                onPressed: () => setState(
                                    () => _lines[i]['quantity'] = qty + 1),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 84,
                          child: Text(
                            '\$${subtotal.toStringAsFixed(2)}',
                            textAlign: TextAlign.right,
                            style: type.mono12Bold.copyWith(color: accent),
                          ),
                        ),
                        IconButton(
                          tooltip:
                              AppLocalizations.of(context).salesEditLineTooltip,
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: AppPalette.primaryContainer,
                          ),
                          onPressed: () => _showEditLineModal(i),
                        ),
                        IconButton(
                          tooltip: AppLocalizations.of(context).salesDuplicateLine,
                          icon: const Icon(
                            Icons.content_copy,
                            size: 16,
                            color: AppPalette.outline,
                          ),
                          onPressed: () => setState(() => _lines
                              .add(Map<String, dynamic>.from(_lines[i]))),
                        ),
                        IconButton(
                          tooltip: AppLocalizations.of(context).salesRemoveLine,
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: AppPalette.statusOccupied,
                          ),
                          onPressed: () => setState(() => _lines.removeAt(i)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarginArcPainter extends CustomPainter {
  const _MarginArcPainter({required this.ratio, required this.color});
  final double ratio;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 4;
    final bgPaint = Paint()
      ..color = AppPalette.surfaceContainerHigh
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * ratio.clamp(0.0, 1.0),
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MarginArcPainter oldDelegate) =>
      oldDelegate.ratio != ratio || oldDelegate.color != color;
}
