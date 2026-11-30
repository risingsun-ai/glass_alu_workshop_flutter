class PartInputDto {
  final String partCode;
  final double widthMm;
  final double heightMm;
  final int quantity;
  final bool? rotatable;
  final double grindAllowanceWMm;
  final double grindAllowanceHMm;

  const PartInputDto({
    required this.partCode,
    required this.widthMm,
    required this.heightMm,
    required this.quantity,
    this.rotatable,
    this.grindAllowanceWMm = 0.0,
    this.grindAllowanceHMm = 0.0,
  });

  Map<String, dynamic> toJson() => {
        'part_code': partCode,
        'width_mm': widthMm,
        'height_mm': heightMm,
        'quantity': quantity,
        if (rotatable != null) 'rotatable': rotatable,
        'grind_allowance_w_mm': grindAllowanceWMm,
        'grind_allowance_h_mm': grindAllowanceHMm,
      };

  factory PartInputDto.fromJson(Map<String, dynamic> json) => PartInputDto(
        partCode: (json['part_code'] ?? '') as String,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        rotatable: json['rotatable'] as bool?,
        grindAllowanceWMm: (json['grind_allowance_w_mm'] as num?)?.toDouble() ?? 0.0,
        grindAllowanceHMm: (json['grind_allowance_h_mm'] as num?)?.toDouble() ?? 0.0,
      );
}

class CreateJobRequest {
  final String jobNumber;
  final String? customerName;
  final String materialId;
  final String? branchId;
  final int priority;
  final List<PartInputDto> parts;
  final double? kerfMm;
  final double? bMinMm;
  final double minReusableWidthMm;
  final double minReusableHeightMm;

  const CreateJobRequest({
    required this.jobNumber,
    this.customerName,
    required this.materialId,
    this.branchId,
    this.priority = 50,
    required this.parts,
    this.kerfMm,
    this.bMinMm,
    this.minReusableWidthMm = 300.0,
    this.minReusableHeightMm = 300.0,
  });

  Map<String, dynamic> toJson() => {
        'job_number': jobNumber,
        if (customerName != null) 'customer_name': customerName,
        'material_id': materialId,
        if (branchId != null) 'branch_id': branchId,
        'priority': priority,
        'parts': parts.map((p) => p.toJson()).toList(),
        if (kerfMm != null) 'kerf_mm': kerfMm,
        if (bMinMm != null) 'b_min_mm': bMinMm,
        'min_reusable_width_mm': minReusableWidthMm,
        'min_reusable_height_mm': minReusableHeightMm,
      };
}

class UpdateJobRequest {
  final String? customerName;
  final int? priority;
  const UpdateJobRequest({this.customerName, this.priority});

  Map<String, dynamic> toJson() => {
        if (customerName != null) 'customer_name': customerName,
        if (priority != null) 'priority': priority,
      };
}

class CuttingJobSummaryDto {
  final String id;
  final String jobNumber;
  final String? customerName;
  final String materialId;
  final String branchId;
  final String? salesOrderId;
  final String status;
  final int priority;
  final double totalSheetCost;
  final double totalReusableAreaM2;
  final double overallUtilizationPct;
  final String createdAt;

  const CuttingJobSummaryDto({
    required this.id,
    required this.jobNumber,
    this.customerName,
    required this.materialId,
    required this.branchId,
    this.salesOrderId,
    required this.status,
    required this.priority,
    required this.totalSheetCost,
    required this.totalReusableAreaM2,
    required this.overallUtilizationPct,
    required this.createdAt,
  });

  factory CuttingJobSummaryDto.fromJson(Map<String, dynamic> json) => CuttingJobSummaryDto(
        id: (json['id'] ?? json['job_id'] ?? '').toString(),
        jobNumber: (json['job_number'] ?? '') as String,
        customerName: json['customer_name'] as String?,
        materialId: (json['material_id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        salesOrderId: json['sales_order_id']?.toString(),
        status: (json['status'] ?? 'DRAFT') as String,
        priority: (json['priority'] as num?)?.toInt() ?? 50,
        totalSheetCost: (json['total_sheet_cost'] as num?)?.toDouble() ?? 0.0,
        totalReusableAreaM2: (json['total_reusable_area_m2'] as num?)?.toDouble() ?? 0.0,
        overallUtilizationPct: (json['overall_utilization_pct'] as num?)?.toDouble() ?? 0.0,
        createdAt: (json['created_at'] ?? '') as String,
      );
}

class OptimizeJobRequest {
  final String mode; // 'quote' or 'production'
  final int? scoreFeedrateMmMin;
  final double? wheelPressureBar;

  const OptimizeJobRequest({
    this.mode = 'production',
    this.scoreFeedrateMmMin,
    this.wheelPressureBar,
  });

  Map<String, dynamic> toJson() => {
        'mode': mode,
        if (scoreFeedrateMmMin != null || wheelPressureBar != null)
          'cnc_config': {
            if (scoreFeedrateMmMin != null) 'score_feedrate_mm_min': scoreFeedrateMmMin,
            if (wheelPressureBar != null) 'wheel_pressure_bar': wheelPressureBar,
          },
      };
}

class SheetPlanDto {
  final int sequenceNum;
  final String stockItemId;
  final String sheetSku;
  final bool isRemnant;
  final double rawWidthMm;
  final double rawHeightMm;
  final int rawWidthUnits;
  final int rawHeightUnits;
  final double utilizationPct;
  final double sheetCost;
  final List<Map<String, dynamic>> placedParts;
  final List<Map<String, dynamic>> cutLines;
  final List<Map<String, dynamic>> reusableOffcuts;
  final Map<String, dynamic> guillotineTreeJson;
  final String cncGcode;
  final String svgDiagram;
  final Map<String, dynamic> rawJson;

  const SheetPlanDto({
    required this.sequenceNum,
    required this.stockItemId,
    required this.sheetSku,
    required this.isRemnant,
    required this.rawWidthMm,
    required this.rawHeightMm,
    required this.rawWidthUnits,
    required this.rawHeightUnits,
    required this.utilizationPct,
    required this.sheetCost,
    required this.placedParts,
    required this.cutLines,
    required this.reusableOffcuts,
    required this.guillotineTreeJson,
    required this.cncGcode,
    required this.svgDiagram,
    required this.rawJson,
  });

  factory SheetPlanDto.fromJson(Map<String, dynamic> json) => SheetPlanDto(
        sequenceNum: (json['sequence_num'] as num?)?.toInt() ?? 1,
        stockItemId: (json['stock_item_id'] ?? '').toString(),
        sheetSku: (json['sheet_sku'] ?? '') as String,
        isRemnant: (json['is_remnant'] as bool?) ?? false,
        rawWidthMm: (json['raw_width_mm'] as num?)?.toDouble() ?? 0.0,
        rawHeightMm: (json['raw_height_mm'] as num?)?.toDouble() ?? 0.0,
        rawWidthUnits: (json['raw_width_units'] as num?)?.toInt() ?? 0,
        rawHeightUnits: (json['raw_height_units'] as num?)?.toInt() ?? 0,
        utilizationPct: (json['utilization_pct'] as num?)?.toDouble() ?? 0.0,
        sheetCost: (json['sheet_cost'] as num?)?.toDouble() ?? 0.0,
        placedParts: ((json['placed_parts'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(),
        cutLines: ((json['cut_lines'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(),
        reusableOffcuts: ((json['reusable_offcuts'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(),
        guillotineTreeJson: (json['guillotine_tree_json'] as Map<String, dynamic>?) ?? const {},
        cncGcode: (json['cnc_gcode'] ?? '') as String,
        svgDiagram: (json['svg_diagram'] ?? '') as String,
        rawJson: json,
      );

  Map<String, dynamic> toJson() => rawJson;
}

class OptimizeJobResponse {
  final String jobId;
  final String branchId;
  final int elapsedMs;
  final int generationsExecuted;
  final double totalSheetCost;
  final double overallUtilizationPct;
  final double totalReusableAreaM2;
  final List<String> unplacedPartIds;
  final List<SheetPlanDto> layouts;

  const OptimizeJobResponse({
    required this.jobId,
    required this.branchId,
    required this.elapsedMs,
    required this.generationsExecuted,
    required this.totalSheetCost,
    required this.overallUtilizationPct,
    required this.totalReusableAreaM2,
    required this.unplacedPartIds,
    required this.layouts,
  });

  factory OptimizeJobResponse.fromJson(Map<String, dynamic> json) => OptimizeJobResponse(
        jobId: (json['job_id'] ?? '').toString(),
        branchId: (json['branch_id'] ?? '').toString(),
        elapsedMs: (json['elapsed_ms'] as num?)?.toInt() ?? 0,
        generationsExecuted: (json['generations_executed'] as num?)?.toInt() ?? 0,
        totalSheetCost: (json['total_sheet_cost'] as num?)?.toDouble() ?? 0.0,
        overallUtilizationPct: (json['overall_utilization_pct'] as num?)?.toDouble() ?? 0.0,
        totalReusableAreaM2: (json['total_reusable_area_m2'] as num?)?.toDouble() ?? 0.0,
        unplacedPartIds: ((json['unplaced_part_ids'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        layouts: ((json['layouts'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SheetPlanDto.fromJson)
            .toList(),
      );
}

class PieceScanRequest {
  final String status; // 'CUT' or 'BROKEN_REMAKE'
  final String operatorId;
  final String? rackCartSlot;
  final String? breakageReason;

  const PieceScanRequest({
    required this.status,
    required this.operatorId,
    this.rackCartSlot,
    this.breakageReason,
  });

  Map<String, dynamic> toJson() => {
        'status': status,
        'operator_id': operatorId,
        if (rackCartSlot != null) 'rack_cart_slot': rackCartSlot,
        if (breakageReason != null) 'breakage_reason': breakageReason,
      };
}

class PieceScanReceipt {
  final String pieceBarcode;
  final String partCode;
  final String previousCutStatus;
  final String newCutStatus;
  final String jobId;
  final String jobNumber;
  final String jobStatus;
  final int jobPiecesCut;
  final int jobPiecesTotal;
  final Map<String, dynamic>? remakeJob;

  const PieceScanReceipt({
    required this.pieceBarcode,
    required this.partCode,
    required this.previousCutStatus,
    required this.newCutStatus,
    required this.jobId,
    required this.jobNumber,
    required this.jobStatus,
    required this.jobPiecesCut,
    required this.jobPiecesTotal,
    this.remakeJob,
  });

  factory PieceScanReceipt.fromJson(Map<String, dynamic> json) => PieceScanReceipt(
        pieceBarcode: (json['piece_barcode'] ?? '') as String,
        partCode: (json['part_code'] ?? '') as String,
        previousCutStatus: (json['previous_cut_status'] ?? '') as String,
        newCutStatus: (json['new_cut_status'] ?? '') as String,
        jobId: (json['job_id'] ?? '').toString(),
        jobNumber: (json['job_number'] ?? '') as String,
        jobStatus: (json['job_status'] ?? '') as String,
        jobPiecesCut: (json['job_pieces_cut'] as num?)?.toInt() ?? 0,
        jobPiecesTotal: (json['job_pieces_total'] as num?)?.toInt() ?? 0,
        remakeJob: json['remake_job'] as Map<String, dynamic>?,
      );
}
