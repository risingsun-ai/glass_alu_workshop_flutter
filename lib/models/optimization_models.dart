import 'dart:math' as math;

/// Fixed-point scale matching Rust backend (`100 units = 1.00 mm`)
const double kFixedPointScale = 100.0;

double unitsToMm(int units) => units / kFixedPointScale;

enum CutStage {
  stage1VerticalRip(1, 'Stage 1: Vertical Rip (X)', 0xFFFFAC1C),
  stage2HorizontalCrosscut(2, 'Stage 2: Horizontal Crosscut (Y)', 0xFF00F0FF),
  stage3VerticalSubcut(3, 'Stage 3: Vertical Subcut (Z)', 0xFF39FF14),
  stage4HorizontalTrim(4, 'Stage 4: Horizontal Trim (W)', 0xFF38BDF8);

  final int order;
  final String label;
  final int argbColor;
  const CutStage(this.order, this.label, this.argbColor);

  static CutStage fromApiString(String raw) {
    switch (raw) {
      case 'Stage1VerticalRip':
        return CutStage.stage1VerticalRip;
      case 'Stage2HorizontalCrosscut':
        return CutStage.stage2HorizontalCrosscut;
      case 'Stage3VerticalSubcut':
        return CutStage.stage3VerticalSubcut;
      case 'Stage4HorizontalTrim':
        return CutStage.stage4HorizontalTrim;
      default:
        return CutStage.stage1VerticalRip;
    }
  }
}

class PlacedPartModel {
  final String partId;
  final int xUnits;
  final int yUnits;
  final int widthUnits;
  final int heightUnits;
  final bool rotated;
  final int stage1StripIdx;
  final int stage2BlockIdx;

  PlacedPartModel({
    required this.partId,
    required this.xUnits,
    required this.yUnits,
    required this.widthUnits,
    required this.heightUnits,
    required this.rotated,
    required this.stage1StripIdx,
    required this.stage2BlockIdx,
  });

  double get xMm => unitsToMm(xUnits);
  double get yMm => unitsToMm(yUnits);
  double get widthMm => unitsToMm(widthUnits);
  double get heightMm => unitsToMm(heightUnits);

  factory PlacedPartModel.fromJson(Map<String, dynamic> json) {
    return PlacedPartModel(
      partId: json['part_id'] as String,
      xUnits: (json['x'] as num).toInt(),
      yUnits: (json['y'] as num).toInt(),
      widthUnits: (json['width'] as num).toInt(),
      heightUnits: (json['height'] as num).toInt(),
      rotated: json['rotated'] as bool? ?? false,
      stage1StripIdx: (json['stage1_strip_idx'] as num).toInt(),
      stage2BlockIdx: (json['stage2_block_idx'] as num).toInt(),
    );
  }
}

class CutLineModel {
  final CutStage stage;
  final int x1Units;
  final int y1Units;
  final int x2Units;
  final int y2Units;

  CutLineModel({
    required this.stage,
    required this.x1Units,
    required this.y1Units,
    required this.x2Units,
    required this.y2Units,
  });

  double get x1Mm => unitsToMm(x1Units);
  double get y1Mm => unitsToMm(y1Units);
  double get x2Mm => unitsToMm(x2Units);
  double get y2Mm => unitsToMm(y2Units);

  double get lengthMm {
    final dx = x2Mm - x1Mm;
    final dy = y2Mm - y1Mm;
    return math.sqrt(dx * dx + dy * dy);
  }

  factory CutLineModel.fromJson(Map<String, dynamic> json) {
    return CutLineModel(
      stage: CutStage.fromApiString(json['stage'] as String),
      x1Units: (json['x1'] as num).toInt(),
      y1Units: (json['y1'] as num).toInt(),
      x2Units: (json['x2'] as num).toInt(),
      y2Units: (json['y2'] as num).toInt(),
    );
  }
}

class ReusableOffcutModel {
  final int widthUnits;
  final int heightUnits;
  final int xUnits;
  final int yUnits;

  ReusableOffcutModel({
    required this.widthUnits,
    required this.heightUnits,
    required this.xUnits,
    required this.yUnits,
  });

  double get xMm => unitsToMm(xUnits);
  double get yMm => unitsToMm(yUnits);
  double get widthMm => unitsToMm(widthUnits);
  double get heightMm => unitsToMm(heightUnits);
  double get areaM2 => (widthMm * heightMm) / 1000000.0;

  factory ReusableOffcutModel.fromJson(Map<String, dynamic> json) {
    return ReusableOffcutModel(
      widthUnits: (json['width'] as num).toInt(),
      heightUnits: (json['height'] as num).toInt(),
      xUnits: (json['x'] as num).toInt(),
      yUnits: (json['y'] as num).toInt(),
    );
  }
}

class GuillotineStripNode {
  final int stripIndex;
  final List<GuillotineBlockNode> blocks;

  GuillotineStripNode({required this.stripIndex, required this.blocks});

  factory GuillotineStripNode.fromJson(Map<String, dynamic> json) {
    final rawBlocks = (json['blocks'] as List<dynamic>? ?? []);
    return GuillotineStripNode(
      stripIndex: (json['strip_index'] as num).toInt(),
      blocks: rawBlocks
          .map((b) => GuillotineBlockNode.fromJson(b as Map<String, dynamic>))
          .toList(),
    );
  }
}

class GuillotineBlockNode {
  final int blockIndex;
  final List<PlacedPartModel> items;

  GuillotineBlockNode({required this.blockIndex, required this.items});

  factory GuillotineBlockNode.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>? ?? []);
    return GuillotineBlockNode(
      blockIndex: (json['block_index'] as num).toInt(),
      items: rawItems.map((it) {
        final m = it as Map<String, dynamic>;
        return PlacedPartModel(
          partId: m['part_id'] as String,
          xUnits: (m['x'] as num).toInt(),
          yUnits: (m['y'] as num).toInt(),
          widthUnits: (m['width'] as num).toInt(),
          heightUnits: (m['height'] as num).toInt(),
          rotated: m['rotated'] as bool? ?? false,
          stage1StripIdx: 0,
          stage2BlockIdx: (json['block_index'] as num).toInt(),
        );
      }).toList(),
    );
  }
}

class SheetPlanModel {
  final int sequenceNum;
  final String? catalogItemId;
  final String? remnantId;
  final String sheetSku;
  final bool isRemnant;
  final double rawWidthMm;
  final double rawHeightMm;
  final int rawWidthUnits;
  final int rawHeightUnits;
  final double utilizationPct;
  final double sheetCost;
  final List<PlacedPartModel> placedParts;
  final List<CutLineModel> orderedCutLines;
  final List<ReusableOffcutModel> reusableOffcuts;
  final List<GuillotineStripNode> guillotineTree;
  final String cncGcode;

  String get sourceId => remnantId ?? catalogItemId ?? '';

  SheetPlanModel({
    required this.sequenceNum,
    this.catalogItemId,
    this.remnantId,
    required this.sheetSku,
    required this.isRemnant,
    required this.rawWidthMm,
    required this.rawHeightMm,
    required this.rawWidthUnits,
    required this.rawHeightUnits,
    required this.utilizationPct,
    required this.sheetCost,
    required this.placedParts,
    required this.orderedCutLines,
    required this.reusableOffcuts,
    required this.guillotineTree,
    required this.cncGcode,
  });

  factory SheetPlanModel.fromJson(Map<String, dynamic> json) {
    // Parse and sort cuts in strict Stage 1 -> 2 -> 3 -> 4 execution order
    final cuts = (json['cut_lines'] as List<dynamic>? ?? [])
        .map((c) => CutLineModel.fromJson(c as Map<String, dynamic>))
        .toList()
      ..sort((a, b) {
        final s = a.stage.order.compareTo(b.stage.order);
        if (s != 0) return s;
        if (a.x1Units != b.x1Units) return a.x1Units.compareTo(b.x1Units);
        return a.y1Units.compareTo(b.y1Units);
      });

    final treeJson = json['guillotine_tree_json'] as Map<String, dynamic>? ?? {};
    final strips = (treeJson['strips'] as List<dynamic>? ?? [])
        .map((s) => GuillotineStripNode.fromJson(s as Map<String, dynamic>))
        .toList();

    // Deliberately ignores `svg_diagram` — rendering natively on CAD Canvas
    return SheetPlanModel(
      sequenceNum: (json['sequence_num'] as num).toInt(),
      catalogItemId: json['catalog_item_id']?.toString(),
      remnantId: json['remnant_id']?.toString(),
      sheetSku: json['sheet_sku'] as String,
      isRemnant: json['is_remnant'] as bool? ?? false,
      rawWidthMm: (json['raw_width_mm'] as num).toDouble(),
      rawHeightMm: (json['raw_height_mm'] as num).toDouble(),
      rawWidthUnits: (json['raw_width_units'] as num).toInt(),
      rawHeightUnits: (json['raw_height_units'] as num).toInt(),
      utilizationPct: (json['utilization_pct'] as num).toDouble(),
      sheetCost: (json['sheet_cost'] as num).toDouble(),
      placedParts: (json['placed_parts'] as List<dynamic>? ?? [])
          .map((p) => PlacedPartModel.fromJson(p as Map<String, dynamic>))
          .toList(),
      orderedCutLines: cuts,
      reusableOffcuts: (json['reusable_offcuts'] as List<dynamic>? ?? [])
          .map((o) => ReusableOffcutModel.fromJson(o as Map<String, dynamic>))
          .toList(),
      guillotineTree: strips,
      cncGcode: json['cnc_gcode'] as String? ?? '',
    );
  }
}

class OptimizeJobResponseModel {
  final String jobId;
  final int elapsedMs;
  final int generationsExecuted;
  final double totalSheetCost;
  final double overallUtilizationPct;
  final double totalReusableAreaM2;
  final List<String> unplacedPartIds;
  final List<SheetPlanModel> layouts;

  OptimizeJobResponseModel({
    required this.jobId,
    required this.elapsedMs,
    required this.generationsExecuted,
    required this.totalSheetCost,
    required this.overallUtilizationPct,
    required this.totalReusableAreaM2,
    required this.unplacedPartIds,
    required this.layouts,
  });

  factory OptimizeJobResponseModel.fromJson(Map<String, dynamic> json) {
    return OptimizeJobResponseModel(
      jobId: json['job_id'] as String,
      elapsedMs: (json['elapsed_ms'] as num).toInt(),
      generationsExecuted: (json['generations_executed'] as num).toInt(),
      totalSheetCost: (json['total_sheet_cost'] as num).toDouble(),
      overallUtilizationPct: (json['overall_utilization_pct'] as num).toDouble(),
      totalReusableAreaM2: (json['total_reusable_area_m2'] as num).toDouble(),
      unplacedPartIds: (json['unplaced_part_ids'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      layouts: (json['layouts'] as List<dynamic>? ?? [])
          .map((l) => SheetPlanModel.fromJson(l as Map<String, dynamic>))
          .toList(),
    );
  }
}
