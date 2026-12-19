import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/theme/app_blur.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Result returned by [showAddLineModal] containing the configured line item
/// payload plus a flag indicating whether the user clicked "Save & Add Next".
class AddLineModalResult {
  const AddLineModalResult({
    required this.line,
    this.addAnother = false,
  });

  final Map<String, dynamic> line;
  final bool addAnother;
}

/// Opens the Stitch-cloned `Sales Quotes — Interactive Drafting Lines Item Modal`
/// (`f5919714da6d46b7b13c42e1535908c3`).
Future<AddLineModalResult?> showAddLineModal({
  required BuildContext context,
  required List<MaterialDto> materials,
  GlassAluApiClient? client,
  String? branchId,
  List<CatalogItemDto> catalogItems = const [],
  int initialIndex = 1,
  Map<String, dynamic>? initialLine,
}) {
  return showGeneralDialog<AddLineModalResult>(
    context: context,
    barrierDismissible: true,
    barrierLabel: AppLocalizations.of(context).salesDismissDraftingModal,
    barrierColor: AppPalette.a(AppPalette.obsidianBase, 0.78),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (ctx, _, __) => BackdropFilter(
      filter: ctx.blur.modal,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: _AddLineModalDialog(
            materials: materials,
            client: client,
            branchId: branchId,
            catalogItems: catalogItems,
            initialIndex: initialIndex,
            initialLine: initialLine,
          ),
        ),
      ),
    ),
  );
}

class _SubstratePreset {
  const _SubstratePreset({
    required this.code,
    required this.label,
    required this.fullTitle,
    required this.thicknessMm,
    required this.densityFactor,
    required this.baseRate,
    required this.bin,
    required this.sheetSpec,
    required this.availableSheets,
    required this.allocatedSheets,
    required this.isWarning,
  });

  final String code;
  final String label;
  final String fullTitle;
  final double thicknessMm;
  final double densityFactor;
  final double baseRate;
  final String bin;
  final String sheetSpec;
  final int availableSheets;
  final int allocatedSheets;
  final bool isWarning;
}

const List<_SubstratePreset> _kGlassPresets = [
  _SubstratePreset(
    code: 'GL-CLR-06MM',
    label: '6mm Clear Float',
    fullTitle:
        '6mm Clear Float Annealed (GL-CLR-06MM) // Stock Sheet 3210x2250mm',
    thicknessMm: 6.0,
    densityFactor: 2.50,
    baseRate: 42.00,
    bin: 'G-04',
    sheetSpec: '48 Jumbo Sheets (3210×2250mm) Available',
    availableSheets: 48,
    allocatedSheets: 12,
    isWarning: false,
  ),
  _SubstratePreset(
    code: 'GL-CLR-10MM',
    label: '10mm Toughened Clear',
    fullTitle:
        '10mm Clear Float Annealed (GL-CLR-10MM) // Stock Sheet 3210x2250mm',
    thicknessMm: 10.0,
    densityFactor: 2.50,
    baseRate: 64.00,
    bin: 'G-07',
    sheetSpec: '31 Jumbo Sheets (3210×2250mm) Available',
    availableSheets: 31,
    allocatedSheets: 8,
    isWarning: false,
  ),
  _SubstratePreset(
    code: 'GL-LAMI-0838',
    label: '8.38mm Laminated PVB',
    fullTitle:
        '8.38mm Clear Laminated Acoustic (GL-LAMI-0838) // Jumbo 3660x2440mm',
    thicknessMm: 8.38,
    densityFactor: 2.45,
    baseRate: 78.50,
    bin: 'L-02',
    sheetSpec: '22 Jumbo Sheets (3660×2440mm) Available',
    availableSheets: 22,
    allocatedSheets: 4,
    isWarning: false,
  ),
  _SubstratePreset(
    code: 'GL-LOWE-06MM',
    label: 'Low-E Neutral 70',
    fullTitle:
        '6mm Low-E Solar Control Coated (GL-LOWE-06MM) // Jumbo 3210x2250mm',
    thicknessMm: 6.0,
    densityFactor: 2.50,
    baseRate: 86.00,
    bin: 'S-11',
    sheetSpec: '14 Jumbo Sheets (3210×2250mm) Available',
    availableSheets: 14,
    allocatedSheets: 9,
    isWarning: true,
  ),
];

class _AddLineModalDialog extends StatefulWidget {
  const _AddLineModalDialog({
    required this.materials,
    this.client,
    this.branchId,
    this.catalogItems = const [],
    required this.initialIndex,
    this.initialLine,
  });

  final List<MaterialDto> materials;
  final GlassAluApiClient? client;
  final String? branchId;
  final List<CatalogItemDto> catalogItems;
  final int initialIndex;
  final Map<String, dynamic>? initialLine;

  @override
  State<_AddLineModalDialog> createState() => _AddLineModalDialogState();
}

class _AddLineModalDialogState extends State<_AddLineModalDialog> {
  String _lineType = 'CUT_GLASS2D';
  int _glassSubTab = 0; // 0: Pane, 1: Notches, 2: Machining, 3: Remnant
  String _selectedPresetCode = _kGlassPresets.first.code;
  String? _materialId;
  String? _catalogItemId;
  String? _remnantId;
  String? _priceVersionId;
  SalesPriceVersionDto? _activePriceVersion;

  late final TextEditingController _tagCtrl;
  final TextEditingController _locationCtrl =
      TextEditingController(text: 'Tower B Vision East Facade');
  final TextEditingController _descCtrl =
      TextEditingController(text: '6mm Clear Float Annealed');
  final TextEditingController _widthCtrl = TextEditingController(text: '1180');
  final TextEditingController _heightCtrl = TextEditingController(text: '1480');
  final TextEditingController _lengthCtrl = TextEditingController(text: '2400');
  final TextEditingController _qtyCtrl = TextEditingController(text: '4');
  final TextEditingController _rateCtrl = TextEditingController(text: '62.50');
  final TextEditingController _discountCtrl =
      TextEditingController(text: '0.0');

  bool _rotatable = true;
  bool _rateUnlocked = false;
  bool _edgeFlatPolish = true;
  bool _edgeCornerEased = true;
  bool _edgeSafetySeam = false;
  bool _edgeCncNotch = false;
  String _machiningProfile = 'Standard Flat Polish (All 4 Edges)';
  final List<String> _customFeatures = [];

  @override
  void initState() {
    super.initState();
    _tagCtrl = TextEditingController(text: 'PANE-A${widget.initialIndex}');
    if (widget.materials.isNotEmpty) {
      _materialId = widget.materials.first.id;
    }
    if (widget.initialLine != null) {
      _initFromLine(widget.initialLine!);
    } else {
      _recomputeRate();
    }
    _lookupActivePrice();
  }

  void _initFromLine(Map<String, dynamic> line) {
    final lineType = line['line_type']?.toString();
    if (lineType != null && lineType.isNotEmpty) {
      _lineType = lineType;
    }
    final matId = line['material_id']?.toString();
    if (matId != null && widget.materials.any((m) => m.id == matId)) {
      _materialId = matId;
    } else if (matId == null && widget.initialLine != null) {
      _materialId = null;
    }
    final catId = line['catalog_item_id']?.toString();
    if (catId != null &&
        widget.catalogItems.any(
          (c) =>
              c.id == catId &&
              (_materialId == null || c.materialId == _materialId),
        )) {
      _catalogItemId = catId;
    }
    _remnantId = line['remnant_id']?.toString();
    _priceVersionId = line['price_version_id']?.toString();

    final itemCode = line['item_code']?.toString();
    if (itemCode != null && itemCode.isNotEmpty) {
      _tagCtrl.text = itemCode;
    }

    var desc = line['description']?.toString() ?? '';
    var loc = '';
    final rawSpecs = line['specs_json']?.toString();
    if (rawSpecs != null && rawSpecs.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawSpecs);
        if (decoded is Map<String, dynamic>) {
          loc = decoded['location']?.toString() ?? '';
          if (loc.isNotEmpty && desc.endsWith(' — $loc')) {
            desc = desc.substring(0, desc.length - (' — $loc').length);
          }
          final mp = decoded['machining_profile']?.toString();
          if (mp != null && mp.isNotEmpty) _machiningProfile = mp;
          if (decoded['edge_flat_polish'] is bool) {
            _edgeFlatPolish = decoded['edge_flat_polish'] as bool;
          }
          if (decoded['edge_corner_eased'] is bool) {
            _edgeCornerEased = decoded['edge_corner_eased'] as bool;
          }
          if (decoded['edge_safety_seam'] is bool) {
            _edgeSafetySeam = decoded['edge_safety_seam'] as bool;
          }
          if (decoded['edge_cnc_notch'] is bool) {
            _edgeCncNotch = decoded['edge_cnc_notch'] as bool;
          }
          final feats = decoded['custom_features'];
          if (feats is List) {
            _customFeatures
              ..clear()
              ..addAll(feats.map((e) => e.toString()));
          }
        }
      } catch (_) {}
    }
    _locationCtrl.text = loc;
    if (desc.isNotEmpty) {
      _descCtrl.text = desc;
    }

    final w = (line['width_mm'] as num?)?.toDouble();
    final h = (line['height_mm'] as num?)?.toDouble();
    final len = (line['length_mm'] as num?)?.toDouble();
    if (w != null && w > 0) _widthCtrl.text = _fmtDim(w);
    if (h != null && h > 0) _heightCtrl.text = _fmtDim(h);
    if (len != null && len > 0) _lengthCtrl.text = _fmtDim(len);

    final qty = (line['quantity'] as num?)?.toInt();
    if (qty != null && qty > 0) _qtyCtrl.text = '$qty';

    final disc = (line['manual_discount_pct'] as num?)?.toDouble();
    if (disc != null) _discountCtrl.text = disc.toStringAsFixed(1);

    if (line['rotatable'] is bool) {
      _rotatable = line['rotatable'] as bool;
    }

    final existingRate = (line['unit_sell_price_override'] as num?)?.toDouble() ??
        (line['unit_price'] as num?)?.toDouble();
    if (existingRate != null && existingRate > 0) {
      _rateUnlocked = true;
      _rateCtrl.text = existingRate.toStringAsFixed(2);
    } else {
      _recomputeRate();
    }
  }

  String _fmtDim(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  Future<void> _lookupActivePrice() async {
    final client = widget.client;
    if (client == null || (_materialId == null && _catalogItemId == null)) {
      return;
    }
    try {
      final resp = await client.salesCrm.getActivePriceVersion(
        branchId: widget.branchId,
        materialId: _materialId,
        catalogItemId: _catalogItemId,
      );
      if (!mounted) return;
      final pv = resp.data;
      setState(() {
        _activePriceVersion = pv;
        _priceVersionId = pv.id;
        if (!_rateUnlocked && pv.unitSellPrice > 0) {
          _rateCtrl.text = pv.unitSellPrice.toStringAsFixed(2);
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _activePriceVersion = null;
        _priceVersionId = null;
      });
    }
  }

  @override
  void dispose() {
    _tagCtrl.dispose();
    _locationCtrl.dispose();
    _descCtrl.dispose();
    _widthCtrl.dispose();
    _heightCtrl.dispose();
    _lengthCtrl.dispose();
    _qtyCtrl.dispose();
    _rateCtrl.dispose();
    _discountCtrl.dispose();
    super.dispose();
  }

  _SubstratePreset get _activePreset => _kGlassPresets.firstWhere(
        (p) => p.code == _selectedPresetCode,
        orElse: () => _kGlassPresets.first,
      );

  bool get _is2d =>
      _lineType == 'CUT_GLASS2D' || _lineType == 'CUT_ACP2D';
  bool get _is1d => _lineType == 'PROFILE1D';

  double get _width => double.tryParse(_widthCtrl.text) ?? 0;
  double get _height => double.tryParse(_heightCtrl.text) ?? 0;
  double get _length => double.tryParse(_lengthCtrl.text) ?? 0;
  int get _qty => (int.tryParse(_qtyCtrl.text) ?? 1).clamp(1, 9999);
  double get _discountPct =>
      (double.tryParse(_discountCtrl.text) ?? 0).clamp(0.0, 90.0);

  double get _baseRate {
    if (_lineType == 'CUT_ACP2D') return 58.00;
    if (_lineType == 'PROFILE1D') return 24.00;
    if (_lineType == 'STOCK_ITEM') return 22.50;
    if (_lineType == 'FABRICATION_SERVICE') return 45.00;
    return _activePreset.baseRate;
  }

  double get _cncRate => _is2d ? 8.50 : 0.0;

  double get _finishingRate {
    if (_lineType != 'CUT_GLASS2D') return 0.0;
    double r = 0;
    if (_edgeFlatPolish) r += 7.50;
    if (_edgeCornerEased) r += 4.50;
    if (_edgeSafetySeam) r += 3.00;
    if (_edgeCncNotch) r += 14.00;
    return r;
  }

  void _recomputeRate() {
    if (_rateUnlocked) return;
    final total = _baseRate + _cncRate + _finishingRate;
    _rateCtrl.text = total.toStringAsFixed(2);
  }

  double get _effectiveRate => double.tryParse(_rateCtrl.text) ?? 0.0;

  double get _pieceAreaSqm => (_width * _height) / 1000000.0;
  double get _totalAreaSqm => _pieceAreaSqm * _qty;
  double get _linearEdgeM => (2 * (_width + _height) * _qty) / 1000.0;
  double get _weightKg =>
      _totalAreaSqm * _activePreset.thicknessMm * _activePreset.densityFactor;

  double get _subtotal {
    double gross;
    if (_is2d) {
      gross = _totalAreaSqm * _effectiveRate;
    } else if (_is1d) {
      gross = ((_length * _qty) / 1000.0) * _effectiveRate;
    } else {
      gross = _qty * _effectiveRate;
    }
    return gross * (1.0 - (_discountPct / 100.0));
  }

  double get _estimatedMarginPct {
    if (_effectiveRate <= 0) return 0;
    final estCost = _baseRate * 0.72 + _cncRate * 0.65 + _finishingRate * 0.55;
    final netSell = _effectiveRate * (1.0 - (_discountPct / 100.0));
    if (netSell <= 0) return 0;
    return ((netSell - estCost) / netSell * 100.0).clamp(-99.0, 99.0);
  }

  void _adjustField(TextEditingController ctrl, num delta, {num min = 1}) {
    final current = double.tryParse(ctrl.text) ?? 0;
    final next = (current + delta).clamp(min.toDouble(), 99999.0);
    setState(() {
      ctrl.text = ctrl == _qtyCtrl || delta is int && current % 1 == 0
          ? next.round().toString()
          : next.toStringAsFixed(0);
    });
  }

  void _selectPreset(_SubstratePreset preset) {
    setState(() {
      _selectedPresetCode = preset.code;
      _descCtrl.text = preset.label;
      if (preset.code == 'GL-LOWE-06MM') {
        _rotatable = false;
      }
      _recomputeRate();
    });
  }

  void _submit({required bool addAnother}) {
    final tag = _tagCtrl.text.trim();
    final loc = _locationCtrl.text.trim();
    final baseDesc = _descCtrl.text.trim().isNotEmpty
        ? _descCtrl.text.trim()
        : _activePreset.label;
    final fullDesc = loc.isNotEmpty ? '$baseDesc — $loc' : baseDesc;

    final specs = <String, dynamic>{
      'tag': tag,
      if (loc.isNotEmpty) 'location': loc,
      if (_lineType == 'CUT_GLASS2D') ...{
        'machining_profile': _machiningProfile,
        'edge_flat_polish': _edgeFlatPolish,
        'edge_corner_eased': _edgeCornerEased,
        'edge_safety_seam': _edgeSafetySeam,
        'edge_cnc_notch': _edgeCncNotch,
        if (_customFeatures.isNotEmpty) 'custom_features': _customFeatures,
      },
    };

    Navigator.pop(
      context,
      AddLineModalResult(
        addAnother: addAnother,
        line: {
          'item_code': tag.isNotEmpty ? tag : _selectedPresetCode,
          'line_type': _lineType,
          if (_materialId != null) 'material_id': _materialId,
          if (_catalogItemId != null) 'catalog_item_id': _catalogItemId,
          if (_remnantId != null) 'remnant_id': _remnantId,
          if (_priceVersionId != null) 'price_version_id': _priceVersionId,
          'description': fullDesc,
          if (_is2d) 'width_mm': _width,
          if (_is2d) 'height_mm': _height,
          if (_is1d) 'length_mm': _length,
          'quantity': _qty,
          'unit_price': _effectiveRate,
          'unit_sell_price_override': _effectiveRate,
          if (_discountPct > 0) 'manual_discount_pct': _discountPct,
          'rotatable': _rotatable,
          'specs_json': jsonEncode(specs),
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final modalW = (size.width - 32).clamp(340.0, 1140.0);
    final modalH = size.height * 0.90;
    final isWide = modalW >= 820;

    return Container(
      width: modalW,
      constraints: BoxConstraints(maxHeight: modalH),
      decoration: BoxDecoration(
        color: AppPalette.chromePanel,
        borderRadius: context.radii.xlBorder,
        border: Border.all(color: AppPalette.glassStroke),
        boxShadow: [
          ...context.shadows.xxl,
          BoxShadow(
            color: AppPalette.a(AppPalette.primaryContainer, 0.14),
            blurRadius: 32,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: _buildLeftColumn(context)),
                        const SizedBox(width: 20),
                        Expanded(flex: 5, child: _buildRightColumn(context)),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildLeftColumn(context),
                        const SizedBox(height: 16),
                        _buildRightColumn(context),
                      ],
                    ),
            ),
          ),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final type = context.type;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 12),
      decoration: const BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        border: Border(bottom: BorderSide(color: AppPalette.glassStroke)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.primaryContainer, 0.14),
                  borderRadius: context.radii.lgBorder,
                  border: Border.all(
                    color: AppPalette.a(AppPalette.primaryContainer, 0.45),
                  ),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.crop_free,
                  size: 18,
                  color: AppPalette.primaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Interactive Drafting Lines Item Modal',
                      style: type.sans16.copyWith(
                        color: AppPalette.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'SPEC ENGINE v4 // $_lineType',
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.surfaceContainerHigh, 0.8),
                  borderRadius: context.radii.lgBorder,
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppPalette.statusAvailable,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'DRAFTING_LINES_VALIDATOR',
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'RUNNING',
                      style: type.mono10.copyWith(
                        color: AppPalette.primaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: context.radii.lgBorder,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppPalette.surfaceContainerHigh,
                    borderRadius: context.radii.lgBorder,
                    border: Border.all(color: AppPalette.glassStroke),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.close,
                    size: 18,
                    color: AppPalette.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildPrimaryTab(
                  'CUT_GLASS2D',
                  '2D Cut Glass (CUT_GLASS2D)',
                  Icons.crop_free,
                ),
                const SizedBox(width: 6),
                _buildPrimaryTab(
                  'CUT_ACP2D',
                  '2D ACP Sheet (CUT_ACP2D)',
                  Icons.layers,
                ),
                const SizedBox(width: 6),
                _buildPrimaryTab(
                  'PROFILE1D',
                  '1D Extrusion (PROFILE1D)',
                  Icons.horizontal_rule,
                ),
                const SizedBox(width: 6),
                _buildPrimaryTab(
                  'STOCK_ITEM',
                  'Stock Item (STOCK_ITEM)',
                  Icons.inventory_2_outlined,
                ),
                const SizedBox(width: 6),
                _buildPrimaryTab(
                  'FABRICATION_SERVICE',
                  'Fab Service (FABRICATION_SERVICE)',
                  Icons.build_outlined,
                ),
              ],
            ),
          ),
          if (_lineType == 'CUT_GLASS2D') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppPalette.glassStroke),
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Text(
                      'SUB-MODE:',
                      style: type.mono10.copyWith(
                        color: AppPalette.outline,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(width: 10),
                    _buildSubTab(0, 'Standard Rectangular Pane',
                        Icons.aspect_ratio_outlined),
                    const SizedBox(width: 8),
                    _buildSubTab(1, 'Custom CNC Cutouts & Notches',
                        Icons.polyline_outlined),
                    const SizedBox(width: 8),
                    _buildSubTab(
                        2, 'Machining & Edge Bundle', Icons.tune_outlined),
                    const SizedBox(width: 8),
                    _buildSubTab(3, 'Stock & Remnant Allocation',
                        Icons.warehouse_outlined),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPrimaryTab(String value, String label, IconData icon) {
    final selected = _lineType == value;
    return InkWell(
      onTap: () {
        setState(() {
          _lineType = value;
          if (value == 'CUT_ACP2D') {
            _tagCtrl.text = 'CASSETTE-C04';
            _descCtrl.text = '4mm Alucobond Plus Metallic Charcoal';
            _widthCtrl.text = '1250';
            _heightCtrl.text = '2400';
          } else if (value == 'PROFILE1D') {
            _tagCtrl.text = 'EXT-U-CHANNEL';
            _descCtrl.text = 'Anodized Structural Aluminum';
            _lengthCtrl.text = '2400';
          } else if (value == 'STOCK_ITEM') {
            _tagCtrl.text = 'DOW-995';
            _descCtrl.text = 'Structural Silicone Glazing Sealant';
          } else if (value == 'FABRICATION_SERVICE') {
            _tagCtrl.text = 'FAB-CNC-01';
            _descCtrl.text = 'Custom CNC Edge Polishing & Drilling';
          } else {
            _tagCtrl.text = 'PANE-A${widget.initialIndex}';
            _descCtrl.text = _activePreset.label;
          }
          _recomputeRate();
        });
      },
      borderRadius: context.radii.lgBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppPalette.primaryContainer
              : AppPalette.surfaceContainer,
          borderRadius: context.radii.lgBorder,
          boxShadow: selected
              ? AppShadows.glow(AppPalette.primaryContainer, 12, opacity: 0.3)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected
                  ? AppPalette.onPrimaryContainer
                  : AppPalette.onSurfaceVariant,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: context.type.mono10.copyWith(
                color: selected
                    ? AppPalette.onPrimaryContainer
                    : AppPalette.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubTab(int idx, String label, IconData icon) {
    final selected = _glassSubTab == idx;
    return InkWell(
      onTap: () => setState(() => _glassSubTab = idx),
      borderRadius: context.radii.lgBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? AppPalette.surfaceContainerHigh
              : AppPalette.surfaceContainer,
          borderRadius: context.radii.lgBorder,
          border: Border.all(
            color: selected
                ? AppPalette.a(AppPalette.primaryContainer, 0.4)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? AppPalette.primary
                  : AppPalette.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: context.type.mono10.copyWith(
                color: selected
                    ? AppPalette.primary
                    : AppPalette.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_lineType == 'CUT_GLASS2D') ...[
          _buildPresetsCard(context),
          const SizedBox(height: 14),
        ],
        _buildMaterialCard(context),
        const SizedBox(height: 14),
        if (_lineType == 'CUT_GLASS2D' && _glassSubTab == 1)
          _buildNotchesSubview(context)
        else if (_lineType == 'CUT_GLASS2D' && _glassSubTab == 2)
          _buildMachiningSubview(context)
        else if (_lineType == 'CUT_GLASS2D' && _glassSubTab == 3)
          _buildRemnantSubview(context)
        else
          _buildGeometryCard(context),
      ],
    );
  }

  Widget _buildPresetsCard(BuildContext context) {
    final type = context.type;
    final preset = _activePreset;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.a(AppPalette.surfaceContainerLow, 0.75),
        borderRadius: context.radii.xlBorder,
        border: Border.all(color: AppPalette.surfaceContainerHigh),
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
                    Icons.filter_vintage,
                    size: 14,
                    color: AppPalette.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'QUICK SUBSTRATE PRESETS',
                    style: type.mono10.copyWith(
                      color: AppPalette.onSurfaceVariant,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              Text(
                '${preset.thicknessMm.toStringAsFixed(1)}mm • ${preset.densityFactor.toStringAsFixed(2)} kg/m²/mm',
                style: type.mono10.copyWith(color: AppPalette.outline),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in _kGlassPresets)
                InkWell(
                  onTap: () => _selectPreset(p),
                  borderRadius: context.radii.lgBorder,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: _selectedPresetCode == p.code
                          ? AppPalette.a(AppPalette.primary, 0.16)
                          : AppPalette.surfaceContainerHigh,
                      borderRadius: context.radii.lgBorder,
                      border: Border.all(
                        color: _selectedPresetCode == p.code
                            ? AppPalette.a(AppPalette.primary, 0.45)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: p.isWarning
                                ? AppPalette.statusWarning
                                : AppPalette.statusAvailable,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          p.label,
                          style: type.mono10.copyWith(
                            color: _selectedPresetCode == p.code
                                ? AppPalette.primary
                                : AppPalette.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialCard(BuildContext context) {
    final type = context.type;
    final preset = _activePreset;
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
                      Icons.category_outlined,
                      size: 16,
                      color: AppPalette.primary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'MATERIAL SPECIFICATION & WAREHOUSE TELEMETRY',
                        overflow: TextOverflow.ellipsis,
                        style: type.mono10.copyWith(
                          color: AppPalette.primary,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerHigh,
                  borderRadius: context.radii.lgBorder,
                ),
                child: Text(
                  'STOCK VERIFIED',
                  style: type.mono10.copyWith(
                    color: AppPalette.statusAvailable,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'FABRICATOR SUBSTRATE',
            style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          if (widget.materials.isNotEmpty)
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: widget.materials.any((m) => m.id == _materialId)
                  ? _materialId
                  : null,
              dropdownColor: AppPalette.surfaceContainerHigh,
              decoration: const InputDecoration(
                filled: true,
                fillColor: AppPalette.surfaceContainerHigh,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              items: widget.materials
                  .map(
                    (m) => DropdownMenuItem(
                      value: m.id,
                      child: Text(
                        '${m.name} (${m.code}) // ${m.thicknessMm?.toStringAsFixed(1) ?? '-'}mm • ${m.stockUnitType}',
                        overflow: TextOverflow.ellipsis,
                        style: type.sans12.copyWith(color: AppPalette.onSurface),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                setState(() {
                  _materialId = v;
                  _catalogItemId = null;
                  final found =
                      widget.materials.where((m) => m.id == v).firstOrNull;
                  if (found != null) {
                    _descCtrl.text = found.name;
                  }
                });
                _lookupActivePrice();
              },
            )
          else
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _selectedPresetCode,
              dropdownColor: AppPalette.surfaceContainerHigh,
              decoration: const InputDecoration(
                filled: true,
                fillColor: AppPalette.surfaceContainerHigh,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              items: _kGlassPresets
                  .map(
                    (p) => DropdownMenuItem(
                      value: p.code,
                      child: Text(
                        p.fullTitle,
                        overflow: TextOverflow.ellipsis,
                        style: type.sans12.copyWith(color: AppPalette.onSurface),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                final p = _kGlassPresets.firstWhere((e) => e.code == v);
                _selectPreset(p);
              },
            ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppPalette.surfaceContainerLowest,
              borderRadius: context.radii.lgBorder,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.inventory_outlined,
                  size: 16,
                  color: AppPalette.statusAvailable,
                ),
                const SizedBox(width: 8),
                Text(
                  'BIN: ${preset.bin}',
                  style: type.mono10.copyWith(
                    color: AppPalette.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Text('|', style: type.mono10.copyWith(color: AppPalette.outline)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    preset.sheetSpec,
                    style: type.mono10.copyWith(color: AppPalette.primary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  'Allocated: ${preset.allocatedSheets}',
                  style: type.mono10.copyWith(
                    color: AppPalette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TAG / PANE IDENTIFIER',
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _tagCtrl,
                      onChanged: (_) => setState(() {}),
                      style: type.mono12.copyWith(color: AppPalette.primary),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppPalette.surfaceContainerHigh,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.tag, size: 16),
                          onPressed: () {
                            setState(() {
                              _tagCtrl.text =
                                  'PANE-A${widget.initialIndex + 1}';
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ARCHITECTURAL LOCATION / ELEVATION',
                      style: type.mono10.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _locationCtrl,
                      style: type.sans12.copyWith(color: AppPalette.onSurface),
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: AppPalette.surfaceContainerHigh,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGeometryCard(BuildContext context) {
    final type = context.type;
    final preset = _activePreset;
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
                      Icons.straighten_outlined,
                      size: 16,
                      color: AppPalette.primary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _is2d
                            ? 'X / Y GEOMETRY & QUANTITY STEPPERS'
                            : 'LINE SPECIFICATION & QUANTITY',
                        overflow: TextOverflow.ellipsis,
                        style: type.mono10.copyWith(
                          color: AppPalette.primary,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerHigh,
                  borderRadius: context.radii.lgBorder,
                ),
                child: Text(
                  '${preset.thicknessMm.toStringAsFixed(1)}mm (±0.2mm TOLERANCE)',
                  style: type.mono10.copyWith(color: AppPalette.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_is2d)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildDimensionStepper(
                    context,
                    label: AppLocalizations.of(context).salesWidthXAxis,
                    unit: 'mm',
                    ctrl: _widthCtrl,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDimensionStepper(
                    context,
                    label: AppLocalizations.of(context).salesHeightYAxis,
                    unit: 'mm',
                    ctrl: _heightCtrl,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildQuantityStepper(context)),
              ],
            )
          else if (_is1d)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _buildDimensionStepper(
                    context,
                    label: AppLocalizations.of(context).salesLengthMm,
                    unit: 'mm',
                    ctrl: _lengthCtrl,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildQuantityStepper(context)),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ITEM DESCRIPTION',
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _descCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          filled: true,
                          fillColor: AppPalette.surfaceContainerHigh,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildQuantityStepper(context)),
              ],
            ),
          if (widget.catalogItems.isNotEmpty) ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String?>(
              isExpanded: true,
              initialValue: widget.catalogItems.any(
                (c) =>
                    c.id == _catalogItemId &&
                    (_materialId == null || c.materialId == _materialId),
              )
                  ? _catalogItemId
                  : null,
              dropdownColor: AppPalette.surfaceContainerHigh,
              decoration: const InputDecoration(
                labelText: 'CATALOG ITEM SKU (OPTIONAL)',
                filled: true,
                fillColor: AppPalette.surfaceContainerHigh,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Any matching sheet/bar SKU'),
                ),
                ...widget.catalogItems
                    .where((c) => _materialId == null || c.materialId == _materialId)
                    .map(
                      (c) => DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text(
                          '${c.sku} — ${c.name}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
              ],
              onChanged: (v) {
                setState(() => _catalogItemId = v);
                _lookupActivePrice();
              },
            ),
          ],
          if (_activePriceVersion != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppPalette.a(AppPalette.statusAvailable, 0.12),
                borderRadius: context.radii.defaultBorder,
                border: Border.all(
                  color: AppPalette.a(AppPalette.statusAvailable, 0.35),
                ),
              ),
              child: Text(
                'Active Price v${_activePriceVersion!.versionNumber} (${_activePriceVersion!.status}): \$${_activePriceVersion!.unitSellPrice.toStringAsFixed(2)}',
                style: type.mono10Bold.copyWith(
                  color: AppPalette.statusAvailable,
                ),
              ),
            ),
          ],
          if (_lineType == 'CUT_GLASS2D') ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppPalette.surfaceContainer,
                borderRadius: context.radii.lgBorder,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.screen_rotation,
                            size: 16,
                            color: AppPalette.primaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'CNC 2D Nesting Solver Grain Heuristic',
                            style: type.sans12.copyWith(
                              color: AppPalette.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: _rotatable,
                        activeThumbColor: AppPalette.primaryContainer,
                        onChanged: (v) => setState(() => _rotatable = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _rotatable
                        ? '[ON] Allow 90° / 270° Grain Rotation during Nesting Optimization. Float neutral grain allows automatic rotation to minimize cullet drop scrap.'
                        : '[OFF] Grain locked at 0° orientation for directional coating or patterned glass.',
                    style: type.sans11.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 14,
                        color: AppPalette.statusWarning,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '(Disabled for patterned, directional satin, or directional low-E coated glass)',
                          style: type.mono10.copyWith(
                            color: AppPalette.outline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'EDGE MACHINING & FABRICATION BUNDLE',
              style: type.mono10.copyWith(
                color: AppPalette.onSurfaceVariant,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildEdgeChip(
                  'Flat Polish (All 4 Edges)',
                  _edgeFlatPolish,
                  () => setState(() {
                    _edgeFlatPolish = !_edgeFlatPolish;
                    _recomputeRate();
                  }),
                ),
                _buildEdgeChip(
                  'Corner Eased R5mm',
                  _edgeCornerEased,
                  () => setState(() {
                    _edgeCornerEased = !_edgeCornerEased;
                    _recomputeRate();
                  }),
                ),
                _buildEdgeChip(
                  'Safety Seamed Arris',
                  _edgeSafetySeam,
                  () => setState(() {
                    _edgeSafetySeam = !_edgeSafetySeam;
                    _recomputeRate();
                  }),
                ),
                _buildEdgeChip(
                  'CNC Cutout / Notch',
                  _edgeCncNotch,
                  () => setState(() {
                    _edgeCncNotch = !_edgeCncNotch;
                    _recomputeRate();
                  }),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDimensionStepper(
    BuildContext context, {
    required String label,
    required String unit,
    required TextEditingController ctrl,
  }) {
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
            ),
            Text(
              unit,
              style: type.mono10.copyWith(color: AppPalette.primaryContainer),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: AppPalette.surfaceContainerHigh,
            borderRadius: context.radii.lgBorder,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  style: type.mono16BoldTight.copyWith(
                    color: AppPalette.onSurface,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => _adjustField(ctrl, 10, min: 50),
                    child: Container(
                      width: 20,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceBright,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const Icon(
                        Icons.arrow_drop_up,
                        size: 14,
                        color: AppPalette.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  InkWell(
                    onTap: () => _adjustField(ctrl, -10, min: 50),
                    child: Container(
                      width: 20,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceBright,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const Icon(
                        Icons.arrow_drop_down,
                        size: 14,
                        color: AppPalette.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 4,
          children: [
            _nudgeBtn(ctrl, -1, '-1mm'),
            _nudgeBtn(ctrl, 1, '+1mm'),
            _nudgeBtn(ctrl, -50, '-50mm'),
            _nudgeBtn(ctrl, 50, '+50mm'),
          ],
        ),
      ],
    );
  }

  Widget _nudgeBtn(TextEditingController ctrl, int delta, String text) {
    return InkWell(
      onTap: () => _adjustField(ctrl, delta, min: 50),
      child: Text(
        text,
        style: context.type.mono10.copyWith(
          color: AppPalette.onSurfaceVariant,
          fontSize: 9.5,
        ),
      ),
    );
  }

  Widget _buildQuantityStepper(BuildContext context) {
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PIECE QUANTITY',
              style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
            ),
            Text(
              'UNITS',
              style: type.mono10.copyWith(color: AppPalette.secondaryFixedDim),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: AppPalette.surfaceContainerHigh,
            borderRadius: context.radii.lgBorder,
          ),
          child: Row(
            children: [
              InkWell(
                onTap: () => _adjustField(_qtyCtrl, -1, min: 1),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppPalette.surfaceBright,
                    borderRadius: context.radii.lgBorder,
                  ),
                  child: const Icon(Icons.remove, size: 15),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _qtyCtrl,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  style: type.mono16BoldTight.copyWith(
                    color: AppPalette.secondaryFixedDim,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              InkWell(
                onTap: () => _adjustField(_qtyCtrl, 1, min: 1),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppPalette.surfaceBright,
                    borderRadius: context.radii.lgBorder,
                  ),
                  child: const Icon(Icons.add, size: 15),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Center(
          child: Text(
            'BATCH RUN MULTIPLIER: 1X',
            style: type.mono10.copyWith(
              color: AppPalette.onSurfaceVariant,
              fontSize: 9.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEdgeChip(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: context.radii.lgBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? AppPalette.a(AppPalette.primaryContainer, 0.16)
              : AppPalette.surfaceContainerHigh,
          borderRadius: context.radii.lgBorder,
          border: Border.all(
            color: active
                ? AppPalette.a(AppPalette.primaryContainer, 0.45)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? Icons.check : Icons.add,
              size: 13,
              color: active
                  ? AppPalette.primaryContainer
                  : AppPalette.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: context.type.mono10.copyWith(
                color: active
                    ? AppPalette.primaryContainer
                    : AppPalette.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotchesSubview(BuildContext context) {
    final type = context.type;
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
              Text(
                'CNC CUTOUT & INTERNAL NOTCH CONFIGURATION',
                style: type.mono10.copyWith(
                  color: AppPalette.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'INTERMAC CNC TABLE 02',
                style: type.mono10.copyWith(color: AppPalette.secondaryFixedDim),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _featurePresetCard(
                'CORNER NOTCH',
                '+ \$35.00',
                'Square cut corner for curtain wall transoms.',
                () => setState(
                    () => _customFeatures.add('Corner Notch (100x100mm)')),
              ),
              _featurePresetCard(
                'HINGE CUTOUT',
                '+ \$48.00',
                'Dorma/CR Laurence architectural pivot cutout.',
                () => setState(
                    () => _customFeatures.add('Ø50mm Shower Hinge Hole')),
              ),
              _featurePresetCard(
                'INTERNAL SLOT',
                '+ \$65.00',
                'Pass-through slot with internal flat polish.',
                () => setState(
                    () => _customFeatures.add('Internal Mail Slot 250x60mm')),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppPalette.surfaceContainerLowest,
              borderRadius: context.radii.lgBorder,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ACTIVE CUSTOM FEATURES IN QUEUE:',
                  style:
                      type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                Text(
                  '✓ Corner Eased R5mm (4 Corners) — INCLUDED IN BASE CNC',
                  style: type.mono10.copyWith(color: AppPalette.primary),
                ),
                for (final f in _customFeatures)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '+ $f',
                      style: type.mono10
                          .copyWith(color: AppPalette.statusAvailable),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _featurePresetCard(
      String title, String price, String desc, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: context.radii.lgBorder,
      child: Container(
        width: 190,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppPalette.surfaceContainer,
          borderRadius: context.radii.lgBorder,
          border: Border.all(color: AppPalette.surfaceContainerHigh),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: context.type.mono10.copyWith(
                      color: AppPalette.primary,
                      fontWeight: FontWeight.w700,
                    )),
                Text(price,
                    style: context.type.mono10
                        .copyWith(color: AppPalette.primary)),
              ],
            ),
            const SizedBox(height: 4),
            Text(desc,
                style: context.type.sans11
                    .copyWith(color: AppPalette.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _buildMachiningSubview(BuildContext context) {
    final type = context.type;
    const profiles = [
      ('FLAT POLISH', '\$7.50 / m', 'Standard Flat Polish (All 4 Edges)'),
      ('SAFETY ARRIS', '\$3.00 / m', 'Safety Arris / Clean Cut'),
      ('25mm BEVEL', '\$18.00 / m', '25mm Wide Bevel'),
      ('PENCIL ROUND', '\$11.20 / m', 'Bullnose Full Pencil'),
    ];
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
              Text(
                'BILATERAL EDGE MACHINE SPECIFIER',
                style: type.mono10.copyWith(
                  color: AppPalette.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'HIGH-SPEED LINE FEED',
                style: type.mono10.copyWith(color: AppPalette.statusAvailable),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in profiles)
                InkWell(
                  onTap: () => setState(() => _machiningProfile = p.$3),
                  borderRadius: context.radii.lgBorder,
                  child: Container(
                    width: 140,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceContainer,
                      borderRadius: context.radii.lgBorder,
                      border: Border.all(
                        color: _machiningProfile == p.$3
                            ? AppPalette.a(AppPalette.primary, 0.5)
                            : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.$1,
                            style: type.mono10.copyWith(
                              color: _machiningProfile == p.$3
                                  ? AppPalette.primary
                                  : AppPalette.onSurface,
                              fontWeight: FontWeight.w700,
                            )),
                        const SizedBox(height: 4),
                        Text(p.$2,
                            style: type.mono10
                                .copyWith(color: AppPalette.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppPalette.surfaceContainerLowest,
              borderRadius: context.radii.lgBorder,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Active Machine Pass: $_machiningProfile',
                  style: type.mono10.copyWith(color: AppPalette.primary),
                ),
                Text(
                  'SPINDLE RPM: 4,500',
                  style:
                      type.mono10.copyWith(color: AppPalette.statusAvailable),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemnantSubview(BuildContext context) {
    final type = context.type;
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
              Text(
                'WAREHOUSE REMNANT HARVEST ENGINE',
                style: type.mono10.copyWith(
                  color: AppPalette.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'RECOVERY INDEX: 94%',
                style: type.mono10.copyWith(color: AppPalette.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _remnantRow(
            'Remnant #REM-2026-881 (1400 × 1900 mm)',
            'Rack R-04 • Cut drop from Job #QT-498 • 2.66 m² available',
            () => setState(() {
              _widthCtrl.text = '1400';
              _heightCtrl.text = '1900';
            }),
          ),
          const SizedBox(height: 8),
          _remnantRow(
            'Remnant #REM-2026-752 (1250 × 1600 mm)',
            'Rack R-02 • Cut drop from Job #QT-492 • 2.00 m² available',
            () => setState(() {
              _widthCtrl.text = '1250';
              _heightCtrl.text = '1600';
            }),
          ),
        ],
      ),
    );
  }

  Widget _remnantRow(String title, String subtitle, VoidCallback onHarvest) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainer,
        borderRadius: context.radii.lgBorder,
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: context.type.mono11.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w600,
                    )),
                Text(subtitle,
                    style: context.type.mono10
                        .copyWith(color: AppPalette.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onHarvest,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppPalette.primaryContainer,
              foregroundColor: AppPalette.onPrimaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: const Text('Harvest Remnant'),
          ),
        ],
      ),
    );
  }

  Widget _buildRightColumn(BuildContext context) {
    final type = context.type;
    final preset = _activePreset;
    final marginPct = _estimatedMarginPct;
    final marginHealthy = marginPct >= 25.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 2D CAD Aspect Schematic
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
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.view_in_ar_outlined,
                          size: 16,
                          color: AppPalette.primary,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '2D CAD ASPECT SCHEMATIC',
                            overflow: TextOverflow.ellipsis,
                            style: type.mono10.copyWith(
                              color: AppPalette.primary,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceContainerHigh,
                      borderRadius: context.radii.lgBorder,
                    ),
                    child: Text(
                      _rotatable ? '↻ 90° PERMITTED' : 'LOCKED 0°',
                      style: type.mono10.copyWith(
                        color: _rotatable
                            ? AppPalette.primary
                            : AppPalette.statusWarning,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerLowest,
                  borderRadius: context.radii.lgBorder,
                ),
                child: CustomPaint(
                  painter: _CadSchematicPainter(
                    widthMm: _width,
                    heightMm: _height,
                    tag: _tagCtrl.text.trim().isEmpty
                        ? 'PANE-A1'
                        : _tagCtrl.text.trim(),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Real-Time Material Physics & Formulas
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
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calculate_outlined,
                          size: 16,
                          color: AppPalette.primary,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'REAL-TIME MATERIAL PHYSICS & FORMULAS',
                            overflow: TextOverflow.ellipsis,
                            style: type.mono10.copyWith(
                              color: AppPalette.primary,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppPalette.statusAvailable,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'LATENCY <1ms',
                        style: type.mono10
                            .copyWith(color: AppPalette.statusAvailable),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _physicsTile(
                      context,
                      eyebrow: 'PIECE AREA',
                      value: '${_pieceAreaSqm.toStringAsFixed(3)} m²',
                      formula:
                          '(${_width.toInt()} × ${_height.toInt()}) ÷ 10⁶',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _physicsTile(
                      context,
                      eyebrow: 'TOTAL LINE AREA',
                      value: '${_totalAreaSqm.toStringAsFixed(3)} m²',
                      formula:
                          '${_pieceAreaSqm.toStringAsFixed(4)} m² × $_qty pcs',
                      highlighted: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _physicsTile(
                      context,
                      eyebrow: 'LINEAR POLISH EDGE',
                      value: '${_linearEdgeM.toStringAsFixed(3)} m',
                      formula: '2 × (W+H) × $_qty pcs',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _physicsTile(
                      context,
                      eyebrow: 'CALCULATED WEIGHT',
                      value: '${_weightKg.toStringAsFixed(2)} kg',
                      formula:
                          '${_totalAreaSqm.toStringAsFixed(3)}m² × ${preset.thicknessMm.toStringAsFixed(0)}mm × ${preset.densityFactor.toStringAsFixed(1)}kg',
                      valueColor: AppPalette.secondaryFixedDim,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.surfaceContainerLowest, 0.85),
                  borderRadius: context.radii.lgBorder,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _rateRow(
                      context,
                      'BASE MATERIAL RATE (${preset.thicknessMm.toStringAsFixed(0)}mm):',
                      '\$${_baseRate.toStringAsFixed(2)} / m²',
                    ),
                    const SizedBox(height: 4),
                    _rateRow(
                      context,
                      'CNC CUTTING & KERF DROP:',
                      '\$${_cncRate.toStringAsFixed(2)} / m²',
                    ),
                    const SizedBox(height: 4),
                    _rateRow(
                      context,
                      'EDGE FINISHING & CORNER RADII:',
                      '\$${_finishingRate.toStringAsFixed(2)} / m²',
                    ),
                    const Divider(
                      height: 18,
                      color: AppPalette.surfaceContainerHigh,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'EFFECTIVE UNIT RATE',
                                style: type.mono10.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 5),
                              TextField(
                                controller: _rateCtrl,
                                readOnly: !_rateUnlocked,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                                style: type.mono12.copyWith(
                                  color: AppPalette.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppPalette.surfaceContainerHigh,
                                  prefixText: '\$ ',
                                  isDense: true,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _rateUnlocked
                                          ? Icons.lock_open
                                          : Icons.lock_outline,
                                      size: 15,
                                    ),
                                    onPressed: () => setState(
                                        () => _rateUnlocked = !_rateUnlocked),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DISCOUNT %',
                                style: type.mono10.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 5),
                              TextField(
                                controller: _discountCtrl,
                                textAlign: TextAlign.center,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                                style: type.mono12.copyWith(
                                  color: AppPalette.onSurface,
                                ),
                                decoration: const InputDecoration(
                                  filled: true,
                                  fillColor: AppPalette.surfaceContainerHigh,
                                  suffixText: '%',
                                  isDense: true,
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
                        color: AppPalette.surfaceContainer,
                        borderRadius: context.radii.lgBorder,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'LINE QUOTE SUBTOTAL',
                                style: type.mono10.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppPalette.a(
                                        marginHealthy
                                            ? AppPalette.statusAvailable
                                            : AppPalette.statusWarning,
                                        0.2,
                                      ),
                                      borderRadius: context.radii.defaultBorder,
                                    ),
                                    child: Text(
                                      '${marginPct.toStringAsFixed(1)}% GM',
                                      style: type.mono10.copyWith(
                                        color: marginHealthy
                                            ? AppPalette.statusAvailable
                                            : AppPalette.statusWarning,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '>25% FLOOR',
                                    style: type.mono10
                                        .copyWith(color: AppPalette.outline),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '\$${_subtotal.toStringAsFixed(2)}',
                                style: type.mono16BoldTight.copyWith(
                                  color: AppPalette.primaryContainer,
                                  fontSize: 22,
                                ),
                              ),
                              Text(
                                'EXCL. SALES TAX',
                                style: type.mono10.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _physicsTile(
    BuildContext context, {
    required String eyebrow,
    required String value,
    required String formula,
    bool highlighted = false,
    Color? valueColor,
  }) {
    final type = context.type;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlighted
            ? AppPalette.a(AppPalette.primaryContainer, 0.14)
            : AppPalette.surfaceContainer,
        borderRadius: context.radii.lgBorder,
        boxShadow: highlighted
            ? AppShadows.glow(AppPalette.primaryContainer, 12, opacity: 0.15)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: type.mono10.copyWith(
              color: highlighted
                  ? AppPalette.primary
                  : AppPalette.onSurfaceVariant,
              fontWeight: highlighted ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: type.mono16BoldTight.copyWith(
              color: valueColor ??
                  (highlighted ? AppPalette.primary : AppPalette.onSurface),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            formula,
            style: type.mono10.copyWith(
              color: AppPalette.outline,
              fontSize: 9.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rateRow(BuildContext context, String label, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: context.type.mono10.copyWith(
              color: AppPalette.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          val,
          style: context.type.mono10.copyWith(
            color: AppPalette.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    final type = context.type;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        border: Border(top: BorderSide(color: AppPalette.glassStroke)),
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
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppPalette.statusAvailable,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Changes compute live in quote session',
                style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
              ),
              const SizedBox(width: 14),
              Text(
                'HEURISTIC ID: 2D-OPT-08',
                style: type.mono10.copyWith(color: AppPalette.primaryContainer),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, size: 15),
                label: Text(AppLocalizations.of(context).salesCancelEsc),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppPalette.onSurfaceVariant,
                  side: const BorderSide(color: AppPalette.glassStroke),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              if (widget.initialLine == null)
                OutlinedButton.icon(
                  onPressed: () => _submit(addAnother: true),
                  icon: const Icon(Icons.playlist_add, size: 16),
                  label: Text(AppLocalizations.of(context).salesSaveAddNextLine),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppPalette.onSurface,
                    backgroundColor: AppPalette.surfaceContainerHigh,
                    side: const BorderSide(color: AppPalette.glassStroke),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: context.radii.lgBorder,
                  boxShadow: AppShadows.glow(
                    AppPalette.primaryContainer,
                    16,
                    opacity: 0.45,
                  ),
                ),
                child: ElevatedButton.icon(
                  onPressed: () => _submit(addAnother: false),
                  icon: const Icon(Icons.done_all, size: 16),
                  label: Text(
                    widget.initialLine != null
                        ? AppLocalizations.of(context).salesUpdateLineItem
                        : AppLocalizations.of(context).salesCommitLineToQuote,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppPalette.primaryContainer,
                    foregroundColor: AppPalette.onPrimaryContainer,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CadSchematicPainter extends CustomPainter {
  const _CadSchematicPainter({
    required this.widthMm,
    required this.heightMm,
    required this.tag,
  });

  final double widthMm;
  final double heightMm;
  final String tag;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppPalette.a(AppPalette.primary, 0.06)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 16) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 16) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final safeW = widthMm <= 0 ? 1000.0 : widthMm;
    final safeH = heightMm <= 0 ? 1000.0 : heightMm;
    final aspect = (safeW / safeH).clamp(0.4, 2.2);

    const maxRectH = 104.0;
    final maxRectW = size.width * 0.52;
    double rectW = maxRectH * aspect;
    double rectH = maxRectH;
    if (rectW > maxRectW) {
      rectW = maxRectW;
      rectH = rectW / aspect;
    }

    final rect = Rect.fromCenter(
      center: Offset(size.width * 0.46, size.height * 0.54),
      width: rectW,
      height: rectH,
    );

    final fillPaint = Paint()
      ..color = AppPalette.a(AppPalette.primary, 0.08)
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = AppPalette.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(5));
    canvas.drawRRect(rrect, fillPaint);
    canvas.drawRRect(rrect, strokePaint);

    // Subtle glass reflection diagonal
    final sheenPaint = Paint()
      ..color = AppPalette.a(AppPalette.primary, 0.16)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(rect.left + 10, rect.top + 10),
      Offset(rect.right - 12, rect.bottom - 12),
      sheenPaint,
    );

    // Corner R5 indicator dot
    canvas.drawCircle(
      Offset(rect.left + 6, rect.top + 6),
      3,
      Paint()..color = AppPalette.primaryContainer,
    );

    // Dimension lines
    final dimLinePaint = Paint()
      ..color = AppPalette.primary
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(rect.left, rect.top - 10),
      Offset(rect.right, rect.top - 10),
      dimLinePaint,
    );
    canvas.drawLine(
      Offset(rect.right + 12, rect.top),
      Offset(rect.right + 12, rect.bottom),
      dimLinePaint,
    );

    _drawText(
      canvas,
      '${safeW.toInt()} mm ↔',
      Offset(rect.center.dx, rect.top - 24),
      AppPalette.primary,
      10,
      center: true,
    );
    _drawText(
      canvas,
      '${safeH.toInt()} mm ↕',
      Offset(rect.right + 18, rect.center.dy - 6),
      AppPalette.primary,
      10,
    );
    _drawText(
      canvas,
      tag,
      Offset(rect.center.dx, rect.center.dy - 7),
      AppPalette.a(AppPalette.primary, 0.7),
      12,
      bold: true,
      center: true,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset pos,
    Color color,
    double fontSize, {
    bool bold = false,
    bool center = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          fontFamily: 'JetBrains Mono',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final offset = center ? Offset(pos.dx - tp.width / 2, pos.dy) : pos;
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _CadSchematicPainter oldDelegate) =>
      oldDelegate.widthMm != widthMm ||
      oldDelegate.heightMm != heightMm ||
      oldDelegate.tag != tag;
}
