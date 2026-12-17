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
  final String materialCode;
  final String materialName;
  final String branchId;
  final String branchCode;
  final String branchName;
  final String? salesOrderId;
  final String? salesOrderNumber;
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
    this.materialCode = '',
    this.materialName = '',
    required this.branchId,
    this.branchCode = '',
    this.branchName = '',
    this.salesOrderId,
    this.salesOrderNumber,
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
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchCode: (json['branch_code'] ?? '') as String,
        branchName: (json['branch_name'] ?? '') as String,
        salesOrderId: json['sales_order_id']?.toString(),
        salesOrderNumber: json['sales_order_number'] as String?,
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
  final List<Map<String, dynamic>> placedParts;
  final List<Map<String, dynamic>> cutLines;
  final List<Map<String, dynamic>> reusableOffcuts;
  final Map<String, dynamic> guillotineTreeJson;
  final String cncGcode;
  final String svgDiagram;
  final Map<String, dynamic> rawJson;

  const SheetPlanDto({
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
    required this.cutLines,
    required this.reusableOffcuts,
    required this.guillotineTreeJson,
    required this.cncGcode,
    required this.svgDiagram,
    required this.rawJson,
  });

  factory SheetPlanDto.fromJson(Map<String, dynamic> json) => SheetPlanDto(
        sequenceNum: (json['sequence_num'] as num?)?.toInt() ?? 1,
        catalogItemId: json['catalog_item_id']?.toString(),
        remnantId: json['remnant_id']?.toString(),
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
  final String? rackCartSlot;
  final String? breakageReason;

  const PieceScanRequest({
    required this.status,
    this.rackCartSlot,
    this.breakageReason,
  });

  Map<String, dynamic> toJson() => {
        'status': status,
        if (rackCartSlot != null) 'rack_cart_slot': rackCartSlot,
        if (breakageReason != null) 'breakage_reason': breakageReason,
      };
}

class RemakeJobSummary {
  final String remakeJobId;
  final String remakeJobNumber;
  final String partCode;
  final double widthMm;
  final double heightMm;
  final int priority;

  const RemakeJobSummary({
    required this.remakeJobId,
    required this.remakeJobNumber,
    required this.partCode,
    required this.widthMm,
    required this.heightMm,
    required this.priority,
  });

  factory RemakeJobSummary.fromJson(Map<String, dynamic> json) => RemakeJobSummary(
        remakeJobId: (json['remake_job_id'] ?? '').toString(),
        remakeJobNumber: (json['remake_job_number'] ?? '') as String,
        partCode: (json['part_code'] ?? '') as String,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        priority: (json['priority'] as num?)?.toInt() ?? 0,
      );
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
  final RemakeJobSummary? remakeJob;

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
        remakeJob: json['remake_job'] is Map<String, dynamic>
            ? RemakeJobSummary.fromJson(json['remake_job'] as Map<String, dynamic>)
            : null,
      );
}

class HealthCheckDto {
  final String status;
  final String database;
  final String engine;

  const HealthCheckDto({
    required this.status,
    required this.database,
    required this.engine,
  });

  factory HealthCheckDto.fromJson(Map<String, dynamic> json) => HealthCheckDto(
        status: (json['status'] ?? '') as String,
        database: (json['database'] ?? '') as String,
        engine: (json['engine'] ?? '') as String,
      );
}

class CreateJobResponse {
  final String jobId;
  final String jobNumber;
  final String branchId;
  final String status;
  final int priority;
  final int totalPartPieces;
  final String? priceVersionId;

  const CreateJobResponse({
    required this.jobId,
    required this.jobNumber,
    required this.branchId,
    required this.status,
    required this.priority,
    required this.totalPartPieces,
    this.priceVersionId,
  });

  factory CreateJobResponse.fromJson(Map<String, dynamic> json) => CreateJobResponse(
        jobId: (json['job_id'] ?? '').toString(),
        jobNumber: (json['job_number'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        status: (json['status'] ?? 'DRAFT') as String,
        priority: (json['priority'] as num?)?.toInt() ?? 50,
        totalPartPieces: (json['total_part_pieces'] as num?)?.toInt() ?? 0,
        priceVersionId: json['price_version_id']?.toString(),
      );
}

class CuttingJobDetailDto {
  final String id;
  final String jobNumber;
  final String? customerName;
  final String materialId;
  final String materialCode;
  final String materialName;
  final String branchId;
  final String branchCode;
  final String branchName;
  final String? salesOrderId;
  final String? salesOrderNumber;
  final String? priceVersionId;
  final String status;
  final int priority;
  final double totalSheetCost;
  final double totalReusableAreaM2;
  final double overallUtilizationPct;
  final dynamic workshopConfigJson;
  final List<SheetPlanDto> layouts;
  final String createdAt;
  final String? reservedAt;
  final String? releasedAt;
  final String? completedAt;

  const CuttingJobDetailDto({
    required this.id,
    required this.jobNumber,
    this.customerName,
    required this.materialId,
    this.materialCode = '',
    this.materialName = '',
    required this.branchId,
    this.branchCode = '',
    this.branchName = '',
    this.salesOrderId,
    this.salesOrderNumber,
    this.priceVersionId,
    required this.status,
    required this.priority,
    required this.totalSheetCost,
    required this.totalReusableAreaM2,
    required this.overallUtilizationPct,
    this.workshopConfigJson,
    this.layouts = const [],
    required this.createdAt,
    this.reservedAt,
    this.releasedAt,
    this.completedAt,
  });

  factory CuttingJobDetailDto.fromJson(Map<String, dynamic> json) => CuttingJobDetailDto(
        id: (json['id'] ?? '').toString(),
        jobNumber: (json['job_number'] ?? '') as String,
        customerName: json['customer_name'] as String?,
        materialId: (json['material_id'] ?? '').toString(),
        materialCode: (json['material_code'] ?? '') as String,
        materialName: (json['material_name'] ?? '') as String,
        branchId: (json['branch_id'] ?? '').toString(),
        branchCode: (json['branch_code'] ?? '') as String,
        branchName: (json['branch_name'] ?? '') as String,
        salesOrderId: json['sales_order_id']?.toString(),
        salesOrderNumber: json['sales_order_number'] as String?,
        priceVersionId: json['price_version_id']?.toString(),
        status: (json['status'] ?? 'DRAFT') as String,
        priority: (json['priority'] as num?)?.toInt() ?? 50,
        totalSheetCost: (json['total_sheet_cost'] as num?)?.toDouble() ?? 0.0,
        totalReusableAreaM2: (json['total_reusable_area_m2'] as num?)?.toDouble() ?? 0.0,
        overallUtilizationPct: (json['overall_utilization_pct'] as num?)?.toDouble() ?? 0.0,
        workshopConfigJson: json['workshop_config_json'],
        layouts: ((json['layouts'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SheetPlanDto.fromJson)
            .toList(),
        createdAt: (json['created_at'] ?? '') as String,
        reservedAt: json['reserved_at'] as String?,
        releasedAt: json['released_at'] as String?,
        completedAt: json['completed_at'] as String?,
      );
}

class UpdatedCuttingJobDto {
  final String id;
  final String jobNumber;
  final String? customerName;
  final int priority;
  final String status;

  const UpdatedCuttingJobDto({
    required this.id,
    required this.jobNumber,
    this.customerName,
    required this.priority,
    required this.status,
  });

  factory UpdatedCuttingJobDto.fromJson(Map<String, dynamic> json) => UpdatedCuttingJobDto(
        id: (json['id'] ?? '').toString(),
        jobNumber: (json['job_number'] ?? '') as String,
        customerName: json['customer_name'] as String?,
        priority: (json['priority'] as num?)?.toInt() ?? 50,
        status: (json['status'] ?? '') as String,
      );
}

class DeletedJobDto {
  final String id;
  final bool deleted;

  const DeletedJobDto({required this.id, required this.deleted});

  factory DeletedJobDto.fromJson(Map<String, dynamic> json) => DeletedJobDto(
        id: (json['id'] ?? '').toString(),
        deleted: (json['deleted'] as bool?) ?? true,
      );
}

class ReserveJobRequest {
  final List<SheetPlanDto> approvedLayouts;
  const ReserveJobRequest({required this.approvedLayouts});

  Map<String, dynamic> toJson() => {
        'approved_layouts': approvedLayouts.map((e) => e.toJson()).toList(),
      };
}

class ReservedStockItemSummary {
  final String? catalogItemId;
  final String? remnantId;
  final String skuOrQr;
  final int reservedQuantity;
  final int totalQuantityReserved;
  final int remainingUnreserved;

  const ReservedStockItemSummary({
    this.catalogItemId,
    this.remnantId,
    required this.skuOrQr,
    required this.reservedQuantity,
    required this.totalQuantityReserved,
    required this.remainingUnreserved,
  });

  factory ReservedStockItemSummary.fromJson(Map<String, dynamic> json) => ReservedStockItemSummary(
        catalogItemId: json['catalog_item_id']?.toString(),
        remnantId: json['remnant_id']?.toString(),
        skuOrQr: (json['sku_or_qr'] ?? '') as String,
        reservedQuantity: (json['reserved_quantity'] as num?)?.toInt() ?? 0,
        totalQuantityReserved: (json['total_quantity_reserved'] as num?)?.toInt() ?? 0,
        remainingUnreserved: (json['remaining_unreserved'] as num?)?.toInt() ?? 0,
      );
}

class ReserveJobReceipt {
  final String jobId;
  final String jobNumber;
  final String previousStatus;
  final String newStatus;
  final List<ReservedStockItemSummary> reservedItems;

  const ReserveJobReceipt({
    required this.jobId,
    required this.jobNumber,
    required this.previousStatus,
    required this.newStatus,
    this.reservedItems = const [],
  });

  factory ReserveJobReceipt.fromJson(Map<String, dynamic> json) => ReserveJobReceipt(
        jobId: (json['job_id'] ?? '').toString(),
        jobNumber: (json['job_number'] ?? '') as String,
        previousStatus: (json['previous_status'] ?? '') as String,
        newStatus: (json['new_status'] ?? '') as String,
        reservedItems: ((json['reserved_items'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ReservedStockItemSummary.fromJson)
            .toList(),
      );
}

class ReleaseJobRequest {
  final List<SheetPlanDto> approvedLayouts;
  const ReleaseJobRequest({required this.approvedLayouts});

  Map<String, dynamic> toJson() => {
        'approved_layouts': approvedLayouts.map((e) => e.toJson()).toList(),
      };
}

class RegisteredRemnantDto {
  final String remnantId;
  final String qrCode;
  final double widthMm;
  final double heightMm;
  final double valuationCost;
  final int parentLayoutSeq;

  const RegisteredRemnantDto({
    required this.remnantId,
    required this.qrCode,
    required this.widthMm,
    required this.heightMm,
    this.valuationCost = 0.0,
    required this.parentLayoutSeq,
  });

  factory RegisteredRemnantDto.fromJson(Map<String, dynamic> json) => RegisteredRemnantDto(
        remnantId: (json['remnant_id'] ?? '').toString(),
        qrCode: (json['qr_code'] ?? '') as String,
        widthMm: (json['width_mm'] as num?)?.toDouble() ?? 0.0,
        heightMm: (json['height_mm'] as num?)?.toDouble() ?? 0.0,
        valuationCost: (json['valuation_cost'] as num?)?.toDouble() ?? 0.0,
        parentLayoutSeq: (json['parent_layout_seq'] as num?)?.toInt() ?? 0,
      );
}

class ReleaseJobResponse {
  final String jobId;
  final String status;
  final int consumedSheetCount;
  final List<String> generatedPieceBarcodes;
  final List<RegisteredRemnantDto> registeredRemnants;

  const ReleaseJobResponse({
    required this.jobId,
    required this.status,
    required this.consumedSheetCount,
    this.generatedPieceBarcodes = const [],
    this.registeredRemnants = const [],
  });

  factory ReleaseJobResponse.fromJson(Map<String, dynamic> json) => ReleaseJobResponse(
        jobId: (json['job_id'] ?? '').toString(),
        status: (json['status'] ?? '') as String,
        consumedSheetCount: (json['consumed_sheet_count'] as num?)?.toInt() ?? 0,
        generatedPieceBarcodes: ((json['generated_piece_barcodes'] as List<dynamic>?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        registeredRemnants: ((json['registered_remnants'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(RegisteredRemnantDto.fromJson)
            .toList(),
      );
}

class CancelJobRequest {
  final String reason;
  final bool forceOverride;

  const CancelJobRequest({required this.reason, this.forceOverride = false});

  Map<String, dynamic> toJson() => {
        'reason': reason,
        'force_override': forceOverride,
      };
}

class RestoredStockSummary {
  final String? catalogItemId;
  final String? remnantId;
  final String skuOrQr;
  final int restoredQuantity;
  final int newQuantityOnHand;

  const RestoredStockSummary({
    this.catalogItemId,
    this.remnantId,
    required this.skuOrQr,
    required this.restoredQuantity,
    required this.newQuantityOnHand,
  });

  factory RestoredStockSummary.fromJson(Map<String, dynamic> json) => RestoredStockSummary(
        catalogItemId: json['catalog_item_id']?.toString(),
        remnantId: json['remnant_id']?.toString(),
        skuOrQr: (json['sku_or_qr'] ?? '') as String,
        restoredQuantity: (json['restored_quantity'] as num?)?.toInt() ?? 0,
        newQuantityOnHand: (json['new_quantity_on_hand'] as num?)?.toInt() ?? 0,
      );
}

class VoidedRemnantSummary {
  final String remnantId;
  final String qrCode;

  const VoidedRemnantSummary({required this.remnantId, required this.qrCode});

  factory VoidedRemnantSummary.fromJson(Map<String, dynamic> json) => VoidedRemnantSummary(
        remnantId: (json['remnant_id'] ?? '').toString(),
        qrCode: (json['qr_code'] ?? '') as String,
      );
}

class CancelJobReceipt {
  final String jobId;
  final String jobNumber;
  final String previousStatus;
  final String newStatus;
  final List<RestoredStockSummary> restoredStock;
  final List<VoidedRemnantSummary> voidedRemnants;

  const CancelJobReceipt({
    required this.jobId,
    required this.jobNumber,
    required this.previousStatus,
    required this.newStatus,
    this.restoredStock = const [],
    this.voidedRemnants = const [],
  });

  factory CancelJobReceipt.fromJson(Map<String, dynamic> json) => CancelJobReceipt(
        jobId: (json['job_id'] ?? '').toString(),
        jobNumber: (json['job_number'] ?? '') as String,
        previousStatus: (json['previous_status'] ?? '') as String,
        newStatus: (json['new_status'] ?? '') as String,
        restoredStock: ((json['restored_stock'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(RestoredStockSummary.fromJson)
            .toList(),
        voidedRemnants: ((json['voided_remnants'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(VoidedRemnantSummary.fromJson)
            .toList(),
      );
}
